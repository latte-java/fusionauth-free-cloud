/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module org.lattejava.fafc;
import module software.amazon.awssdk.auth;
import module software.amazon.awssdk.awscore;
import module software.amazon.awssdk.core;
import module software.amazon.awssdk.http;
import module software.amazon.awssdk.http.urlconnection;
import module software.amazon.awssdk.regions;
import module software.amazon.awssdk.services.cloudfront;
import module software.amazon.awssdk.services.route53;
import module software.amazon.awssdk.services.secretsmanager;
import module software.amazon.awssdk.services.sesv2;

import org.lattejava.fafc.model.Member;
import org.lattejava.web.Configuration;

/**
 * Creates an organization's FusionAuth instance in AWS, and records each step in the deployment as it starts:
 *
 * <ol>
 *   <li>The database and its role, in the shared RDS PostgreSQL server.</li>
 *   <li>The instance's application in the account FusionAuth, which its members log in to the instance with.</li>
 *   <li>The instance's tenant and configuration set in Amazon SES, and its login to the email relay, when the app is
 *   set up to send email.</li>
 *   <li>The namespace, the FusionAuth pod, and what the pod needs, in the EKS cluster. That includes the kickstart
 *   file, which creates the API key, the first admin, and the identity provider when FusionAuth first starts.</li>
 *   <li>A wait for FusionAuth to start.</li>
 *   <li>The CloudFront tenant that holds the instance's names, and the DNS record of the cloud name. While this step
 *   runs, First Time Setup is marked as not complete in the instance's database, because Kickstart always marks it as
 *   complete, and the pod is started again so that FusionAuth reads the change.</li>
 * </ol>
 *
 * <p>Every step can be run again for the same instance. A deployment that was interrupted starts again from the first
 * step, which also replaces the database password, because the password is never stored by this app.
 *
 * <p>It also deletes an instance: the DNS record, the CloudFront tenant, the namespace, the SES tenant, the database, the application
 * in the account FusionAuth, and at the end the organization. Deleting can be run again in the same way.
 *
 * <p>After an instance is created, this service keeps its admins the same as the members of the organization, and
 * repairs its login when asked to. Those are the only calls that the app makes to an instance.
 *
 * <p>The work runs in the background. Only one app process works on an instance at a time: a process first claims the
 * deployment in the database, and renews the claim while it works. A timer starts again whatever is unfinished and
 * unclaimed, which is how work that failed, or that belonged to a process that stopped, is tried again.
 *
 * <p>The service does nothing unless the {@code provisioning.enabled} setting is true.
 */
public class ProvisioningService {
  private static final System.Logger LOG = System.getLogger(ProvisioningService.class.getName());
  // The longest wait before work that keeps failing is tried again
  private static final Duration MAX_RETRY_DELAY = Duration.ofMinutes(15);
  private static final int API_KEY_LENGTH = 64;
  private static final String PASSWORD_CHARACTERS = "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789";
  private static final int PASSWORD_LENGTH = 32;
  private static final SecureRandom RANDOM = new SecureRandom();
  private final Supplier<APIKeyCipher> cipher;
  private final List<AutoCloseable> closeables = new ArrayList<>();
  private final ClusterProvisioner cluster;
  private final DatabaseProvisioner database;
  private final DatabaseService databaseService;
  private final EdgeProvisioner edge;
  // Null when the app is not set up to send email
  private final EmailProvisioner email;
  private final ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor();
  private final Supplier<String> licenseKey;
  private final LoginProvisioner login;
  // Names this app process in the claims that it holds. A new name for every start, so that a process that starts
  // again never mistakes the claims of the one before it for its own.
  private final String owner = UUID.randomUUID().toString();
  private final Poller poller;
  // The organizations whose last try failed, and when each may be tried again
  private final Map<UUID, Retry> retries = new ConcurrentHashMap<>();
  // The organizations whose instance this process is working on right now, so that it never starts the same one twice
  private final Map<UUID, Job> running = new ConcurrentHashMap<>();
  private final ProvisioningSettings settings;
  private final ScheduledExecutorService timer = Executors.newSingleThreadScheduledExecutor(Thread.ofVirtual().name("provisioning-timer").factory());
  private final AtomicBoolean timerStarted = new AtomicBoolean();
  private final UserService userService;

