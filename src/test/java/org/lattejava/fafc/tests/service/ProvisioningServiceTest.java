/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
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
 * Runs the real provisioning code. The databases and roles are created in the local PostgreSQL. Kubernetes and the AWS
 * services are the {@link FakeCloud}, because none of them can run in a test.
 */
@Test
public class ProvisioningServiceTest extends BaseTest {
  private static final String APPLY_QUERY = "fieldManager=fusionauth-free-cloud&force=true";
  private static final String IMAGE = "123456789012.dkr.ecr.us-east-2.amazonaws.com/fusionauth/fusionauth-app:1.70.1";
  private static final String SECRET_ARN = "arn:aws:secretsmanager:us-east-2:123456789012:secret:admin";
  private static final String ZONE_ID = "Z0123456789TEST";
  private final List<Instance> instances = new ArrayList<>();
  private final List<ProvisioningService> services = new ArrayList<>();
  private FakeCloud cloud;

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

  private static String manifest(String name, Map<String, String> values) throws IOException {
    String manifest = Files.readString(Path.of("src/main/resources/kubernetes", name));
    for (Map.Entry<String, String> value : values.entrySet()) {
      manifest = manifest.replace("{{" + value.getKey() + "}}", value.getValue());
    }

    assertFalse(manifest.contains("{{"), "The test gave no value for a placeholder in [" + name + "]");
    return manifest;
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
  }

