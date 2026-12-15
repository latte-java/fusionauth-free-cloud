/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module java.net.http;
import module java.sql;
import module java.xml;
import module org.lattejava.fafc;
import module org.testng;

import java.nio.file.Files;
import java.sql.Connection;
import java.sql.Statement;
import java.time.Duration;

import org.lattejava.fafc.tests.*;
import org.lattejava.fafc.tests.FakeCloud.Request;
import org.lattejava.web.Configuration;
import org.w3c.dom.Document;
import org.w3c.dom.NodeList;

import static org.testng.Assert.*;

/**
 * Runs the real provisioning code. The databases and roles are created in the local PostgreSQL, and the applications
 * and registrations in the local FusionAuth, which stands for the account FusionAuth. Kubernetes, the AWS services and
 * the FusionAuth of an instance are the {@link FakeCloud}, because none of them can run in a test.
 */
@Test
public class ProvisioningServiceTest extends BaseTest {
  private static final String ACCOUNT = "arn:aws:ses:us-east-2:123456789012";
  private static final String API_KEY_ENCRYPTION_KEY = "MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=";
  private static final String APPLY_QUERY = "fieldManager=fusionauth-free-cloud&force=true";
  private static final Map<String, String> EMAIL = Map.of("provisioning.email.identityARN", ACCOUNT + ":identity/mail.fusionauth-free.cloud");
  // What Kickstart leaves in the database of an instance when it ends
  private static final String FIRST_TIME_SETUP = """
      {"data":{},"firstTimeSetup":{"complete":true,"emailConfigured":false,"licenseActivated":false}}""";
  private static final String IMAGE = "123456789012.dkr.ecr.us-east-2.amazonaws.com/fusionauth/fusionauth-app:1.70.1";
  private static final String RESTART_QUERY = "fieldManager=fusionauth-free-cloud-patch";
  private static final String SECRET_ARN = "arn:aws:secretsmanager:us-east-2:123456789012:secret:admin";
  private static final String ZONE_ID = "Z0123456789TEST";
  private final HttpClient http = HttpClient.newHttpClient();
  private final List<Instance> instances = new ArrayList<>();
  private final List<Organization> organizations = new ArrayList<>();
  private final List<ProvisioningService> services = new ArrayList<>();
  private UUID adminId;
  private FakeCloud cloud;
  private UUID ownerId;

  private static void assertEventually(String what, BooleanSupplier condition) throws InterruptedException {
    long deadline = System.nanoTime() + Duration.ofSeconds(20).toNanos();
    while (!condition.getAsBoolean()) {
      assertTrue(System.nanoTime() < deadline, "Timed out waiting for " + what);
      Thread.sleep(20);
    }
  }

  private static String calls(List<Request> requests) {
    return requests.stream().map(request -> request.method() + " " + request.path()).collect(Collectors.joining("\n"));
  }