  public ProvisioningService(Configuration config, DatabaseService databaseService, UserService userService) {
    this.databaseService = databaseService;
    this.userService = userService;
    this.settings = ProvisioningSettings.from(config);
    if (!settings.enabled()) {
      this.cipher = null;
      this.cluster = null;
      this.database = null;
      this.edge = null;
      this.email = null;
      this.licenseKey = null;
      this.login = null;
      this.poller = null;
      return;
    }

    // The default chain finds the credentials of an EKS pod, and of a developer who has logged in with the AWS CLI
    AwsCredentialsProvider credentials = DefaultCredentialsProvider.builder().build();
    SdkHttpClient http = UrlConnectionHttpClient.create();
    Region region = Region.of(settings.awsRegion());
    closeables.add(http);

    // CloudFront and Route 53 are global services, which the SDK reaches through the global region
    CloudFrontClient cloudFront = client(CloudFrontClient.builder(), credentials, http, Region.AWS_GLOBAL);
    Route53Client route53 = client(Route53Client.builder(), credentials, http, Region.AWS_GLOBAL);
    SecretsManagerClient secretsManager = client(SecretsManagerClient.builder(), credentials, http, region);

    this.poller = new Poller(settings.pollInterval(), settings.timeout());
    EKSToken token = new EKSToken(credentials, settings.awsRegion(), settings.cluster());
    KubernetesClient kubernetes = new KubernetesClient(settings.kubernetesURL(), settings.certificateAuthority(), token);
    this.cluster = new ClusterProvisioner(settings, kubernetes, poller);
    this.database = new DatabaseProvisioner(settings, secretsManager);
    this.edge = new EdgeProvisioner(settings, cloudFront, route53, poller);
    this.email = settings.emailIdentityARN() != null ? new EmailProvisioner(settings, client(SesV2Client.builder(), credentials, http, region), poller) : null;
    this.login = new LoginProvisioner(settings);
    closeables.add(login::close);

    // The key that encrypts the instances' API keys is read when it is first needed, and then kept
    AtomicReference<APIKeyCipher> loaded = new AtomicReference<>();
    this.cipher = () -> loaded.updateAndGet(current -> current != null ? current : new APIKeyCipher(
        settings.apiKeySecretARN() != null ? secretsManager.getSecretValue(request -> request.secretId(settings.apiKeySecretARN())).secretString() :
            settings.apiKeyEncryptionKey()));

    // The license key is read for each new instance, so that a new key in the secret is used without a restart. A
    // secret that has no value yet is the same as no license.
    this.licenseKey = () -> {
      if (settings.licenseSecretARN() == null) {
        return settings.licenseKey();
      }

      try {
        String key = secretsManager.getSecretValue(request -> request.secretId(settings.licenseSecretARN())).secretString();
        return key == null || key.isBlank() ? null : key.trim();
      } catch (ResourceNotFoundException e) {
        LOG.log(System.Logger.Level.WARNING, "The license secret [" + settings.licenseSecretARN() + "] has no value, so the instance gets no license");
        return null;
      }
    };
  }

  // Waits for work that runs beside a step, and throws what the work threw.
  private static void await(Future<?> work, Instance instance) {
    try {
      work.get();
    } catch (ExecutionException e) {
      if (e.getCause() instanceof RuntimeException cause) {
        throw cause;
      }

      throw new ProvisioningException("Unable to start the instance [" + instance.durableId() + "] again", e.getCause());
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
      throw new ProvisioningException("Interrupted while the instance [" + instance.durableId() + "] started again", e);
    }
  }

  private static String newSecret(int length) {
    StringBuilder secret = new StringBuilder(length);
    for (int i = 0; i < length; i++) {
      secret.append(PASSWORD_CHARACTERS.charAt(RANDOM.nextInt(PASSWORD_CHARACTERS.length())));
    }

    return secret.toString();
  }