  @Test
  public void delete() throws Exception {
    // Use case: Deleting an instance removes the DNS record, turns off and deletes the CloudFront tenant, deletes the
    // namespace, drops the database and the role, and deletes the organization last.
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization noDeployment = insertOrganization("acme", "Acme");
    new DeploymentService(db, service(Map.of()), Services.userService()).delete(noDeployment);
    assertTrue(db.findOrganization(noDeployment.id()).isEmpty());

    Organization organization = insertOrganization("other", "Other");
    insertDeployment(organization, DeploymentState.DONE);
    Path file = Files.createTempFile("provisioning", ".properties");
    Files.writeString(file, "provisioning.enabled=false\n");
    ProvisioningService off = new ProvisioningService(new Configuration(file), db);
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
    Organization organization = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Path file = Files.createTempFile("provisioning", ".properties");
    Files.writeString(file, "provisioning.enabled=false\n");
    ProvisioningService service = new ProvisioningService(new Configuration(file), db);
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
    assertTrue(cloud.requests.isEmpty(), calls(cloud.requests));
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
        {"Route 53 rejects the lookup", Map.of(), Map.of("GET /2013-04-01/hostedzone", 403), 1,
            DeploymentState.CONFIGURING_DNS, "Unable to create the DNS record [acme.fusionauth-free.cloud]"},
        {"Route 53 rejects the record", Map.of(), Map.of("POST /2013-04-01/hostedzone", 403), 1,
            DeploymentState.CONFIGURING_DNS, "Unable to create the DNS record [acme.fusionauth-free.cloud]"}
    };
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
    Organization organization = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);
    String namespace = instance.namespace();
    cloud.stateProbe = () -> state(organization);

    service(Map.of()).provision(organization, deployment);
    assertEquals(state(organization), DeploymentState.DONE);

    // Every call, in order. Each thing that is waited for is read twice: not ready, then ready. The DNS change is
    // never read.
    assertEquals(calls(cloud.requests), """
        GET /2020-05-31/distribution-tenant
        POST /2020-05-31/distribution-tenant
        PATCH /api/v1/namespaces/{{namespace}}
        PATCH /api/v1/namespaces/{{namespace}}/secrets/fusionauth-database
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
    for (Request request : cloud.requests) {
      DeploymentState expected = request.path().equals("/2020-05-31/distribution-tenant") ? DeploymentState.CREATING_DATABASE :
          request.method().equals("PATCH") ? DeploymentState.CREATING_SERVER :
          request.path().startsWith("/apis/") ? DeploymentState.STARTING_FUSIONAUTH : DeploymentState.CONFIGURING_DNS;
      assertEquals(request.state(), expected, request.method() + " " + request.path());
    }

    // The database and its role exist, and the role's password is the one given to the pod.
    String password = assertDatabase(instance);

    // Every Kubernetes object is the manifest with this instance's values, applied with a login token.
    Map<String, String> values = values(instance, password);
    List<Request> applied = cloud.applied();
    List<String> manifests = List.of("namespace.yaml", "secret.yaml", "resource-quota.yaml", "network-policy.yaml", "deployment.yaml", "service.yaml");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
  }

  @Test(dataProvider = "failures")
  public void provision_failure(String what, Map<String, String> settings, Map<String, Integer> failures, int notReadyReads,
                                DeploymentState expectedState, String expectedMessage) throws Exception {
    // Use case: A step that fails stops provisioning with an error that names what failed, and leaves the deployment
    // on that step.
    Organization organization = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    instance(organization, deployment);
    cloud.failures.putAll(failures);
    cloud.notReadyReads = notReadyReads;

    ProvisioningException e = expectThrows(ProvisioningException.class, () -> service(settings).provision(organization, deployment));
    assertEquals(e.getMessage(), expectedMessage.replace("{{durableId}}", deployment.durableId()), what);
    assertEquals(state(organization), expectedState, what);
  }

  @Test
  public void provision_gateway() throws Exception {
    // Use case: Naming a gateway adds a route from it to the instance, and only that gateway's namespace may call
    // the instance.
    Organization organization = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);

    service(Map.of("provisioning.kubernetes.gatewayName", "edge", "provisioning.kubernetes.gatewayNamespace", "gateways")).provision(organization, deployment);

    // The route is applied last, after the Service it points at.
    Map<String, String> values = new HashMap<>(values(instance, assertDatabase(instance)));
    values.put("gatewayName", "edge");
    values.put("gatewayNamespace", "gateways");
    List<Request> applied = cloud.applied();
    assertEquals(applied.size(), 7);
    assertEquals(applied.getLast().path(), "/apis/gateway.networking.k8s.io/v1/namespaces/" + instance.namespace() + "/httproutes/fusionauth");
    assertEquals(applied.getLast().body(), manifest("http-route.yaml", values));
    assertEquals(applied.get(3).body(), manifest("network-policy.yaml", values));
  }

  @Test
  public void provision_instanceURL() throws Exception {
    // Use case: When instances reach the database server at another address than the app does, the database is still
    // created over the admin URL, and the pod is given the instance URL with its own database name.
    Organization organization = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.CREATING_DATABASE);
    Instance instance = instance(organization, deployment);

    service(Map.of("provisioning.database.instanceURL", "jdbc:postgresql://db.internal:6432/postgres?sslmode=require")).provision(organization, deployment);

    Map<String, String> values = new HashMap<>(values(instance, assertDatabase(instance)));
    values.put("databaseURL", "jdbc:postgresql://db.internal:6432/" + instance.databaseName() + "?sslmode=require");
    assertEquals(cloud.applied().get(4).body(), manifest("deployment.yaml", values));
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization unfinished = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(unfinished, DeploymentState.STARTING_FUSIONAUTH);
    Instance instance = instance(unfinished, deployment);
    Organization finished = insertOrganization("other", "Other");
    Deployment finishedDeployment = insertDeployment(finished, DeploymentState.DONE);
    cloud.stateProbe = () -> state(unfinished);

    service(Map.of()).resume();
    assertEventually("the deployment to finish", () -> state(unfinished) == DeploymentState.DONE);

    // The earlier steps ran again, while the deployment stayed on the step it had reached.
    assertDatabase(instance);
    List<Request> applied = cloud.applied();
    assertEquals(applied.size(), 6);
    applied.forEach(request -> assertEquals(request.state(), DeploymentState.STARTING_FUSIONAUTH));

    // Nothing was done for the finished deployment.
    assertTrue(cloud.requests.stream().noneMatch(request -> request.path().contains(finishedDeployment.durableId())));
  }

  @Test
  public void resume_deleting() throws Exception {
    // Use case: Resuming carries on deleting an instance that was being deleted when the app stopped, and does not
    // create it again.
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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
    Organization organization = insertOrganization("acme", "Acme");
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

  /**
   * Builds a service that creates instances in the local PostgreSQL and the fake cloud.
   *
   * @param overrides Settings that replace or add to the defaults.
   */
  private ProvisioningService service(Map<String, String> overrides) {
    Properties properties = new Properties();
    properties.setProperty("provisioning.enabled", "true");
    properties.setProperty("provisioning.aws.endpoint", cloud.url());
    properties.setProperty("provisioning.aws.region", "us-east-2");
    properties.setProperty("provisioning.cloudfront.connectionGroupId", "cg_test");
    properties.setProperty("provisioning.cloudfront.distributionId", "dist_test");
    properties.setProperty("provisioning.database.password", main.config.get("db.password"));
    properties.setProperty("provisioning.database.url", main.config.get("db.url") + "?ApplicationName=provisioning");
    properties.setProperty("provisioning.database.username", main.config.get("db.username"));
    properties.setProperty("provisioning.fusionauth.image", IMAGE);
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

      ProvisioningService service = new ProvisioningService(new Configuration(file), db);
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

    return Map.of(
        "databaseName", instance.databaseName(),
        "databasePasswordBase64", Base64.getEncoder().encodeToString(password.getBytes(StandardCharsets.UTF_8)),
        "databaseURL", "jdbc:postgresql://127.0.0.1:5432/" + instance.databaseName() + "?ApplicationName=provisioning",
        "durableId", instance.durableId(),
        "gatewayNamespace", "envoy-gateway-system",
        "image", IMAGE,
        "namespace", instance.namespace(),
        "originHost", instance.originHost(),
        "secretVersion", version.group(1),
        "vpcCIDR", "10.0.0.0/16"
    );
  }
}