  // The app process that holds the claim on the organization's deployment, or null if none does.
  private static String claimedBy(Organization organization) throws SQLException {
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement("SELECT claimed_by FROM deployments WHERE organization_id = ?")) {
      s.setObject(1, organization.id());
      try (ResultSet rs = s.executeQuery()) {
        assertTrue(rs.next());
        return rs.getString(1);
      }
    }
  }

  // How many of the instance's database and role exist: 0, 1, or 2.
  private static int databaseAndRole(Instance instance) throws SQLException {
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement(
        "SELECT (SELECT COUNT(*) FROM pg_database WHERE datname = ?) + (SELECT COUNT(*) FROM pg_roles WHERE rolname = ?)")) {
      s.setString(1, instance.databaseName());
      s.setString(2, instance.databaseName());
      try (ResultSet rs = s.executeQuery()) {
        assertTrue(rs.next());
        return rs.getInt(1);
      }
    }
  }

  // The client secret in an application that FusionAuth returned.
  private static String clientSecret(String application) {
    Matcher matcher = Pattern.compile("\"clientSecret\"\\s*:\\s*\"([^\"]+)\"").matcher(application);
    assertTrue(matcher.find(), "The application has no client secret");
    return matcher.group(1);
  }

  // Opens a connection to the database of an instance, as the admin.
  private static Connection connection(String databaseName) throws SQLException {
    String url = main.config.get("db.url");
    return DriverManager.getConnection(url.substring(0, url.lastIndexOf('/') + 1) + databaseName, main.config.get("db.username"), main.config.get("db.password"));
  }

  private static String decoded(String secret, String key) {
    return new String(Base64.getDecoder().decode(encoded(secret, key)), StandardCharsets.UTF_8);
  }

  // The value of one key of a Secret manifest, still Base64 encoded.
  private static String encoded(String secret, String key) {
    Matcher matcher = Pattern.compile(key + ": \"([A-Za-z0-9+/=]+)\"").matcher(secret);
    assertTrue(matcher.find(), secret);
    return matcher.group(1);
  }

  /**
   * Stands for the first start of FusionAuth on the database of an instance: creates the table that holds the setup
   * marks, and stores them as Kickstart leaves them. A later start changes nothing, as with FusionAuth.
   *
   * @param deployment    The manifest of the instance's Deployment, which names the database.
   * @param setupComplete Whether Kickstart got as far as marking the setup as complete.
   * @param data          The JSON that FusionAuth keeps First Time Setup in.
   */
  private static void firstStart(String deployment, boolean setupComplete, String data) {
    Matcher name = Pattern.compile("name: DATABASE_USERNAME\\s+value: \"([a-z0-9_]+)\"").matcher(deployment);
    assertTrue(name.find(), deployment);
    try (Connection c = connection(name.group(1)); Statement s = c.createStatement()) {
      s.execute("CREATE TABLE IF NOT EXISTS instance (setup_complete BOOLEAN NOT NULL, data TEXT NULL)");
      try (PreparedStatement insert = c.prepareStatement("INSERT INTO instance (setup_complete, data) SELECT ?, ? WHERE NOT EXISTS (SELECT 1 FROM instance)")) {
        insert.setBoolean(1, setupComplete);
        insert.setString(2, data);
        insert.executeUpdate();
      }
    } catch (SQLException e) {
      throw new IllegalStateException(e);
    }
  }

  // The JSON that the instance's FusionAuth keeps First Time Setup in, without spaces. Null if FusionAuth never started.
  private static String firstTimeSetup(Instance instance) throws SQLException {
    try (Connection c = connection(instance.databaseName()); Statement s = c.createStatement()) {
      try (ResultSet rs = s.executeQuery("SELECT to_regclass('instance') IS NOT NULL")) {
        assertTrue(rs.next());
        if (!rs.getBoolean(1)) {
          return null;
        }
      }

      try (ResultSet rs = s.executeQuery("SELECT data FROM instance")) {
        assertTrue(rs.next());
        return rs.getString(1) == null ? "" : rs.getString(1).replace(" ", "");
      }
    }
  }

  private static String manifest(String name, Map<String, String> values) throws IOException {
    String manifest = Files.readString(Path.of("src/main/resources/kubernetes", name));
    for (Map.Entry<String, String> value : values.entrySet()) {
      manifest = manifest.replace("{{" + value.getKey() + "}}", value.getValue());
    }

    assertFalse(manifest.contains("{{"), "The test gave no value for a placeholder in [" + name + "]");

    // The app leaves the license line out of the kickstart file when there is no license key
    if ("".equals(values.get("licenseKeyBase64"))) {
      manifest = manifest.lines().filter(line -> !line.contains(ClusterProvisioner.LICENSE_VARIABLE)).collect(Collectors.joining("\n", "", "\n"));
    }

    // The app takes the marker lines out of the kickstart file, and the email request when the instance has no email
    boolean email = !"".equals(values.get("smtpHost"));
    StringBuilder result = new StringBuilder();
    boolean inside = false;
    for (String line : manifest.lines().toList()) {
      if (line.contains(ClusterProvisioner.EMAIL_BEGIN)) {
        inside = true;
      } else if (line.contains(ClusterProvisioner.EMAIL_END)) {
        inside = false;
      } else if (email || !inside) {
        result.append(line).append('\n');
      }
    }

    return name.equals("kickstart-config-map.yaml") ? result.toString() : manifest;
  }

  // The relay login of the organization's instance as the relay reads it: the username, the password hash and the
  // sender. Null if the instance has no login.
  private static List<String> smtpLogin(Instance instance) throws SQLException {
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement("SELECT username, password, sender FROM smtp_logins WHERE username = ?")) {
      s.setString(1, instance.durableId());
      try (ResultSet rs = s.executeQuery()) {
        return rs.next() ? List.of(rs.getString(1), rs.getString(2), rs.getString(3)) : null;
      }
    }
  }

  private static DeploymentState state(Organization organization) {
    return db.findDeployment(organization.id()).orElseThrow().state();
  }

  private static List<String> texts(String xml, String tag) throws Exception {
    Document document = DocumentBuilderFactory.newInstance().newDocumentBuilder().parse(new ByteArrayInputStream(xml.getBytes(StandardCharsets.UTF_8)));
    NodeList nodes = document.getElementsByTagName(tag);
    List<String> texts = new ArrayList<>();
    for (int i = 0; i < nodes.getLength(); i++) {
      texts.add(nodes.item(i).getTextContent().trim());
    }

    return texts;
  }

  @AfterClass
  public void afterClass() {
    cloud.close();
    http.close();
    System.clearProperty("aws.accessKeyId");
    System.clearProperty("aws.secretAccessKey");
  }

  @BeforeClass
  public void beforeClass() {
    // The AWS SDK signs every request, and reads these before it looks anywhere else
    System.setProperty("aws.accessKeyId", "AKIAIOSFODNN7EXAMPLE");
    System.setProperty("aws.secretAccessKey", "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY");
    cloud = new FakeCloud();
  }

  @BeforeMethod
  public void beforeMethodKickstart() {
    // Every instance starts the way a real one does, with Kickstart finished
    cloud.podStarted = deployment -> firstStart(deployment, true, FIRST_TIME_SETUP);
  }

  @BeforeClass
  public void beforeClassUsers() throws Exception {
    // The users of the local FusionAuth that the tests make members of the organizations
    adminId = login("admin@fusionauth.io");
    oidc.logout();
    ownerId = login("test@fusionauth.io");
    oidc.logout();
  }

  @AfterMethod
  public void cleanUp() throws SQLException {
    services.forEach(ProvisioningService::close);
    services.clear();

    // Drop what the test created in the local PostgreSQL
    try (Connection c = connection(); Statement s = c.createStatement()) {
      for (Instance instance : instances) {
        s.execute("DROP DATABASE IF EXISTS \"" + instance.databaseName() + "\" WITH (FORCE)");
        s.execute("DROP ROLE IF EXISTS \"" + instance.databaseName() + "\"");
      }
    }

    instances.clear();
    cloud.reset();

    // Delete what the test created in the local FusionAuth
    for (Organization organization : organizations) {
      account("DELETE", "/api/application/" + organization.id() + "?hardDelete=true");
    }

    organizations.clear();
  }

  @Test
  public void delete() throws Exception {
    // Use case: Deleting an instance removes the DNS record, turns off and deletes the CloudFront tenant, deletes the
    // namespace, drops the database and the role, and deletes the organization last.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    String namespace = instance.namespace();
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    cloud.requests.clear();

    // The organization is still there while anything of the instance is.
    cloud.stateProbe = () -> db.findOrganization(organization.id()).isPresent() ? DeploymentState.DONE : null;
    service.delete(organization, deployment);

    // Every call, in order. Each thing that takes time is read twice: not done, then done.
    assertEquals(calls(cloud.requests), """
        GET /2013-04-01/hostedzone/{{zoneId}}/rrset
        POST /2013-04-01/hostedzone/{{zoneId}}/rrset/
        GET /2013-04-01/change/{{changeId}}
        GET /2013-04-01/change/{{changeId}}
        GET /2020-05-31/distribution-tenant
        PUT /2020-05-31/distribution-tenant/{{tenantId}}
        GET /2020-05-31/distribution-tenant/{{tenantId}}
        GET /2020-05-31/distribution-tenant/{{tenantId}}
        DELETE /2020-05-31/distribution-tenant/{{tenantId}}
        DELETE /api/v1/namespaces/{{namespace}}
        GET /api/v1/namespaces/{{namespace}}
        GET /api/v1/namespaces/{{namespace}}""".replace("{{namespace}}", namespace)
                                               .replace("{{tenantId}}", FakeCloud.TENANT_ID)
                                               .replace("{{zoneId}}", ZONE_ID)
                                               .replace("{{changeId}}", FakeCloud.CHANGE_ID));
    cloud.requests.forEach(request -> assertEquals(request.state(), DeploymentState.DONE, request.method() + " " + request.path()));

    // The record is looked up by the cloud name, and deleted exactly as Route 53 holds it.
    assertEquals(cloud.requests("GET", "/2013-04-01/hostedzone").getFirst().query(), "name=acme.fusionauth-free.cloud&type=CNAME&maxitems=1");
    String record = cloud.requests("POST", "/2013-04-01/hostedzone").getFirst().body();
    assertEquals(texts(record, "Action"), List.of("DELETE"));
    assertEquals(texts(record, "Name"), List.of("acme.fusionauth-free.cloud."));
    assertEquals(texts(record, "Type"), List.of("CNAME"));
    assertEquals(texts(record, "TTL"), List.of("300"));
    assertEquals(texts(record, "Value"), List.of(instance.durableHost()));
    assertTrue(cloud.records.isEmpty(), cloud.records.toString());

    // The tenant is turned off with nothing else changed, then deleted at the version that CloudFront deployed.
    Request update = cloud.requests("PUT", "/2020-05-31/distribution-tenant").getFirst();
    assertEquals(update.headers().get("If-Match"), "E1");
    assertEquals(texts(update.body(), "Enabled"), List.of("false"));
    assertEquals(texts(update.body(), "DistributionId"), List.of("dist_test"));
    assertEquals(texts(update.body(), "ConnectionGroupId"), List.of("cg_test"));
    assertEquals(texts(update.body(), "Domain"), List.of(instance.durableHost(), instance.cloudHost()));
    assertEquals(texts(update.body(), "Name"), List.of("durableId"));
    assertEquals(texts(update.body(), "Value"), List.of(instance.durableId()));
    assertEquals(cloud.requests("DELETE", "/2020-05-31/distribution-tenant").getFirst().headers().get("If-Match"), "E2");

    // Nothing of the instance is left: no Kubernetes object, no database, no role, and no organization.
    assertTrue(cloud.requests("DELETE", "/api/v1/namespaces").getFirst().headers().get("Authorization").startsWith("Bearer k8s-aws-v1."));
    assertNull(cloud.object("/api/v1/namespaces/" + namespace));
    assertNull(cloud.object("/apis/apps/v1/namespaces/" + namespace + "/deployments/fusionauth"));
    assertEquals(databaseAndRole(instance), 0);
    assertTrue(db.findOrganization(organization.id()).isEmpty());
    assertTrue(db.findDeployment(organization.id()).isEmpty());
  }

  @Test(dataProvider = "deleteFailures")
  public void delete_failure(String what, Map<String, String> settings, Map<String, Integer> failures, int notReadyReads, String expectedMessage) throws Exception {
    // Use case: A step of deleting that fails stops with an error that names what failed, and keeps the organization.
    // Deleting again carries on from there and removes everything.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);

    // The first try fails.
    cloud.failures.putAll(failures);
    cloud.notReadyReads = notReadyReads;
    ProvisioningException e = expectThrows(ProvisioningException.class, () -> service(settings).delete(organization, deployment));
    assertEquals(e.getMessage(), expectedMessage.replace("{{durableId}}", deployment.durableId()), what);
    assertTrue(db.findOrganization(organization.id()).isPresent(), what);
    assertEquals(state(organization), DeploymentState.DONE, what);

    // The second try finishes the job.
    cloud.failures.clear();
    cloud.notReadyReads = 1;
    service.delete(organization, deployment);
    assertTrue(cloud.records.isEmpty(), what);
    assertNull(cloud.object("/api/v1/namespaces/" + instance.namespace()), what);
    assertTrue(cloud.requests("GET", "/2020-05-31/distribution-tenant/" + FakeCloud.TENANT_ID).isEmpty() ||
        !cloud.requests("DELETE", "/2020-05-31/distribution-tenant").isEmpty(), what);
    assertEquals(databaseAndRole(instance), 0, what);
    assertTrue(db.findOrganization(organization.id()).isEmpty(), what);
  }

  @Test
  public void delete_nothingToDelete() throws Exception {
    // Use case: Deleting an instance of which nothing exists changes nothing in the cloud and deletes the
    // organization. A record for the cloud name that points at another instance is left alone.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.DONE);
    Instance instance = instance(organization, deployment);
    cloud.records.put("acme.fusionauth-free.cloud", "other.durable.fusionauth-free.cloud");
    cloud.records.put("zebra.fusionauth-free.cloud", instance.durableHost());

    service(Map.of()).delete(organization, deployment);

    // Each thing is looked for once, and nothing is changed.
    assertEquals(calls(cloud.requests), """
        GET /2013-04-01/hostedzone/{{zoneId}}/rrset
        GET /2020-05-31/distribution-tenant
        DELETE /api/v1/namespaces/{{namespace}}
        GET /api/v1/namespaces/{{namespace}}""".replace("{{namespace}}", instance.namespace()).replace("{{zoneId}}", ZONE_ID));
    assertEquals(cloud.records, Map.of("acme.fusionauth-free.cloud", "other.durable.fusionauth-free.cloud", "zebra.fusionauth-free.cloud", instance.durableHost()));
    assertTrue(db.findOrganization(organization.id()).isEmpty());
  }

  @Test
  public void delete_staleTenantRead() throws Exception {
    // Use case: A read of the tenant that still shows it turned on and deployed, just after it was turned off, does
    // not end the wait. The tenant is deleted at the version that CloudFront deployed with it turned off.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    cloud.requests.clear();
    cloud.staleTenantReads = 1;

    service.delete(organization, deployment);

    // One read of the old tenant, one of the change in progress, and one of the change deployed.
    assertEquals(cloud.requests("GET", "/2020-05-31/distribution-tenant/" + FakeCloud.TENANT_ID).size(), 3);
    assertEquals(cloud.requests("DELETE", "/2020-05-31/distribution-tenant").size(), 1);
    assertEquals(cloud.requests("DELETE", "/2020-05-31/distribution-tenant").getFirst().headers().get("If-Match"), "E2");
    assertTrue(db.findOrganization(organization.id()).isEmpty());
  }

  @DataProvider
  public Object[][] deleteFailures() {
    String namespace = "/api/v1/namespaces/fa-{{durableId}}";
    return new Object[][]{
        {"Route 53 rejects the lookup", Map.of(), Map.of("GET /2013-04-01/hostedzone", 403), 1,
            "Unable to delete the DNS record [acme.fusionauth-free.cloud]"},
        {"Route 53 rejects the change", Map.of(), Map.of("POST /2013-04-01/hostedzone", 403), 1,
            "Unable to delete the DNS record [acme.fusionauth-free.cloud]"},
        {"the record is never dropped", Map.of("provisioning.timeoutSeconds", "1"), Map.of(), Integer.MAX_VALUE,
            "Timed out after [1] seconds waiting for the DNS record [acme.fusionauth-free.cloud] to be dropped"},
        {"CloudFront rejects turning the tenant off", Map.of(), Map.of("PUT /2020-05-31/distribution-tenant", 403), 1,
            "Unable to turn off the CloudFront tenant for [{{durableId}}.durable.fusionauth-free.cloud]"},
        {"CloudFront rejects the delete", Map.of(), Map.of("DELETE /2020-05-31/distribution-tenant", 403), 1,
            "Unable to delete the CloudFront tenant for [{{durableId}}.durable.fusionauth-free.cloud]"},
        {"the cluster rejects the delete", Map.of(), Map.of("DELETE /api/v1/namespaces", 403), 1,
            "Unable to delete the Kubernetes object [" + namespace + "]. The cluster returned HTTP [403]: " +
            "[{\"kind\":\"Status\",\"status\":\"Failure\",\"message\":\"The fake cloud answered with this error.\"}]"},
        {"the admin login is wrong", Map.of("provisioning.database.username", "no_such_admin"), Map.of(), 1,
            "Unable to delete the database [fa_{{durableId}}]"}
    };
  }

  @Test
  public void deploymentService_create() throws Exception {
    // Use case: Creating a deployment starts the instance in the background, and it reaches the last step by itself.
    Organization organization = organization("acme", "Acme");
    Deployment created = new DeploymentService(db, service(Map.of()), Services.userService()).create(organization);
    instances.add(new Instance(organization, created));

    // The deployment is returned on its first step, with a durable id.
    assertEquals(created.state(), DeploymentState.CREATING_DATABASE);
    assertTrue(created.durableId().matches("[a-z0-9]{32}"), created.durableId());

    assertEventually("the deployment to finish", () -> state(organization) == DeploymentState.DONE);
    assertEquals(cloud.requests("POST", "/2020-05-31/distribution-tenant").size(), 1);
  }

  @Test
  public void deploymentService_delete() throws Exception {
    // Use case: Deleting through the deployment service marks the deployment as being deleted at once, deletes the
    // instance in the background, and the organization is gone when that ends.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    cloud.requests.clear();
    cloud.stateProbe = () -> db.findDeployment(organization.id()).map(Deployment::state).orElse(null);

    new DeploymentService(db, service, Services.userService()).delete(organization);
    assertEventually("the organization to be deleted", () -> db.findOrganization(organization.id()).isEmpty());

    // Every call was made while the deployment was marked as being deleted.
    assertFalse(cloud.requests.isEmpty());
    cloud.requests.forEach(request -> assertEquals(request.state(), DeploymentState.DELETING, request.method() + " " + request.path()));
    assertEquals(databaseAndRole(instance), 0);
  }

  @Test
  public void deploymentService_delete_claimed() throws Exception {
    // Use case: A deletion that is asked for while another app process still works on the instance is not started
    // then. The timer starts it once that process has let go of the instance.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of("provisioning.retryIntervalMilliseconds", "50"));
    service.provision(organization, deployment);
    service.resume();
    cloud.requests.clear();

    // Another process holds the claim, so the deletion is recorded and nothing is deleted.
    Instant now = Instant.now();
    assertTrue(db.claimDeployment(organization.id(), "another-process", now, now.plusSeconds(3600)));
    new DeploymentService(db, service, Services.userService()).delete(organization);
    Thread.sleep(300);
    assertEquals(state(organization), DeploymentState.DELETING);
    assertTrue(cloud.requests.isEmpty(), calls(cloud.requests));
    assertEquals(claimedBy(organization), "another-process");

    // The other process lets go, and the instance is deleted.
    db.releaseDeploymentClaim(organization.id(), "another-process");
    assertEventually("the organization to be deleted", () -> db.findOrganization(organization.id()).isEmpty());
    assertEquals(databaseAndRole(instance), 0);
  }

  @Test
  public void deploymentService_delete_noInstance() throws Exception {
    // Use case: An organization that this app has no instance for is deleted at once, with no call to the cloud:
    // one with no deployment, and any organization when provisioning is off.
    Organization noDeployment = organization("acme", "Acme");
    new DeploymentService(db, service(Map.of()), Services.userService()).delete(noDeployment);
    assertTrue(db.findOrganization(noDeployment.id()).isEmpty());

    Organization organization = organization("other", "Other");
    insertDeployment(organization, DeploymentState.DONE);
    Path file = Files.createTempFile("provisioning", ".properties");
    Files.writeString(file, "provisioning.enabled=false\n");
    ProvisioningService off = new ProvisioningService(new Configuration(file), db, Services.userService());
    services.add(off);
    Files.delete(file);

    new DeploymentService(db, off, Services.userService()).delete(organization);
    assertTrue(db.findOrganization(organization.id()).isEmpty());
    assertTrue(cloud.requests.isEmpty(), calls(cloud.requests));
  }

  @Test
  public void disabled() throws Exception {
    // Use case: With provisioning off, nothing is created and a deployment stays on its first step. Asking for an
    // instance directly is an error.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Path file = Files.createTempFile("provisioning", ".properties");
    Files.writeString(file, "provisioning.enabled=false\n");
    ProvisioningService service = new ProvisioningService(new Configuration(file), db, Services.userService());
    services.add(service);
    Files.delete(file);

    // Nothing that runs in the background does anything.
    assertFalse(service.enabled());
    service.start(organization, deployment);
    service.startDelete(organization, deployment);
    service.resume();
    service.startImageCache();

    IllegalStateException e = expectThrows(IllegalStateException.class, () -> service.provision(organization, deployment));
    assertEquals(e.getMessage(), "Provisioning is not enabled. Set [provisioning.enabled] to [true]");
    e = expectThrows(IllegalStateException.class, () -> service.delete(organization, deployment));
    assertEquals(e.getMessage(), "Provisioning is not enabled. Set [provisioning.enabled] to [true]");
    assertTrue(db.findOrganization(organization.id()).isPresent());
    assertEquals(state(organization), DeploymentState.CREATING_DATABASE);

    // The members are not sent anywhere, and there is no login to repair.
    service.memberJoined(organization.id(), adminId);
    service.memberLeft(organization.id(), adminId);
    e = expectThrows(IllegalStateException.class, () -> service.repairLogin(organization));
    assertEquals(e.getMessage(), "Provisioning is not enabled. Set [provisioning.enabled] to [true]");
    assertTrue(cloud.requests.isEmpty(), calls(cloud.requests));
    assertEquals(account("GET", "/api/application/" + organization.id()).statusCode(), 404);
  }

  @DataProvider
  public Object[][] firstTimeSetupNotShown() {
    Consumer<String> neverStarted = deployment -> {
    };
    Consumer<String> kickstartRunning = deployment -> firstStart(deployment, false, FIRST_TIME_SETUP);
    Consumer<String> noData = deployment -> firstStart(deployment, true, null);
    Consumer<String> notComplete = deployment -> firstStart(deployment, true, "{}");
    return new Object[][]{
        {"FusionAuth never creates its tables", neverStarted, null},
        {"Kickstart never finishes", kickstartRunning, FIRST_TIME_SETUP},
        {"FusionAuth holds no data", noData, ""},
        {"First Time Setup is not marked", notComplete, "{}"}
    };
  }

  @DataProvider
  public Object[][] failures() {
    String deployment = "/apis/apps/v1/namespaces/fa-{{durableId}}/deployments/fusionauth";
    return new Object[][]{
        {"the admin login is wrong", Map.of("provisioning.database.username", "no_such_admin"), Map.of(), 1,
            DeploymentState.CREATING_DATABASE, "Unable to create the database [fa_{{durableId}}]"},
        {"the admin secret cannot be read", Map.of("provisioning.database.secretARN", SECRET_ARN), Map.of("secretsmanager.GetSecretValue", 400), 1,
            DeploymentState.CREATING_DATABASE, "Unable to read the admin database login"},
        {"the cluster rejects a manifest", Map.of(), Map.of("PATCH /apis/apps", 403), 1,
            DeploymentState.CREATING_SERVER, "Unable to apply the Kubernetes object [" + deployment + "]. The cluster returned HTTP [403]: " +
            "[{\"kind\":\"Status\",\"status\":\"Failure\",\"message\":\"The fake cloud answered with this error.\"}]"},
        {"the cluster rejects a read", Map.of(), Map.of("GET /apis/apps", 403), 1,
            DeploymentState.STARTING_FUSIONAUTH, "Unable to read the Kubernetes object [" + deployment + "]. The cluster returned HTTP [403]: " +
            "[{\"kind\":\"Status\",\"status\":\"Failure\",\"message\":\"The fake cloud answered with this error.\"}]"},
        {"the Deployment is not there", Map.of("provisioning.timeoutSeconds", "1"), Map.of("GET /apis/apps", 404), 1,
            DeploymentState.STARTING_FUSIONAUTH, "Timed out after [1] seconds waiting for FusionAuth to start in the namespace [fa-{{durableId}}]"},
        {"FusionAuth never starts", Map.of("provisioning.timeoutSeconds", "1"), Map.of(), Integer.MAX_VALUE,
            DeploymentState.STARTING_FUSIONAUTH, "Timed out after [1] seconds waiting for FusionAuth to start in the namespace [fa-{{durableId}}]"},
        {"CloudFront rejects the tenant", Map.of(), Map.of("POST /2020-05-31/distribution-tenant", 403), 1,
            DeploymentState.CREATING_DATABASE, "Unable to create the CloudFront tenant for [{{durableId}}.durable.fusionauth-free.cloud]"},
        {"the cluster rejects starting the pod again", Map.of(), Map.of("restart", 403), 1,
            DeploymentState.CONFIGURING_DNS, "Unable to change the Kubernetes object [" + deployment + "]. The cluster returned HTTP [403]: " +
            "[{\"kind\":\"Status\",\"status\":\"Failure\",\"message\":\"The fake cloud answered with this error.\"}]"},
        {"the cluster rejects starting the pod again", Map.of(), Map.of("restart", 403), 1,
            DeploymentState.CONFIGURING_DNS, "Unable to change the Kubernetes object [" + deployment + "]. The cluster returned HTTP [403]: " +
            "[{\"kind\":\"Status\",\"status\":\"Failure\",\"message\":\"The fake cloud answered with this error.\"}]"},
        {"Route 53 rejects the lookup", Map.of(), Map.of("GET /2013-04-01/hostedzone", 403), 1,
            DeploymentState.CONFIGURING_DNS, "Unable to create the DNS record [acme.fusionauth-free.cloud]"},
        {"Route 53 rejects the record", Map.of(), Map.of("POST /2013-04-01/hostedzone", 403), 1,
            DeploymentState.CONFIGURING_DNS, "Unable to create the DNS record [acme.fusionauth-free.cloud]"}
    };
  }

  @Test
  public void email_delete() throws Exception {
    // Use case: The relay stops taking the login of an instance when its deletion starts, and deleting the instance
    // removes its tenant and configuration set from SES after the pod is gone.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(EMAIL);
    service.provision(organization, deployment);
    assertNotNull(smtpLogin(instance));

    // The deletion is stored before the work starts, which is what ends the login.
    db.updateDeploymentState(organization.id(), DeploymentState.DELETING);
    assertNull(smtpLogin(instance));

    cloud.requests.clear();
    service.delete(organization, deployment);

    // SES is called after the namespace is gone, and holds nothing of the instance.
    List<String> calls = cloud.requests.stream().map(request -> request.method() + " " + request.path()).toList();
    assertEquals(calls.subList(calls.lastIndexOf("GET /api/v1/namespaces/" + instance.namespace()) + 1, calls.size()), List.of(
        "POST /v2/email/tenants/resources/delete",
        "POST /v2/email/tenants/resources/delete",
        "POST /v2/email/tenants/delete",
        "DELETE /v2/email/configuration-sets/" + instance.durableId()));
    assertTrue(cloud.sesTenants.isEmpty(), cloud.sesTenants.toString());
    assertTrue(cloud.sesConfigurationSets.isEmpty(), cloud.sesConfigurationSets.toString());
    assertTrue(cloud.sesAssociations.isEmpty(), cloud.sesAssociations.toString());
    assertTrue(db.findOrganization(organization.id()).isEmpty());

    // Deleting an instance that has nothing in SES is not an error.
    Organization second = organization("globex", "Globex");
    Deployment secondDeployment = insertDeployment(second, DeploymentState.DELETING);
    instance(second, secondDeployment);
    service.delete(second, secondDeployment);
    assertTrue(db.findOrganization(second.id()).isEmpty());
  }

  @Test
  public void email_failure() throws Exception {
    // Use case: An instance is not deployed when SES refuses its tenant, so that no instance runs with email settings
    // that cannot work.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    cloud.failures.put("POST /v2/email/tenants", 403);

    ProvisioningException e = expectThrows(ProvisioningException.class, () -> service(EMAIL).provision(organization, deployment));
    assertEquals(e.getMessage(), "Unable to create the SES tenant [" + instance.durableId() + "]");
    assertEquals(state(organization), DeploymentState.CREATING_SERVER);
    assertTrue(cloud.applied().isEmpty());
    assertNull(smtpLogin(instance));
  }

  @Test
  public void email_provision() throws Exception {
    // Use case: With an email identity set, creating an instance creates its tenant and configuration set in SES,
    // makes its login to the relay, and gives the pod a kickstart file that sets the login as its email settings.
    Organization organization = organization("acme", "Acme \"Rockets\" \\ Co");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    String id = instance.durableId();
    cloud.stateProbe = () -> state(organization);

    service(EMAIL).provision(organization, deployment);
    assertEquals(state(organization), DeploymentState.DONE);

    // SES is called before anything is applied to the cluster. The first try to associate the new configuration set
    // is refused, as SES does, and tried again.
    List<Request> ses = cloud.requests.stream().filter(request -> request.path().startsWith("/v2/email")).toList();
    assertEquals(calls(ses), """
        POST /v2/email/tenants
        POST /v2/email/configuration-sets
        POST /v2/email/tenants/resources
        POST /v2/email/tenants/resources
        POST /v2/email/tenants/resources""");
    ses.forEach(request -> assertEquals(request.state(), DeploymentState.CREATING_SERVER));
    assertTrue(cloud.requests.indexOf(ses.getLast()) < cloud.requests.indexOf(cloud.applied().getFirst()));
    assertEquals(cloud.sesTenants, Set.of(id));
    assertEquals(cloud.sesConfigurationSets, Set.of(id));
    assertEquals(cloud.sesAssociations, Set.of(id + " " + ACCOUNT + ":identity/mail.fusionauth-free.cloud", id + " " + ACCOUNT + ":configuration-set/" + id));

    // The relay reads the login: the durable id, a hash of the password, and the only address it may send from.
    String secret = cloud.object("/api/v1/namespaces/" + instance.namespace() + "/secrets/fusionauth-kickstart");
    String password = decoded(secret, "smtp-password");
    assertTrue(password.matches("[A-Za-z0-9]{32}"), password);
    List<String> login = smtpLogin(instance);
    assertEquals(login.get(0), id);
    assertEquals(login.get(2), "acme@mail.fusionauth-free.cloud");

    // The hash is the form that Dovecot reads: the SHA-256 of the password and the salt, then the salt.
    assertTrue(login.get(1).startsWith("{SSHA256}"), login.get(1));
    byte[] hash = Base64.getDecoder().decode(login.get(1).substring("{SSHA256}".length()));
    assertEquals(hash.length, 48);
    MessageDigest digest = MessageDigest.getInstance("SHA-256");
    digest.update(password.getBytes(StandardCharsets.UTF_8));
    digest.update(hash, 32, 16);
    assertEquals(Arrays.copyOf(hash, 32), digest.digest());

    // The stored password is not the password, and decrypts for this organization.
    String stored = db.findDeploymentSMTPPassword(organization.id()).orElseThrow();
    assertFalse(stored.contains(password));
    assertEquals(new APIKeyCipher(API_KEY_ENCRYPTION_KEY).decrypt(organization.id(), stored), password);

    // The pod is given the login. The password is only in the Secret, and the sender name has lost the characters
    // that the kickstart file cannot hold.
    assertEquals(decoded(secret, "smtp-sender-name"), "Acme Rockets  Co");
    Map<String, String> values = new HashMap<>(values(instance, assertDatabase(instance)));
    values.put("smtpHost", "smtp.mail-relay.svc.cluster.local");
    values.put("smtpPasswordBase64", encoded(secret, "smtp-password"));
    values.put("smtpSender", "acme@mail.fusionauth-free.cloud");
    values.put("smtpSenderNameBase64", encoded(secret, "smtp-sender-name"));
    values.put("smtpUsername", id);
    String pod = cloud.object("/apis/apps/v1/namespaces/" + instance.namespace() + "/deployments/fusionauth");
    assertEquals(pod, manifest("deployment.yaml", values));
    assertFalse(pod.contains(password), pod);

    // The kickstart file sets the issuer, creates the email templates, then sets the email settings of the default
    // tenant, all before the first user. It holds no marker line.
    String file = cloud.object("/api/v1/namespaces/" + instance.namespace() + "/configmaps/fusionauth-kickstart");
    assertEquals(file, manifest("kickstart-config-map.yaml", values));
    assertTrue(file.contains("\"issuer\": \"#{ENV.KICKSTART_URL}\""), file);
    assertTrue(file.indexOf("\"issuer\"") < file.indexOf("/api/email/template/"), file);
    assertTrue(file.indexOf("\"defaultHtmlTemplate\": \"@{email-verification.html.ftl}\"") < file.indexOf("emailConfiguration"), file);
    assertTrue(file.indexOf("emailConfiguration") < file.indexOf("/api/user/registration"), file);
    assertTrue(pod.contains("value: \"https://" + instance.cloudHost() + "\""), pod);
    assertFalse(file.contains("@email"), file);
    assertFalse(file.contains(password), file);

    // The instance may reach the relay, and nothing else new.
    String policy = cloud.object("/apis/networking.k8s.io/v1/namespaces/" + instance.namespace() + "/networkpolicies/fusionauth");
    assertTrue(policy.contains("kubernetes.io/metadata.name: mail-relay"), policy);
  }

  @Test
  public void email_provisionAgain() throws Exception {
    // Use case: Creating an instance a second time keeps its relay password and creates nothing new in SES, because
    // the instance is only given the password once.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(EMAIL);
    String secretPath = "/api/v1/namespaces/" + instance.namespace() + "/secrets/fusionauth-kickstart";

    // The first run.
    service.provision(organization, deployment);
    String password = decoded(cloud.object(secretPath), "smtp-password");
    List<String> login = smtpLogin(instance);

    // The second run, for the deployment as it is now stored.
    service.provision(organization, db.findDeployment(organization.id()).orElseThrow());
    assertEquals(decoded(cloud.object(secretPath), "smtp-password"), password);
    assertEquals(smtpLogin(instance), login);
    assertEquals(cloud.sesTenants, Set.of(instance.durableId()));
    assertEquals(cloud.sesConfigurationSets, Set.of(instance.durableId()));
    assertEquals(cloud.sesAssociations.size(), 2);
    assertEquals(state(organization), DeploymentState.DONE);
  }

  @Test
  public void login_delete() throws Exception {
    // Use case: Deleting an instance deletes its application from the account FusionAuth, and with it the
    // registrations of the members.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    assertTrue(registered(organization, ownerId));

    service.delete(organization, deployment);

    assertEquals(account("GET", "/api/application/" + organization.id()).statusCode(), 404);
    assertFalse(registered(organization, ownerId));
  }

  @Test
  public void login_memberJoined() throws Exception {
    // Use case: A member who accepts an invitation is registered with the application of the instance and becomes an
    // admin in the instance. A member who is removed loses both.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    MembershipService memberships = new MembershipService(db, service);
    insertMember(organization, adminId, Role.CONTRIBUTOR, MembershipState.PENDING);

    // Joining.
    memberships.acceptInvitation(organization.id(), adminId);
    assertTrue(registered(organization, adminId));
    assertEquals(cloud.instanceUsers.get("admin@fusionauth.io").adminRoles(), List.of("admin"));

    // Being removed by the owner.
    memberships.remove(organization.id(), adminId, new User(ownerId, "test@fusionauth.io"));
    assertFalse(registered(organization, adminId));
    assertTrue(cloud.instanceUsers.isEmpty(), cloud.instanceUsers.toString());
    assertTrue(db.findMember(organization.id(), adminId).isEmpty());

    // The owner is still registered.
    assertTrue(registered(organization, ownerId));
  }

  @Test
  public void login_memberJoined_instanceFails() throws Exception {
    // Use case: When the instance refuses the call that makes a new member an admin, the member still joins and is
    // still registered with the application. Repairing the login later makes them an admin.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    insertMember(organization, adminId, Role.CONTRIBUTOR, MembershipState.PENDING);
    cloud.instanceAPIKey = "another-key";

    new MembershipService(db, service).acceptInvitation(organization.id(), adminId);

    assertEquals(db.findMember(organization.id(), adminId).orElseThrow().state(), MembershipState.ACTIVE);
    assertTrue(registered(organization, adminId));
    assertTrue(cloud.instanceUsers.isEmpty(), cloud.instanceUsers.toString());
  }

  @Test
  public void login_memberJoined_notDeployed() throws Exception {
    // Use case: A member who joins before the instance is created is not sent anywhere then. Creating the instance
    // registers every active member, and makes each one but the first owner an admin after kickstart has run.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    insertMember(organization, adminId, Role.CONTRIBUTOR, MembershipState.PENDING);
    UUID pendingId = UUID.randomUUID();
    insertMember(organization, pendingId, Role.CONTRIBUTOR, MembershipState.PENDING);

    new MembershipService(db, service).acceptInvitation(organization.id(), adminId);
    assertEquals(account("GET", "/api/application/" + organization.id()).statusCode(), 404);
    assertTrue(cloud.requests.isEmpty(), calls(cloud.requests));

    cloud.stateProbe = () -> state(organization);
    service.provision(organization, deployment);

    // The owner is created by kickstart, so only the other active member is created over the API.
    assertTrue(registered(organization, ownerId));
    assertTrue(registered(organization, adminId));
    assertFalse(registered(organization, pendingId));
    assertEquals(cloud.instanceUsers.keySet(), Set.of("admin@fusionauth.io"));
    assertEquals(cloud.requests("POST", "/api/user/registration").getFirst().state(), DeploymentState.CONFIGURING_DNS);
  }

  @Test
  public void login_memberLeft() throws Exception {
    // Use case: A member who leaves can no longer log in to the instance. If the account FusionAuth does not delete
    // the registration, the member is not removed.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    insertMember(organization, adminId, Role.CONTRIBUTOR, MembershipState.PENDING);
    new MembershipService(db, service).acceptInvitation(organization.id(), adminId);

    // The account FusionAuth refuses the key, so nothing changes.
    MembershipService broken = new MembershipService(db, service(Map.of("fusionauth.apiKey", "not-the-key")));
    ProvisioningException e = expectThrows(ProvisioningException.class, () -> broken.leave(organization.id(), new User(adminId, "admin@fusionauth.io")));
    assertEquals(e.getMessage(), "Unable to delete the registration of the user [" + adminId + "] with the application [" + organization.id() +
        "] in the account FusionAuth. It returned HTTP [401]: []");
    assertTrue(db.findMember(organization.id(), adminId).isPresent());
    assertTrue(registered(organization, adminId));

    // With the right key, the member leaves.
    new MembershipService(db, service).leave(organization.id(), new User(adminId, "admin@fusionauth.io"));
    assertTrue(db.findMember(organization.id(), adminId).isEmpty());
    assertFalse(registered(organization, adminId));
    assertTrue(cloud.instanceUsers.isEmpty(), cloud.instanceUsers.toString());
  }

  @Test
  public void login_noOwner() throws Exception {
    // Use case: An organization with no active owner has nobody to make the first admin, so the pod is not created.
    Organization organization = insertOrganization("acme", "Acme");
    organizations.add(organization);
    insertMember(organization, adminId, Role.CONTRIBUTOR, MembershipState.ACTIVE);
    insertMember(organization, ownerId, Role.OWNER, MembershipState.PENDING);
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);

    ProvisioningException e = expectThrows(ProvisioningException.class, () -> service(Map.of()).provision(organization, deployment));
    assertEquals(e.getMessage(), "The cloud id [acme] has no active owner to make the first admin of its instance");
    assertEquals(state(organization), DeploymentState.CREATING_SERVER);
    assertTrue(cloud.applied().isEmpty());
  }

  @Test
  public void login_provision() throws Exception {
    // Use case: Creating an instance creates its application in the account FusionAuth, registers the owner with it,
    // and gives the pod a kickstart file with the owner's email, a new API key, and the application's client secret.
    // The API key is stored encrypted.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);

    service(Map.of()).provision(organization, deployment);

    // The application lets the members log in at both names of the instance, and only members.
    HttpResponse<String> response = account("GET", "/api/application/" + organization.id());
    assertEquals(response.statusCode(), 200);
    assertTrue(response.body().contains("https://" + instance.cloudHost() + "/oauth2/callback"), response.body());
    assertTrue(response.body().contains("https://" + instance.durableHost() + "/oauth2/callback"), response.body());
    assertTrue(Pattern.compile("\"requireRegistration\"\\s*:\\s*true").matcher(response.body()).find(), response.body());
    assertTrue(registered(organization, ownerId));

    // The Secret holds what kickstart must not show in the pod's manifest.
    String secret = cloud.object("/api/v1/namespaces/" + instance.namespace() + "/secrets/fusionauth-kickstart");
    String apiKey = decoded(secret, "api-key");
    assertEquals(decoded(secret, "admin-email"), "test@fusionauth.io");
    assertTrue(apiKey.matches("[A-Za-z0-9]{64}"));
    assertEquals(decoded(secret, "client-secret"), clientSecret(response.body()));

    // The kickstart file is given to the pod, with the application as the client of the identity provider.
    String pod = cloud.object("/apis/apps/v1/namespaces/" + instance.namespace() + "/deployments/fusionauth");
    assertTrue(pod.contains("/usr/local/fusionauth/kickstart/kickstart.json"), pod);
    assertTrue(pod.contains(organization.id().toString()), pod);
    assertFalse(pod.contains(apiKey), pod);
    String file = cloud.object("/api/v1/namespaces/" + instance.namespace() + "/configmaps/fusionauth-kickstart");
    assertTrue(file.contains(LoginProvisioner.IDENTITY_PROVIDER_ID), file);
    assertFalse(file.contains(apiKey), file);

    // No license key is set, so the file names no license.
    assertFalse(file.contains("licenseId"), file);
    assertTrue(secret.contains("license-key: \"\""), secret);

    // The app is not set up to send email, so the file sets no email settings, nothing is created in SES, and the
    // relay has no login for the instance.
    assertFalse(file.contains("emailConfiguration"), file);
    assertFalse(file.contains("/api/email/template/"), file);
    assertTrue(file.contains("\"issuer\": \"#{ENV.KICKSTART_URL}\""), file);
    assertFalse(file.contains("@email"), file);
    assertTrue(secret.contains("smtp-password: \"\""), secret);
    assertTrue(cloud.requests("POST", "/v2/email").isEmpty());
    assertNull(smtpLogin(instance));

    // The stored key is not the key, and only decrypts for this organization.
    String stored = db.findDeploymentAPIKey(organization.id()).orElseThrow();
    assertFalse(stored.contains(apiKey));
    APIKeyCipher cipher = new APIKeyCipher(API_KEY_ENCRYPTION_KEY);
    assertEquals(cipher.decrypt(organization.id(), stored), apiKey);
    expectThrows(ProvisioningException.class, () -> cipher.decrypt(UUID.randomUUID(), stored));

    // The app made no call to the instance, because kickstart creates the only member.
    assertTrue(cloud.requests("GET", "/api/user").isEmpty());
    assertTrue(cloud.instanceUsers.isEmpty());
  }

  @Test(dataProvider = "licenseKeys")
  public void login_license(String useCase, Map<String, String> settings, String secretValue, String expected) throws Exception {
    // Use case: The license key comes from the setting or from the secret, and the kickstart file activates it. With
    // no key, or a secret that has no value yet, the instance is created without a license.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    cloud.adminSecret = secretValue;

    service(settings).provision(organization, deployment);

    String secret = cloud.object("/api/v1/namespaces/" + instance.namespace() + "/secrets/fusionauth-kickstart");
    String file = cloud.object("/api/v1/namespaces/" + instance.namespace() + "/configmaps/fusionauth-kickstart");
    String pod = cloud.object("/apis/apps/v1/namespaces/" + instance.namespace() + "/deployments/fusionauth");
    assertTrue(pod.contains("KICKSTART_LICENSE_ID"), useCase);
    if (expected == null) {
      assertTrue(secret.contains("license-key: \"\""), useCase);
      assertFalse(file.contains("licenseId"), useCase);
      return;
    }

    // Only the Secret holds the key. The file reads it from the pod's variable.
    assertEquals(decoded(secret, "license-key"), expected, useCase);
    assertTrue(file.contains("\"licenseId\": \"#{ENV.KICKSTART_LICENSE_ID}\","), file);
    assertFalse(file.contains(expected), useCase);
    assertFalse(pod.contains(expected), useCase);
  }

  @DataProvider
  public Object[][] licenseKeys() {
    String arn = "arn:aws:secretsmanager:us-east-2:123456789012:secret:license";
    return new Object[][]{
        {"the key is a setting", Map.of("provisioning.license.key", "license-from-setting"), "{}", "license-from-setting"},
        {"the key is in the secret", Map.of("provisioning.license.secretARN", arn), " license-from-secret\n", "license-from-secret"},
        {"the secret wins over the setting", Map.of("provisioning.license.secretARN", arn, "provisioning.license.key", "license-from-setting"), "license-from-secret", "license-from-secret"},
        {"the secret has no value", Map.of("provisioning.license.secretARN", arn), null, null},
        {"the secret is blank", Map.of("provisioning.license.secretARN", arn), " ", null}
    };
  }

  @Test
  public void login_provisionAgain() throws Exception {
    // Use case: Provisioning again keeps the API key and the client secret, because FusionAuth only reads the
    // kickstart file the first time it starts.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    String path = "/api/v1/namespaces/" + instance.namespace() + "/secrets/fusionauth-kickstart";

    service.provision(organization, deployment);
    String first = cloud.object(path);
    String stored = db.findDeploymentAPIKey(organization.id()).orElseThrow();

    service.provision(organization, db.findDeployment(organization.id()).orElseThrow());
    assertEquals(cloud.object(path), first);
    assertEquals(db.findDeploymentAPIKey(organization.id()).orElseThrow(), stored);
  }

  @Test
  public void login_repair() throws Exception {
    // Use case: Repairing the login puts back everything the login needs: the application, the registrations of the
    // active members, the identity provider, and an admin user for each active member. Nothing is deleted.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    insertMember(organization, adminId, Role.CONTRIBUTOR, MembershipState.ACTIVE);
    String apiKey = decoded(cloud.object("/api/v1/namespaces/" + instance.namespace() + "/secrets/fusionauth-kickstart"), "api-key");

    // The instance as a customer could leave it: no identity provider, the owner without the admin role, another
    // member with a user but no registration, and a user who is not a member.
    cloud.instanceAPIKey = apiKey;
    cloud.instanceUsers.put("test@fusionauth.io", new FakeCloud.InstanceUser(UUID.randomUUID().toString(), List.of("user_manager")));
    cloud.instanceUsers.put("admin@fusionauth.io", new FakeCloud.InstanceUser(UUID.randomUUID().toString(), null));
    cloud.instanceUsers.put("customer@example.com", new FakeCloud.InstanceUser(UUID.randomUUID().toString(), null));
    account("DELETE", "/api/application/" + organization.id() + "?hardDelete=true");

    service.repairLogin(organization);

    // The account FusionAuth.
    HttpResponse<String> response = account("GET", "/api/application/" + organization.id());
    assertEquals(response.statusCode(), 200);
    String clientSecret = clientSecret(response.body());
    assertTrue(registered(organization, ownerId));
    assertTrue(registered(organization, adminId));

    // The instance. The identity provider has the secret of the new application.
    assertEquals(cloud.requests("PUT", "/api/identity-provider").size(), 1);
    assertEquals(cloud.requests("POST", "/api/identity-provider").getFirst().path(), "/api/identity-provider/" + LoginProvisioner.IDENTITY_PROVIDER_ID);
    assertTrue(cloud.identityProvider.contains(clientSecret));
    assertTrue(cloud.identityProvider.contains(organization.id().toString()));
    assertTrue(cloud.identityProvider.contains("LinkByEmailForExistingUser"), cloud.identityProvider);
    assertEquals(cloud.instanceUsers.get("test@fusionauth.io").adminRoles(), List.of("admin"));
    assertEquals(cloud.instanceUsers.get("admin@fusionauth.io").adminRoles(), List.of("admin"));
    assertNull(cloud.instanceUsers.get("customer@example.com").adminRoles());

    // A second repair replaces the identity provider that is now there.
    cloud.requests.clear();
    service.repairLogin(organization);
    assertEquals(cloud.requests("PUT", "/api/identity-provider").size(), 1);
    assertTrue(cloud.requests("POST", "/api/identity-provider").isEmpty());
    assertTrue(cloud.requests("POST", "/api/user").isEmpty());
    assertTrue(cloud.requests("PUT", "/api/user").isEmpty());
  }

  @Test
  public void login_repair_keyRefused() throws Exception {
    // Use case: An instance whose admin deleted the API key cannot be repaired, and the error says why.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    cloud.instanceAPIKey = "another-key";

    ProvisioningException e = expectThrows(ProvisioningException.class, () -> service.repairLogin(organization));
    assertEquals(e.getMessage(), "Unable to set the identity provider of the instance [" + deployment.durableId() + "]. The instance refused the API key");
  }

  @Test
  public void login_repair_notCreated() throws Exception {
    // Use case: An instance that is still being created has no login to repair.
    Organization organization = organization("acme", "Acme");
    insertDeployment(organization, DeploymentState.STARTING_FUSIONAUTH);

    ProvisioningException e = expectThrows(ProvisioningException.class, () -> service(Map.of()).repairLogin(organization));
    assertEquals(e.getMessage(), "The instance of the cloud id [acme] is not created yet");
    assertTrue(cloud.requests.isEmpty(), calls(cloud.requests));
  }

  @DataProvider
  public Object[][] notPostgreSQLURLs() {
    return new Object[][]{
        {"provisioning.database.instanceURL", "The instance database URL [postgres://db.internal/postgres] must start with [jdbc:postgresql://]"},
        {"provisioning.database.url", "The admin database URL [postgres://db.internal/postgres] must start with [jdbc:postgresql://]"}
    };
  }

  @Test
  public void provision() throws Exception {
    // Use case: Provisioning creates the CloudFront tenant first, so that CloudFront deploys it while the database
    // and the Kubernetes objects are created, and waits for it at the DNS step. Each step is stored in the deployment
    // as it starts. Nothing waits for the DNS record to spread.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    String namespace = instance.namespace();
    cloud.stateProbe = () -> state(organization);

    service(Map.of()).provision(organization, deployment);
    assertEquals(state(organization), DeploymentState.DONE);

    // While the DNS step runs, the pod is started again and waited for. Those calls arrive between the others.
    String deploymentPath = "/apis/apps/v1/namespaces/" + namespace + "/deployments/fusionauth";
    List<Request> restart = cloud.requests.stream().filter(request -> request.path().equals(deploymentPath) && request.state() == DeploymentState.CONFIGURING_DNS).toList();
    assertEquals(calls(restart), """
        PATCH {{path}}
        GET {{path}}
        GET {{path}}""".replace("{{path}}", deploymentPath));

    // Every other call, in order. Each thing that is waited for is read twice: not ready, then ready. The DNS change
    // is never read.
    List<Request> others = cloud.requests.stream().filter(request -> !restart.contains(request)).toList();
    assertEquals(calls(others), """
        GET /2020-05-31/distribution-tenant
        POST /2020-05-31/distribution-tenant
        PATCH /api/v1/namespaces/{{namespace}}
        PATCH /api/v1/namespaces/{{namespace}}/secrets/fusionauth-database
        PATCH /api/v1/namespaces/{{namespace}}/secrets/fusionauth-kickstart
        PATCH /api/v1/namespaces/{{namespace}}/configmaps/fusionauth-kickstart
        PATCH /api/v1/namespaces/{{namespace}}/resourcequotas/fusionauth
        PATCH /apis/networking.k8s.io/v1/namespaces/{{namespace}}/networkpolicies/fusionauth
        PATCH /apis/apps/v1/namespaces/{{namespace}}/deployments/fusionauth
        PATCH /api/v1/namespaces/{{namespace}}/services/fusionauth
        GET /apis/apps/v1/namespaces/{{namespace}}/deployments/fusionauth
        GET /apis/apps/v1/namespaces/{{namespace}}/deployments/fusionauth
        GET /2020-05-31/distribution-tenant/{{tenantId}}
        GET /2020-05-31/distribution-tenant/{{tenantId}}
        GET /2013-04-01/hostedzone/{{zoneId}}/rrset
        POST /2013-04-01/hostedzone/{{zoneId}}/rrset/""".replace("{{namespace}}", namespace)
                                                        .replace("{{tenantId}}", FakeCloud.TENANT_ID)
                                                        .replace("{{zoneId}}", ZONE_ID));

    // The step that was stored when each call arrived. The tenant is created in the first step and read in the last.
    for (Request request : others) {
      DeploymentState expected = request.path().equals("/2020-05-31/distribution-tenant") ? DeploymentState.CREATING_DATABASE :
          request.method().equals("PATCH") ? DeploymentState.CREATING_SERVER :
          request.path().startsWith("/apis/") ? DeploymentState.STARTING_FUSIONAUTH : DeploymentState.CONFIGURING_DNS;
      assertEquals(request.state(), expected, request.method() + " " + request.path());
    }

    // First Time Setup is marked as not complete in the instance's database, and nothing else in it has changed.
    assertEquals(firstTimeSetup(instance), FIRST_TIME_SETUP.replace("\"complete\":true", "\"complete\":false"));

    // The pod is started again by a change to an annotation of its template, which leaves the manifest as it was.
    Request patch = restart.getFirst();
    assertEquals(patch.query(), RESTART_QUERY);
    assertEquals(patch.headers().get("Content-Type"), "application/merge-patch+json");
    assertTrue(patch.headers().get("Authorization").startsWith("Bearer k8s-aws-v1."), patch.headers().get("Authorization"));
    assertTrue(patch.body().matches("""
        \\{
          "spec": \\{
            "template": \\{
              "metadata": \\{
                "annotations": \\{
                  "fusionauth-free.cloud/restarted-at": "\\d{4}-\\d{2}-\\d{2}T[0-9:.]+Z"
                }
              }
            }
          }
        }"""), patch.body());

    // The database and its role exist, and the role's password is the one given to the pod.
    String password = assertDatabase(instance);

    // Every Kubernetes object is the manifest with this instance's values, applied with a login token.
    Map<String, String> values = values(instance, password);
    List<Request> applied = cloud.applied();
    List<String> manifests = List.of("namespace.yaml", "secret.yaml", "kickstart-secret.yaml", "kickstart-config-map.yaml", "resource-quota.yaml",
        "network-policy.yaml", "deployment.yaml", "service.yaml");
    for (int i = 0; i < manifests.size(); i++) {
      Request request = applied.get(i);
      assertEquals(request.body(), manifest(manifests.get(i), values), manifests.get(i));
      assertEquals(request.query(), APPLY_QUERY);
      assertEquals(request.headers().get("Content-Type"), "application/apply-patch+yaml");
      assertTrue(request.headers().get("Authorization").startsWith("Bearer k8s-aws-v1."), request.headers().get("Authorization"));
    }

    // The tenant holds both names, and passes the durable id to the distribution.
    String tenant = cloud.requests("POST", "/2020-05-31/distribution-tenant").getFirst().body();
    assertEquals(texts(tenant, "DistributionId"), List.of("dist_test"));
    assertEquals(texts(tenant, "ConnectionGroupId"), List.of("cg_test"));
    assertEquals(texts(tenant, "Domain"), List.of(instance.durableHost(), instance.cloudHost()));
    assertEquals(texts(tenant, "Name"), List.of(instance.durableId(), "durableId"));
    assertEquals(texts(tenant, "Value"), List.of(instance.durableId()));
    assertEquals(texts(tenant, "Enabled"), List.of("true"));
    assertEquals(cloud.requests("GET", "/2020-05-31/distribution-tenant").getFirst().query(), "domain=" + instance.durableHost());

    // The cloud name points at the durable name. The record is only created after a look for one that is there
    // already, and in a way that cannot replace one.
    assertEquals(cloud.requests("GET", "/2013-04-01/hostedzone").getFirst().query(), "name=acme.fusionauth-free.cloud&type=CNAME&maxitems=1");
    String record = cloud.requests("POST", "/2013-04-01/hostedzone").getFirst().body();
    assertEquals(texts(record, "Action"), List.of("CREATE"));
    assertEquals(texts(record, "Name"), List.of("acme.fusionauth-free.cloud"));
    assertEquals(texts(record, "Type"), List.of("CNAME"));
    assertEquals(texts(record, "TTL"), List.of("300"));
    assertEquals(texts(record, "Value"), List.of(instance.durableHost()));
  }

  @Test
  public void provision_adminSecret() throws Exception {
    // Use case: When a secret is named, the admin login is read from it for the instance, and the username and
    // password settings are not used.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    cloud.adminSecret = """
        {
          "username": "{{username}}",
          "password": "{{password}}"
        }""".replace("{{username}}", main.config.get("db.username")).replace("{{password}}", main.config.get("db.password"));

    service(Map.of("provisioning.database.secretARN", SECRET_ARN, "provisioning.database.username", "no_such_admin")).provision(organization, deployment);

    // The secret was asked for by its ARN, and its login created the database.
    Request request = cloud.requests("POST", "/").stream().filter(r -> r.path().equals("/")).findFirst().orElseThrow();
    assertEquals(request.headers().get("X-Amz-Target"), "secretsmanager.GetSecretValue");
    assertEquals(request.body(), """
        {"SecretId":"{{arn}}"}""".replace("{{arn}}", SECRET_ARN));
    assertDatabase(instance);
  }

  @Test
  public void provision_again() throws Exception {
    // Use case: Provisioning an instance a second time creates nothing new. It replaces the database password and
    // changes the Deployment, so that the pod starts again with the new password.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    String deploymentPath = "/apis/apps/v1/namespaces/" + instance.namespace() + "/deployments/fusionauth";

    // The first run.
    service.provision(organization, deployment);
    String firstPassword = assertDatabase(instance);
    String firstDeployment = cloud.object(deploymentPath);

    // The second run, for the deployment as it is now stored.
    service.provision(organization, db.findDeployment(organization.id()).orElseThrow());
    String secondPassword = assertDatabase(instance);
    assertNotEquals(secondPassword, firstPassword);
    assertFalse(matches(instance, firstPassword));
    assertNotEquals(cloud.object(deploymentPath), firstDeployment);
    assertEquals(cloud.object(deploymentPath), manifest("deployment.yaml", values(instance, secondPassword)));

    // The tenant was found by its durable name and the record by the cloud name. Neither was created again, and the
    // deployment is still done.
    assertEquals(cloud.requests("POST", "/2020-05-31/distribution-tenant").size(), 1);
    assertEquals(cloud.requests("GET", "/2020-05-31/distribution-tenant").stream().filter(request -> request.query() != null).count(), 2);
    assertEquals(cloud.requests("GET", "/2013-04-01/hostedzone").size(), 2);
    assertEquals(cloud.requests("POST", "/2013-04-01/hostedzone").size(), 1);
    assertEquals(cloud.records, Map.of("acme.fusionauth-free.cloud", instance.durableHost()));
    assertEquals(state(organization), DeploymentState.DONE);

    // First Time Setup was already shown, so only the first run started the pod again for it.
    assertEquals(firstTimeSetup(instance), FIRST_TIME_SETUP.replace("\"complete\":true", "\"complete\":false"));
    assertEquals(cloud.requests("PATCH", deploymentPath).stream().filter(request -> RESTART_QUERY.equals(request.query())).count(), 1);
  }

  @Test(dataProvider = "failures")
  public void provision_failure(String what, Map<String, String> settings, Map<String, Integer> failures, int notReadyReads,
                                DeploymentState expectedState, String expectedMessage) throws Exception {
    // Use case: A step that fails stops provisioning with an error that names what failed, and leaves the deployment
    // on that step.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    cloud.failures.putAll(failures);
    cloud.notReadyReads = notReadyReads;

    ProvisioningException e = expectThrows(ProvisioningException.class, () -> service(settings).provision(organization, deployment));
    assertEquals(e.getMessage(), expectedMessage.replace("{{durableId}}", deployment.durableId()), what);
    assertEquals(state(organization), expectedState, what);
  }

  @Test(dataProvider = "firstTimeSetupNotShown")
  public void provision_firstTimeSetupNotShown(String what, Consumer<String> podStarted, String expected) throws Exception {
    // Use case: When Kickstart never finishes, or has not marked First Time Setup as complete, nothing is changed in
    // the instance's database, the pod is not started again, and the instance is still created.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    cloud.podStarted = podStarted;

    service(Map.of("provisioning.timeoutSeconds", "1")).provision(organization, deployment);

    assertEquals(state(organization), DeploymentState.DONE, what);
    assertEquals(firstTimeSetup(instance), expected, what);
    assertEquals(cloud.requests.stream().filter(request -> RESTART_QUERY.equals(request.query())).count(), 0, what);
  }

  @Test
  public void provision_gateway() throws Exception {
    // Use case: Naming a gateway adds a route from it to the instance, and only that gateway's namespace may call
    // the instance.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);

    service(Map.of("provisioning.kubernetes.gatewayName", "edge", "provisioning.kubernetes.gatewayNamespace", "gateways")).provision(organization, deployment);

    // The route is applied last, after the Service it points at.
    Map<String, String> values = new HashMap<>(values(instance, assertDatabase(instance)));
    values.put("gatewayName", "edge");
    values.put("gatewayNamespace", "gateways");
    List<Request> applied = cloud.applied();
    assertEquals(applied.size(), 9);
    assertEquals(applied.getLast().path(), "/apis/gateway.networking.k8s.io/v1/namespaces/" + instance.namespace() + "/httproutes/fusionauth");
    assertEquals(applied.getLast().body(), manifest("http-route.yaml", values));
    assertEquals(applied.get(5).body(), manifest("network-policy.yaml", values));
  }

  @Test
  public void provision_instanceURL() throws Exception {
    // Use case: When instances reach the database server at another address than the app does, the database is still
    // created over the admin URL, and the pod is given the instance URL with its own database name.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);

    service(Map.of("provisioning.database.instanceURL", "jdbc:postgresql://db.internal:6432/postgres?sslmode=require")).provision(organization, deployment);

    Map<String, String> values = new HashMap<>(values(instance, assertDatabase(instance)));
    values.put("databaseURL", "jdbc:postgresql://db.internal:6432/" + instance.databaseName() + "?sslmode=require");
    assertEquals(cloud.applied().get(6).body(), manifest("deployment.yaml", values));
  }

  @Test(dataProvider = "notPostgreSQLURLs")
  public void provision_notPostgreSQLURL(String setting, String expectedMessage) {
    // Use case: A database URL that is not a PostgreSQL JDBC URL is rejected when the service is built.
    IllegalArgumentException e = expectThrows(IllegalArgumentException.class, () -> service(Map.of(setting, "postgres://db.internal/postgres")));
    assertEquals(e.getMessage(), expectedMessage);
  }

  @Test
  public void provision_recordTaken() throws Exception {
    // Use case: A cloud name that already points somewhere else is never taken over. Provisioning stops with an error
    // that names where it points, and the record stays as it was.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    cloud.records.put("acme.fusionauth-free.cloud", "other.durable.fusionauth-free.cloud");

    ProvisioningException e = expectThrows(ProvisioningException.class, () -> service(Map.of()).provision(organization, deployment));
    assertEquals(e.getMessage(), "The DNS record [acme.fusionauth-free.cloud] already exists and points at [other.durable.fusionauth-free.cloud]");
    assertEquals(state(organization), DeploymentState.CONFIGURING_DNS);
    assertEquals(cloud.records, Map.of("acme.fusionauth-free.cloud", "other.durable.fusionauth-free.cloud"));
    assertTrue(cloud.requests("POST", "/2013-04-01/hostedzone").isEmpty());
  }

  @Test
  public void provision_unsafeSetting() {
    // Use case: A setting that could change the structure of a manifest is rejected before anything is applied with it.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);

    IllegalArgumentException e = expectThrows(IllegalArgumentException.class,
        () -> service(Map.of("provisioning.fusionauth.image", "fusionauth\"\n          command: [sh]")).provision(organization, deployment));
    assertEquals(e.getMessage(), "The value of [image] holds a character that is not allowed in the Kubernetes manifest [deployment.yaml]");
    assertTrue(cloud.requests("PATCH", "/apis/apps").isEmpty());
  }

  @Test
  public void resume() throws Exception {
    // Use case: Resuming starts every unfinished deployment again from the first step, without moving its stored step
    // backward, and leaves finished deployments alone.
    Organization unfinished = organization("acme", "Acme");
    Deployment deployment = insertDeployment(unfinished, DeploymentState.STARTING_FUSIONAUTH);
    Instance instance = instance(unfinished, deployment);
    Organization finished = organization("other", "Other");
    Deployment finishedDeployment = insertDeployment(finished, DeploymentState.DONE);
    cloud.stateProbe = () -> state(unfinished);

    service(Map.of()).resume();
    assertEventually("the deployment to finish", () -> state(unfinished) == DeploymentState.DONE);

    // The earlier steps ran again, while the deployment stayed on the step it had reached.
    assertDatabase(instance);
    List<Request> applied = cloud.applied();
    assertEquals(applied.size(), 8);
    applied.forEach(request -> assertEquals(request.state(), DeploymentState.STARTING_FUSIONAUTH));

    // Nothing was done for the finished deployment.
    assertTrue(cloud.requests.stream().noneMatch(request -> request.path().contains(finishedDeployment.durableId())));
  }

  @Test
  public void resume_deleting() throws Exception {
    // Use case: Resuming carries on deleting an instance that was being deleted when the app stopped, and does not
    // create it again.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of());
    service.provision(organization, deployment);
    db.updateDeploymentState(organization.id(), DeploymentState.DELETING);
    cloud.requests.clear();

    service.resume();
    assertEventually("the organization to be deleted", () -> db.findOrganization(organization.id()).isEmpty());

    assertTrue(cloud.applied().isEmpty(), calls(cloud.requests));
    assertEquals(cloud.requests("DELETE", "/api/v1/namespaces/" + instance.namespace()).size(), 1);
    assertEquals(databaseAndRole(instance), 0);
  }

  @Test
  public void resume_deleting_retry() throws Exception {
    // Use case: A deletion that fails is tried again by the timer, and finishes once the cause of the failure is gone.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of("provisioning.retryIntervalMilliseconds", "50"));
    service.provision(organization, deployment);
    db.updateDeploymentState(organization.id(), DeploymentState.DELETING);
    cloud.requests.clear();

    // The cluster rejects the delete, again and again.
    cloud.failures.put("DELETE /api/v1/namespaces", 403);
    service.resume();
    assertEventually("the deletion to be tried three times", () -> cloud.requests("DELETE", "/api/v1/namespaces").size() >= 3);
    assertTrue(db.findOrganization(organization.id()).isPresent());

    // The next try finishes the job.
    cloud.failures.clear();
    assertEventually("the organization to be deleted", () -> db.findOrganization(organization.id()).isEmpty());
    assertEquals(databaseAndRole(instance), 0);
  }

  @Test
  public void resume_retry() throws Exception {
    // Use case: A creation that fails is tried again by the timer, and finishes once the cause of the failure is gone.
    // No app process holds the claim on the deployment afterward.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);

    // The cluster rejects the namespace, again and again.
    cloud.failures.put("PATCH /api/v1/namespaces", 403);
    service(Map.of("provisioning.retryIntervalMilliseconds", "50")).resume();
    assertEventually("the creation to be tried three times", () -> cloud.applied().size() >= 3);
    assertEquals(state(organization), DeploymentState.CREATING_SERVER);

    // The next try finishes the job.
    cloud.failures.clear();
    assertEventually("the deployment to finish", () -> state(organization) == DeploymentState.DONE);
    assertDatabase(instance);
    assertEventually("the claim to be released", () -> {
      try {
        return claimedBy(organization) == null;
      } catch (SQLException e) {
        throw new IllegalStateException(e);
      }
    });
  }

  @Test
  public void start() throws Exception {
    // Use case: Starting returns at once and the instance is created in the background. Starting the same instance
    // while it is being created does nothing, and a failure does not stop it from being started again.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    ProvisioningService service = service(Map.of());

    // The first run fails in the cluster. The failure is logged, not thrown.
    cloud.failures.put("PATCH /api/v1/namespaces", 403);
    service.start(organization, deployment);
    assertEventually("the first run to fail", () -> !cloud.applied().isEmpty());
    assertEquals(state(organization), DeploymentState.CREATING_SERVER);

    // Starting it twice more runs it once. Until the failed run has ended, a start does nothing, so keep starting.
    cloud.failures.clear();
    assertEventually("the deployment to finish", () -> {
      service.start(organization, deployment);
      service.start(organization, deployment);
      return state(organization) == DeploymentState.DONE;
    });
    assertEquals(cloud.requests("POST", "/2020-05-31/distribution-tenant").size(), 1);
  }

  @Test
  public void start_claimed() throws Exception {
    // Use case: An instance that another app process is working on is not started here. Once the claim of that
    // process has ended without being renewed, the timer starts the instance here.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    ProvisioningService service = service(Map.of("provisioning.retryIntervalMilliseconds", "50"));

    // Another process holds the claim: neither a start nor the timer does anything.
    Instant now = Instant.now();
    assertTrue(db.claimDeployment(organization.id(), "another-process", now, now.plusSeconds(3600)));
    service.resume();
    service.start(organization, deployment);
    Thread.sleep(300);
    assertTrue(cloud.requests.isEmpty(), calls(cloud.requests));
    assertEquals(state(organization), DeploymentState.CREATING_DATABASE);
    assertEquals(claimedBy(organization), "another-process");

    // The other process stopped without letting go, and its claim has now ended.
    assertTrue(db.claimDeployment(organization.id(), "another-process", now, now.minusSeconds(1)));
    assertEventually("the deployment to finish", () -> state(organization) == DeploymentState.DONE);
    assertDatabase(instance);
  }

  @Test
  public void start_lostClaim() throws Exception {
    // Use case: Work whose claim another app process has taken is stopped here, and the claim of the other process is
    // left alone.
    Organization organization = organization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);

    // The work waits for a FusionAuth that never starts, for longer than this test runs. Its claim is renewed three
    // times a second.
    cloud.notReadyReads = Integer.MAX_VALUE;
    service(Map.of("provisioning.claimSeconds", "1", "provisioning.timeoutSeconds", "300")).start(organization, deployment);
    assertEventually("the work to wait for FusionAuth", () -> state(organization) == DeploymentState.STARTING_FUSIONAUTH);

    // Another process takes the claim, as it could after this process had failed to renew it for too long.
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement("UPDATE deployments SET claimed_by = ? WHERE organization_id = ?")) {
      s.setString(1, "another-process");
      s.setObject(2, organization.id());
      assertEquals(s.executeUpdate(), 1);
    }

    assertQuiet("the work to stop");
    assertEquals(state(organization), DeploymentState.STARTING_FUSIONAUTH);
    assertEquals(claimedBy(organization), "another-process");
  }

  @Test
  public void startImageCache() throws Exception {
    // Use case: Caching the image applies a DaemonSet that runs the configured FusionAuth image on every node.
    service(Map.of()).startImageCache();
    assertEventually("the DaemonSet to be applied", () -> cloud.applied().size() == 2);

    List<Request> applied = cloud.applied();
    assertEquals(applied.get(0).path(), "/api/v1/namespaces/fusionauth-free-cloud");
    assertEquals(applied.get(0).body(), manifest("image-cache-namespace.yaml", Map.of()));
    assertEquals(applied.get(1).path(), "/apis/apps/v1/namespaces/fusionauth-free-cloud/daemonsets/fusionauth-image");
    assertEquals(applied.get(1).body(), manifest("image-cache.yaml", Map.of("image", IMAGE)));
    assertEquals(applied.get(1).query(), APPLY_QUERY);
  }

  /**
   * Asserts that the instance's database and role exist as provisioning must leave them, and that the role's password
   * is the one in the Secret that was applied to the cluster.
   *
   * @return The password.
   */
  private String assertDatabase(Instance instance) throws Exception {
    String name = instance.databaseName();
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement("""
        SELECT r.rolcanlogin, r.rolconnlimit, r.rolsuper, r.rolcreatedb, r.rolcreaterole, pg_get_userbyid(d.datdba) AS owner,
               has_database_privilege('public', d.datname, 'CONNECT') AS public_connect,
               has_database_privilege(r.rolname, d.datname, 'CONNECT') AS owner_connect
        FROM pg_roles r JOIN pg_database d ON d.datname = r.rolname
        WHERE r.rolname = ?""")) {
      s.setString(1, name);
      try (ResultSet rs = s.executeQuery()) {
        assertTrue(rs.next(), "The database or the role [" + name + "] does not exist");
        assertTrue(rs.getBoolean("rolcanlogin"));
        assertEquals(rs.getInt("rolconnlimit"), 10);
        assertFalse(rs.getBoolean("rolsuper"));
        assertFalse(rs.getBoolean("rolcreatedb"));
        assertFalse(rs.getBoolean("rolcreaterole"));
        assertEquals(rs.getString("owner"), name);
        assertFalse(rs.getBoolean("public_connect"));
        assertTrue(rs.getBoolean("owner_connect"));
      }
    }

    // The password in the Secret is the role's password
    String secret = cloud.object("/api/v1/namespaces/" + instance.namespace() + "/secrets/fusionauth-database");
    Matcher matcher = Pattern.compile("password: \"([A-Za-z0-9+/=]+)\"").matcher(secret);
    assertTrue(matcher.find(), secret);
    String password = new String(Base64.getDecoder().decode(matcher.group(1)), StandardCharsets.UTF_8);
    assertTrue(password.matches("[A-Za-z0-9]{32}"), "The password is not 32 letters and digits");
    assertTrue(matches(instance, password), "The role's password is not the one in the Secret");
    return password;
  }

  // Waits until the fake cloud has received no request for a while, which means that no work is running.
  private void assertQuiet(String what) throws InterruptedException {
    assertEventually(what, () -> {
      int before = cloud.requests.size();
      try {
        Thread.sleep(300);
      } catch (InterruptedException e) {
        throw new IllegalStateException(e);
      }

      return cloud.requests.size() == before;
    });
  }

  // Calls the local FusionAuth, which stands for the account FusionAuth, with the app's own API key.
  private HttpResponse<String> account(String method, String path) {
    try {
      HttpRequest request = HttpRequest.newBuilder(URI.create(main.config.get("fusionauth.issuer") + path))
                                       .header("Authorization", main.config.get("fusionauth.apiKey"))
                                       .method(method, HttpRequest.BodyPublishers.noBody())
                                       .build();
      return http.send(request, HttpResponse.BodyHandlers.ofString());
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    } catch (InterruptedException e) {
      throw new IllegalStateException(e);
    }
  }

  // Remembers the instance, so that its database and role are dropped after the test.
  private Instance instance(Organization organization, Deployment deployment) {
    Instance instance = new Instance(organization, deployment);
    instances.add(instance);
    return instance;
  }

  /**
   * Checks a password against the SCRAM-SHA-256 verifier that PostgreSQL stores for the role. Logging in would prove
   * nothing, because a local PostgreSQL usually accepts local connections without a password.
   */
  private boolean matches(Instance instance, String password) throws Exception {
    String stored;
    try (Connection c = connection(); PreparedStatement s = c.prepareStatement("SELECT rolpassword FROM pg_authid WHERE rolname = ?")) {
      s.setString(1, instance.databaseName());
      try (ResultSet rs = s.executeQuery()) {
        assertTrue(rs.next());
        stored = rs.getString(1);
      }
    }

    // SCRAM-SHA-256$<iterations>:<salt>$<stored key>:<server key>
    Matcher matcher = Pattern.compile("SCRAM-SHA-256\\$(\\d+):([^$]+)\\$([^:]+):.+").matcher(stored);
    assertTrue(matcher.matches(), "The role's password is not stored as a SCRAM-SHA-256 verifier");
    PBEKeySpec spec = new PBEKeySpec(password.toCharArray(), Base64.getDecoder().decode(matcher.group(2)), Integer.parseInt(matcher.group(1)), 256);
    byte[] salted = SecretKeyFactory.getInstance("PBKDF2WithHmacSHA256").generateSecret(spec).getEncoded();
    Mac mac = Mac.getInstance("HmacSHA256");
    mac.init(new SecretKeySpec(salted, "HmacSHA256"));
    byte[] storedKey = MessageDigest.getInstance("SHA-256").digest(mac.doFinal("Client Key".getBytes(StandardCharsets.UTF_8)));
    return Base64.getEncoder().encodeToString(storedKey).equals(matcher.group(3));
  }

  // Creates an organization that a user of the local FusionAuth owns, and remembers it for the clean up.
  private Organization organization(String cloudId, String name) {
    Organization organization = insertOrganization(cloudId, name);
    insertMember(organization, ownerId, Role.OWNER, MembershipState.ACTIVE);
    organizations.add(organization);
    return organization;
  }

  // Whether the user is registered with the organization's application in the local FusionAuth.
  private boolean registered(Organization organization, UUID userId) {
    return account("GET", "/api/user/registration/" + userId + "/" + organization.id()).statusCode() == 200;
  }

  /**
   * Builds a service that creates instances in the local PostgreSQL and the fake cloud.
   *
   * @param overrides Settings that replace or add to the defaults.
   */
  private ProvisioningService service(Map<String, String> overrides) {
    Properties properties = new Properties();
    properties.setProperty("fusionauth.apiKey", main.config.get("fusionauth.apiKey"));
    properties.setProperty("fusionauth.issuer", main.config.get("fusionauth.issuer"));
    properties.setProperty("provisioning.enabled", "true");
    properties.setProperty("provisioning.apiKey.encryptionKey", API_KEY_ENCRYPTION_KEY);
    properties.setProperty("provisioning.aws.endpoint", cloud.url());
    properties.setProperty("provisioning.aws.region", "us-east-2");
    properties.setProperty("provisioning.cloudfront.connectionGroupId", "cg_test");
    properties.setProperty("provisioning.cloudfront.distributionId", "dist_test");
    properties.setProperty("provisioning.database.password", main.config.get("db.password"));
    properties.setProperty("provisioning.database.url", main.config.get("db.url") + "?ApplicationName=provisioning");
    properties.setProperty("provisioning.database.username", main.config.get("db.username"));
    properties.setProperty("provisioning.fusionauth.image", IMAGE);
    properties.setProperty("provisioning.instance.url", cloud.url());
    properties.setProperty("provisioning.kubernetes.cluster", "fafc");
    properties.setProperty("provisioning.kubernetes.url", cloud.url());
    properties.setProperty("provisioning.pollIntervalMilliseconds", "10");
    properties.setProperty("provisioning.route53.zoneId", ZONE_ID);
    properties.setProperty("provisioning.timeoutSeconds", "10");
    properties.putAll(overrides);

    try {
      Path file = Files.createTempFile("provisioning", ".properties");
      try (Writer writer = Files.newBufferedWriter(file)) {
        properties.store(writer, null);
      }

      ProvisioningService service = new ProvisioningService(new Configuration(file), db, Services.userService());
      services.add(service);
      Files.delete(file);
      return service;
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  // The values of the manifests' placeholders for an instance, with the default settings.
  private Map<String, String> values(Instance instance, String password) {
    String deployment = cloud.object("/apis/apps/v1/namespaces/" + instance.namespace() + "/deployments/fusionauth");
    Matcher version = Pattern.compile("secret-version: \"([0-9a-f]{16})\"").matcher(deployment);
    assertTrue(version.find(), deployment);

    // The kickstart values are read from the Secret, and are checked where a test needs to
    String kickstart = cloud.object("/api/v1/namespaces/" + instance.namespace() + "/secrets/fusionauth-kickstart");
    UUID clientId = organizations.stream().filter(o -> o.cloudId().equals(instance.cloudId())).findFirst().orElseThrow().id();
    return Map.ofEntries(
        Map.entry("accountURL", main.config.get("fusionauth.issuer")),
        Map.entry("adminApplicationId", LoginProvisioner.ADMIN_APPLICATION_ID),
        Map.entry("adminEmailBase64", encoded(kickstart, "admin-email")),
        Map.entry("apiKeyBase64", encoded(kickstart, "api-key")),
        Map.entry("clientId", clientId.toString()),
        Map.entry("clientSecretBase64", encoded(kickstart, "client-secret")),
        Map.entry("cloudHost", instance.cloudHost()),
        Map.entry("identityProviderId", LoginProvisioner.IDENTITY_PROVIDER_ID),
        Map.entry("databaseName", instance.databaseName()),
        Map.entry("databasePasswordBase64", Base64.getEncoder().encodeToString(password.getBytes(StandardCharsets.UTF_8))),
        Map.entry("databaseURL", "jdbc:postgresql://127.0.0.1:5432/" + instance.databaseName() + "?ApplicationName=provisioning"),
        Map.entry("durableId", instance.durableId()),
        Map.entry("gatewayNamespace", "envoy-gateway-system"),
        Map.entry("image", IMAGE),
        Map.entry("licenseKeyBase64", ""),
        Map.entry("namespace", instance.namespace()),
        Map.entry("originHost", instance.originHost()),
        Map.entry("secretVersion", version.group(1)),
        Map.entry("smtpHost", ""),
        Map.entry("smtpPasswordBase64", ""),
        Map.entry("smtpSender", ""),
        Map.entry("smtpSenderNameBase64", ""),
        Map.entry("smtpUsername", ""),
        Map.entry("vpcCIDR", "10.0.0.0/16")
    );
  }
}