  /**
   * Stops the background work, gives it a short time to release its claims, and closes the AWS clients.
   */
  public void close() {
    timer.shutdownNow();
    executor.shutdownNow();
    try {
      if (!executor.awaitTermination(5, TimeUnit.SECONDS)) {
        LOG.log(System.Logger.Level.WARNING, "The background work did not stop in [5] seconds. Its claims end by themselves");
      }
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
    }

    for (AutoCloseable closeable : closeables) {
      try {
        closeable.close();
      } catch (Exception e) {
        LOG.log(System.Logger.Level.WARNING, "Unable to close an AWS client", e);
      }
    }
  }

  /**
   * Asks the EKS cluster what it holds for each instance. The instances are read at the same time.
   *
   * @param instances The instances.
   * @return The state of each instance in the cluster, by durable id. The state is {@link ClusterState#UNKNOWN} for
   *     every instance if provisioning is not enabled, and for an instance whose read failed.
   */
  public Map<String, ClusterState> clusterStates(Collection<Instance> instances) {
    Map<String, ClusterState> states = new ConcurrentHashMap<>();
    if (!settings.enabled()) {
      instances.forEach(instance -> states.put(instance.durableId(), ClusterState.UNKNOWN));
      return states;
    }

    // The executor's close waits for every read
    try (ExecutorService readers = Executors.newVirtualThreadPerTaskExecutor()) {
      for (Instance instance : instances) {
        readers.execute(() -> {
          try {
            states.put(instance.durableId(), cluster.state(instance));
          } catch (RuntimeException e) {
            LOG.log(System.Logger.Level.WARNING, "Unable to read the instance [" + instance.durableId() + "] from the cluster", e);
            states.put(instance.durableId(), ClusterState.UNKNOWN);
          }
        });
      }
    }

    return states;
  }

  /**
   * Deletes everything that {@link #provision(Organization, Deployment)} created for the instance, and then the
   * organization. Returns when all of it is gone. The data in the instance's database cannot be recovered.
   *
   * @param organization The organization that the instance is for.
   * @param deployment   The organization's deployment.
   * @throws ProvisioningException If a step fails. Whatever was not deleted yet, and the organization, remain.
   * @throws IllegalStateException If provisioning is not enabled.
   */
  public void delete(Organization organization, Deployment deployment) {
    if (!settings.enabled()) {
      throw new IllegalStateException("Provisioning is not enabled. Set [provisioning.enabled] to [true]");
    }

    Instance instance = new Instance(organization, deployment);

    // The names go first, so that nothing sends a request to an instance that is partly gone
    edge.deleteRecord(instance);
    edge.deleteTenant(instance);

    // The pod goes before its database, so that the database has no open connections
    cluster.delete(instance);
    database.drop(instance);

    // The relay stopped taking the instance's login when the deletion started
    if (email != null) {
      email.delete(instance);
    }

    // The members can no longer log in to an instance that is gone
    login.deleteApplication(organization.id());

    // The organization goes last. Until then, a restart of the app finds the deployment and deletes what is left.
    databaseService.deleteOrganization(organization.id());
  }

  /**
   * @return True if this app creates instances. False leaves every deployment on its first step.
   */
  public boolean enabled() {
    return settings.enabled();
  }

  /**
   * Creates the instance, and returns when it is reachable at its cloud name. The deployment's state is stored as each
   * step starts, and is {@link DeploymentState#DONE} at the end.
   *
   * @param organization The organization that the instance is for.
   * @param deployment   The organization's deployment.
   * @throws ProvisioningException If a step fails. The deployment stays on the step that failed.
   * @throws IllegalStateException If provisioning is not enabled.
   */
  public void provision(Organization organization, Deployment deployment) {
    if (!settings.enabled()) {
      throw new IllegalStateException("Provisioning is not enabled. Set [provisioning.enabled] to [true]");
    }

    Instance instance = new Instance(organization, deployment);
    Progress progress = new Progress(deployment);
    String password = newSecret(PASSWORD_LENGTH);

    progress.advance(DeploymentState.CREATING_DATABASE);

    // CloudFront takes longer to deploy a tenant than every other step, and the tenant needs nothing from them. So
    // the tenant is created first, CloudFront deploys it while the other steps run, and the DNS step waits for it.
    String tenantId = edge.createTenant(instance);
    database.create(instance, password);

    // The kickstart file needs the application's client secret and the API key, so both exist before the pod does.
    // The API key is stored before it is given to the pod, because FusionAuth never takes a second one.
    progress.advance(DeploymentState.CREATING_SERVER);
    List<Member> members = activeMembers(organization);
    Member owner = firstOwner(organization, members);
    String clientSecret = login.createApplication(organization, instance);
    members.forEach(member -> login.register(organization.id(), member.userId()));

    // The relay password is stored before it is given to the pod, for the same reason as the API key
    SMTPLogin smtp = null;
    if (email != null) {
      email.create(instance);
      smtp = new SMTPLogin(settings.emailHost(), instance.durableId(), smtpPassword(organization.id()), instance.emailAddress(), senderName(organization));
    }

    Kickstart kickstart = new Kickstart(email(organization, owner.userId()), apiKey(organization.id()), organization.id(), clientSecret, licenseKey.get(), smtp);
    cluster.deploy(instance, database.url(instance), password, kickstart);

    progress.advance(DeploymentState.STARTING_FUSIONAUTH);
    cluster.awaitReady(instance);

    // The DNS step is mostly a wait for CloudFront, so First Time Setup is shown, and the pod started again, while
    // it runs
    progress.advance(DeploymentState.CONFIGURING_DNS);
    Future<?> firstTimeSetup = executor.submit(() -> showFirstTimeSetup(instance));
    try {
      // The tenant is deployed before the record is created, so the record never points at a CloudFront that does
      // not know the cloud name
      edge.awaitTenant(tenantId);
      edge.createRecord(instance);

      // Kickstart only creates the first owner. Any other member becomes an admin here, now that the instance
      // answers at its durable name. A failure does not fail the creation, because [Repair login] does the same.
      for (Member member : members) {
        if (!member.userId().equals(owner.userId())) {
          tryInstance("make the member [" + member.userId() + "] an admin of", instance,
              () -> login.createAdmin(instance, kickstart.apiKey(), email(organization, member.userId())));
        }
      }

      await(firstTimeSetup, instance);
    } finally {
      firstTimeSetup.cancel(true);
    }

    progress.advance(DeploymentState.DONE);
  }

  /**
   * Lets a member who has joined the organization log in to its instance as an admin: registers the member with the
   * instance's application in the account FusionAuth, and creates the member's user in the instance.
   * <p>
   * Does nothing if provisioning is not enabled, or if the instance is not created yet, because creating the instance
   * does the same for every member. A failed call to the instance is logged and not thrown, because
   * {@link #repairLogin(Organization)} fixes it.
   *
   * @param organizationId The organization.
   * @param userId         The FusionAuth user UUID of the member.
   * @throws ProvisioningException If the account FusionAuth rejects the registration or cannot be reached.
   */
  public void memberJoined(UUID organizationId, UUID userId) {
    Optional<Organization> organization = deployed(organizationId);
    if (organization.isEmpty()) {
      return;
    }

    login.register(organizationId, userId);

    Instance instance = instance(organization.get());
    tryInstance("make the member [" + userId + "] an admin of", instance,
        () -> login.createAdmin(instance, storedAPIKey(organizationId), email(organization.get(), userId)));
  }

  /**
   * Stops a member who has left the organization from logging in to its instance: deletes the member's registration
   * with the instance's application in the account FusionAuth, and deletes the member's user from the instance.
   * <p>
   * The registration is what decides whether the member can log in, so a failure to delete it is thrown. A failed call
   * to the instance is logged and not thrown. Does nothing if provisioning is not enabled.
   *
   * @param organizationId The organization.
   * @param userId         The FusionAuth user UUID of the member.
   * @throws ProvisioningException If the account FusionAuth rejects the request or cannot be reached.
   */
  public void memberLeft(UUID organizationId, UUID userId) {
    if (!settings.enabled()) {
      return;
    }

    login.unregister(organizationId, userId);

    Optional<Organization> organization = deployed(organizationId);
    if (organization.isEmpty()) {
      return;
    }

    Instance instance = instance(organization.get());
    tryInstance("delete the member [" + userId + "] from", instance,
        () -> login.deleteUser(instance, storedAPIKey(organizationId), email(organization.get(), userId)));
  }

  /**
   * Makes the login of the organization's instance as it was when the instance was created: the application in the
   * account FusionAuth, the registration of every active member with it, the identity provider in the instance, and
   * an admin user in the instance for every active member. It deletes nothing from the instance.
   *
   * @param organization The organization.
   * @throws ProvisioningException If the instance is not created yet, has no API key or refuses it, or if FusionAuth
   *                               rejects a request or cannot be reached.
   * @throws IllegalStateException If provisioning is not enabled.
   */
  public void repairLogin(Organization organization) {
    if (!settings.enabled()) {
      throw new IllegalStateException("Provisioning is not enabled. Set [provisioning.enabled] to [true]");
    }

    if (deployed(organization.id()).isEmpty()) {
      throw new ProvisioningException("The instance of the cloud id [" + organization.cloudId() + "] is not created yet");
    }

    Instance instance = instance(organization);
    String apiKey = storedAPIKey(organization.id());
    List<Member> members = activeMembers(organization);
    String clientSecret = login.createApplication(organization, instance);
    members.forEach(member -> login.register(organization.id(), member.userId()));
    login.putIdentityProvider(instance, apiKey, organization.id(), clientSecret);
    members.forEach(member -> login.createAdmin(instance, apiKey, email(organization, member.userId())));
  }

  /**
   * Starts, in the background, every unfinished deployment that no app process is working on: the ones being created,
   * and the ones being deleted. It then keeps doing that on a timer. Call it once, when the app starts.
   */
  public void resume() {
    if (!settings.enabled()) {
      return;
    }

    startUnfinished();
    startTimer();
  }

  /**
   * Creates the instance in the background and returns at once. A failure is logged, and the work is tried again
   * later. Does nothing if provisioning is not enabled, or if any app process is already working on the instance.
   *
   * @param organization The organization that the instance is for.
   * @param deployment   The organization's deployment.
   */
  public void start(Organization organization, Deployment deployment) {
    submit(organization, deployment, false);
  }

  /**
   * Deletes the instance and the organization in the background and returns at once. A failure is logged, and the work
   * is tried again later. If any app process is still working on the instance, this does nothing now, and the timer
   * starts the deletion once that work has ended. Does nothing if provisioning is not enabled.
   *
   * @param organization The organization that the instance is for.
   * @param deployment   The organization's deployment.
   */
  public void startDelete(Organization organization, Deployment deployment) {
    submit(organization, deployment, true);
  }

  /**
   * Makes every node of the cluster hold the FusionAuth image, in the background, so that new instances start faster.
   * A failure is logged and does not stop the app. Call it once, when the app starts.
   */
  public void startImageCache() {
    if (!settings.enabled()) {
      return;
    }

    executor.execute(() -> {
      try {
        cluster.cacheImage();
      } catch (Exception e) {
        LOG.log(System.Logger.Level.ERROR, "Unable to cache the FusionAuth image [" + settings.image() + "] on the nodes", e);
      }
    });
  }

  private List<Member> activeMembers(Organization organization) {
    return databaseService.listMembers(organization.id()).stream().filter(member -> member.state() == MembershipState.ACTIVE).toList();
  }

  // The API key of the organization's instance. The first call creates and stores it.
  private String apiKey(UUID organizationId) {
    APIKeyCipher cipher = this.cipher.get();
    if (databaseService.findDeploymentAPIKey(organizationId).isEmpty()) {
      databaseService.initializeDeploymentAPIKey(organizationId, cipher.encrypt(organizationId, newSecret(API_KEY_LENGTH)));
    }

    // Read back what is stored, which is another process's key if that process stored one first
    return storedAPIKey(organizationId);
  }

  private <B extends AwsClientBuilder<B, C> & SdkSyncClientBuilder<B, C>, C extends AutoCloseable> C client(B builder, AwsCredentialsProvider credentials, SdkHttpClient http, Region region) {
    builder.credentialsProvider(credentials).region(region);
    builder.httpClient(http);
    if (settings.awsEndpoint() != null) {
      builder.endpointOverride(settings.awsEndpoint());
    }

    C client = builder.build();
    closeables.add(client);
    return client;
  }

  // The organization, if provisioning is on and its instance is created.
  private Optional<Organization> deployed(UUID organizationId) {
    if (!settings.enabled()) {
      return Optional.empty();
    }

    boolean done = databaseService.findDeployment(organizationId).filter(deployment -> deployment.state() == DeploymentState.DONE).isPresent();
    return done ? databaseService.findOrganization(organizationId) : Optional.empty();
  }

  // Only FusionAuth holds the emails of the users.
  private String email(Organization organization, UUID userId) {
    String email = userService.emails(List.of(userId)).get(userId);
    if (email == null) {
      throw new ProvisioningException("Unable to read the email of the member [" + userId + "] of the cloud id [" + organization.cloudId() +
          "] from the account FusionAuth");
    }

    return email;
  }

  // Notes that the work on an organization failed, and returns how long to wait before the next try. The wait doubles
  // with every failure in a row.
  private Duration failed(UUID organizationId) {
    Retry retry = retries.compute(organizationId, (id, last) -> {
      int failures = last == null ? 1 : last.failures() + 1;
      Duration delay = settings.retryInterval().multipliedBy(1L << Math.min(failures - 1, 16));
      return new Retry(failures, delay.compareTo(MAX_RETRY_DELAY) > 0 ? MAX_RETRY_DELAY : delay, Instant.now());
    });
    return retry.delay();
  }

  // The owner who joined first, which is the creator of the organization unless they have left.
  private Member firstOwner(Organization organization, List<Member> members) {
    return members.stream()
                  .filter(member -> member.role() == Role.OWNER)
                  .min(Comparator.comparing(Member::joinedAt, Comparator.nullsLast(Comparator.naturalOrder())).thenComparing(Member::userId))
                  .orElseThrow(() -> new ProvisioningException("The cloud id [" + organization.cloudId() + "] has no active owner to make the first admin of its instance"));
  }

  private Instance instance(Organization organization) {
    return new Instance(organization, databaseService.findDeployment(organization.id()).orElseThrow());
  }

  // Gives up the claim on a deployment. The thread may have been interrupted to stop its work, which would also stop
  // the database call, so the interrupt is put aside until the claim is released.
  private void release(UUID organizationId) {
    boolean interrupted = Thread.interrupted();
    try {
      databaseService.releaseDeploymentClaim(organizationId, owner);
    } catch (RuntimeException e) {
      LOG.log(System.Logger.Level.WARNING, "Unable to release the claim on the deployment of the organization [" + organizationId +
          "]. The claim ends by itself in [" + settings.claimDuration().toSeconds() + "] seconds", e);
    } finally {
      if (interrupted) {
        Thread.currentThread().interrupt();
      }
    }
  }

  // Keeps the claims of the work that is running here, and stops any work whose claim another process has taken.
  // That can only happen when this process could not renew a claim for as long as the claim lasts.
  private void renewClaims() {
    try {
      Set<UUID> claimed = new HashSet<>();
      running.forEach((id, job) -> {
        if (job.claimed) {
          claimed.add(id);
        }
      });
      if (claimed.isEmpty()) {
        return;
      }

      Set<UUID> renewed = databaseService.renewDeploymentClaims(claimed, owner, Instant.now().plus(settings.claimDuration()));
      for (UUID id : claimed) {
        // A deployment that is gone was deleted by the work itself, which is about to end
        Job job = running.get(id);
        if (renewed.contains(id) || job == null || !job.claimed || databaseService.findDeployment(id).isEmpty()) {
          continue;
        }

        LOG.log(System.Logger.Level.WARNING, "Another app process has claimed the deployment of the organization [" + id + "]. Stopping the work on it here");
        job.task.cancel(true);
      }
    } catch (RuntimeException e) {
      LOG.log(System.Logger.Level.ERROR, "Unable to renew the claims on the deployments that are being worked on", e);
    }
  }

  // The name shown beside the instance's sender address: the organization's name, without the characters that the
  // kickstart file cannot hold.
  private String senderName(Organization organization) {
    String name = organization.name() == null ? "" : organization.name().replaceAll("[\"\\\\\\p{Cntrl}]", "").trim();
    return name.isEmpty() ? organization.cloudId() : name;
  }

  // Waits for Kickstart to finish in the instance, marks First Time Setup as not complete in the instance's database,
  // and starts the pod again so that FusionAuth reads the change. A failure before the pod is started again is logged
  // and not thrown, because the instance works without it and only shows no First Time Setup.
  private void showFirstTimeSetup(Instance instance) {
    AtomicBoolean changed = new AtomicBoolean();
    try {
      // Kickstart marks two things as complete, one just after the other. A check between the two finds First Time
      // Setup as it is after a change, so only the second such check in a row is believed.
      AtomicInteger unchanged = new AtomicInteger();
      poller.await("Kickstart to finish in the instance [" + instance.durableId() + "]",
          () -> switch (database.showFirstTimeSetup(instance)) {
            case CHANGED -> {
              changed.set(true);
              yield true;
            }
            case NOT_READY -> {
              unchanged.set(0);
              yield false;
            }
            case UNCHANGED -> unchanged.incrementAndGet() > 1;
          });
    } catch (RuntimeException e) {
      if (Thread.currentThread().isInterrupted()) {
        throw e;
      }

      LOG.log(System.Logger.Level.ERROR, "Unable to show First Time Setup in the instance [" + instance.durableId() + "]", e);
      return;
    }

    // An instance that was already changed has started again since, because every run replaces its pod
    if (changed.get()) {
      cluster.restart(instance);
      cluster.awaitReady(instance);
    }
  }

  // The password of the instance's login to the email relay. The first call creates and stores it, and the login
  // works from then on.
  private String smtpPassword(UUID organizationId) {
    APIKeyCipher cipher = this.cipher.get();
    if (databaseService.findDeploymentSMTPPassword(organizationId).isEmpty()) {
      String password = newSecret(PASSWORD_LENGTH);
      databaseService.initializeDeploymentSMTPPassword(organizationId, cipher.encrypt(organizationId, password), SMTPLogin.hash(password));
    }

    // Read back what is stored, which is another process's password if that process stored one first
    String stored = databaseService.findDeploymentSMTPPassword(organizationId)
                                   .orElseThrow(() -> new ProvisioningException("The deployment of the organization [" + organizationId + "] has no relay password"));
    return cipher.decrypt(organizationId, stored);
  }

  private void startTimer() {
    if (!timerStarted.compareAndSet(false, true)) {
      return;
    }

    // A claim is renewed three times before it would end
    long renew = Math.max(1, settings.claimDuration().toMillis() / 3);
    long retry = settings.retryInterval().toMillis();
    try {
      timer.scheduleWithFixedDelay(this::renewClaims, renew, renew, TimeUnit.MILLISECONDS);
      timer.scheduleWithFixedDelay(this::startUnfinished, retry, retry, TimeUnit.MILLISECONDS);
    } catch (RejectedExecutionException e) {
      // The service was closed
    }
  }

  // Starts every unfinished deployment, except one that failed a short time ago. A deployment that this or another
  // process is working on is skipped when it is started.
  private void startUnfinished() {
    try {
      Instant now = Instant.now();
      for (Deployment deployment : databaseService.listDeploymentsInProgress()) {
        Retry retry = retries.get(deployment.organizationId());
        if (retry != null && now.isBefore(retry.failedAt().plus(retry.delay()))) {
          continue;
        }

        Optional<Organization> organization = databaseService.findOrganization(deployment.organizationId());
        if (organization.isEmpty()) {
          continue;
        }

        submit(organization.get(), deployment, deployment.state() == DeploymentState.DELETING);
      }
    } catch (RuntimeException e) {
      LOG.log(System.Logger.Level.ERROR, "Unable to start the unfinished deployments", e);
    }
  }

  private String storedAPIKey(UUID organizationId) {
    String stored = databaseService.findDeploymentAPIKey(organizationId)
                                   .orElseThrow(() -> new ProvisioningException("The deployment of the organization [" + organizationId + "] has no API key"));
    return cipher.get().decrypt(organizationId, stored);
  }

  // Claims the deployment and starts the work on it. Does nothing if this or another process is working on it.
  private void submit(Organization organization, Deployment deployment, boolean deleting) {
    if (!settings.enabled()) {
      return;
    }

    UUID id = organization.id();
    Job job = new Job(organization, deployment, deleting);
    if (running.putIfAbsent(id, job) != null) {
      return;
    }

    boolean started = false;
    try {
      Instant now = Instant.now();
      if (!databaseService.claimDeployment(id, owner, now, now.plus(settings.claimDuration()))) {
        return;
      }

      job.claimed = true;
      startTimer();
      executor.execute(job.task);
      started = true;
    } catch (RejectedExecutionException e) {
      // The service was closed
    } catch (RuntimeException e) {
      LOG.log(System.Logger.Level.ERROR, "Unable to claim the deployment of the organization [" + id + "]. It is tried again by the timer", e);
    } finally {
      if (!started) {
        if (job.claimed) {
          job.claimed = false;
          release(id);
        }

        running.remove(id, job);
      }
    }
  }

  // Runs a call to an instance, and logs a failure rather than throwing it.
  private void tryInstance(String action, Instance instance, Runnable call) {
    try {
      call.run();
    } catch (RuntimeException e) {
      LOG.log(System.Logger.Level.ERROR, "Unable to " + action + " the instance [" + instance.durableId() + "]. [Repair login] on the account home page fixes it", e);
    }
  }

  // The work of one job: create or delete the instance, note a failure so that it is tried again, and give up the
  // claim.
  private void work(Job job, Organization organization, Deployment deployment, boolean deleting) {
    UUID id = organization.id();
    try {
      if (deleting) {
        delete(organization, deployment);
        LOG.log(System.Logger.Level.INFO, "Deleted the instance [" + deployment.durableId() + "] of the cloud id [" + organization.cloudId() + "]");
      } else {
        provision(organization, deployment);
        LOG.log(System.Logger.Level.INFO, "Created the instance [" + deployment.durableId() + "] for the cloud id [" + organization.cloudId() + "]");
      }

      retries.remove(id);
    } catch (Exception e) {
      Duration delay = failed(id);
      LOG.log(System.Logger.Level.ERROR, "Unable to " + (deleting ? "delete" : "create") + " the instance [" + deployment.durableId() + "] " +
          (deleting ? "of" : "for") + " the cloud id [" + organization.cloudId() + "]. It is tried again in [" + delay.toSeconds() + "] seconds", e);
    } finally {
      // The claim is renewed only while the job holds it, so the job lets go of it before it is released
      job.claimed = false;
      release(id);
      running.remove(id, job);
    }
  }

  /**
   * The work on one instance that this process has started.
   */
  private class Job {
    private final FutureTask<Void> task;
    // True while this process holds the claim on the deployment for this job
    private volatile boolean claimed;

    private Job(Organization organization, Deployment deployment, boolean deleting) {
      this.task = new FutureTask<>(() -> work(this, organization, deployment, deleting), null);
    }
  }

  /**
   * Stores the state of one deployment as its steps start. A deployment that is started again keeps the furthest
   * state it has reached, so the progress page never goes backward.
   */
  private class Progress {
    private final UUID organizationId;
    private DeploymentState state;

    private Progress(Deployment deployment) {
      this.organizationId = deployment.organizationId();
      this.state = deployment.state();
    }

    private void advance(DeploymentState next) {
      if (next.ordinal() > state.ordinal()) {
        databaseService.updateDeploymentState(organizationId, next);
        state = next;
      }
    }
  }

  /**
   * A failed try of the work on one organization.
   *
   * @param failures How many tries in a row have failed.
   * @param delay    How long to wait before the next try.
   * @param failedAt When the last try failed.
   */
  private record Retry(int failures, Duration delay, Instant failedAt) {
  }
}
