/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.service;

import module java.base;
import module java.net.http;
import module org.lattejava.fafc;
import module org.testng;

import java.nio.file.Files;

import org.lattejava.fafc.tests.*;
import org.lattejava.web.Configuration;

import static org.testng.Assert.*;

@Test
public class DeploymentServiceTest extends BaseTest {
  private DeploymentService service;

  @BeforeClass
  public void beforeClass() {
    service = Services.deploymentService();
  }

  @Test
  public void create() {
    // Use case: Creating a deployment stores it for the organization, on its first step, with the creation time.
    Organization organization = insertOrganization("acme", "Acme");
    Instant before = Instant.now().truncatedTo(ChronoUnit.MILLIS);
    Deployment created = service.create(organization);

    // The returned deployment has the server-assigned fields.
    assertEquals(created.organizationId(), organization.id());
    assertTrue(created.durableId().matches("[a-z0-9]{32}"), created.durableId());
    assertEquals(created.state(), DeploymentState.CREATING_DATABASE);
    assertFalse(created.createdAt().isBefore(before));

    // The stored deployment is exactly what was returned.
    assertEquals(service.find(organization).orElseThrow(), created);
  }

  @Test
  public void find_absent() {
    // Use case: An organization with no deployment has nothing to find, even when another organization has one.
    Organization organization = insertOrganization("acme", "Acme");
    Organization other = insertOrganization("other", "Other");
    insertDeployment(other, DeploymentState.DONE);

    assertTrue(service.find(organization).isEmpty());
  }

  @Test
  public void listActive() {
    // Use case: Every deployment that is done is listed by cloud id with what the cluster holds for it: running, not
    // ready, or missing. Deployments in other states are left out, and the cluster is not asked about them.
    System.setProperty("aws.accessKeyId", "AKIAIOSFODNN7EXAMPLE");
    System.setProperty("aws.secretAccessKey", "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY");
    try (FakeCloud cloud = new FakeCloud()) {
      ProvisioningService provisioning = provisioning(cloud.url());
      try {
        Organization missing = insertOrganization("missing", "Missing");
        Deployment missingDeployment = insertDeployment(missing, DeploymentState.DONE);
        Organization running = insertOrganization("running", "Running");
        Deployment runningDeployment = insertDeployment(running, DeploymentState.DONE);
        Organization starting = insertOrganization("not-ready", "Not ready");
        Deployment startingDeployment = insertDeployment(starting, DeploymentState.DONE);
        Organization creating = insertOrganization("creating", "Creating");
        Deployment creatingDeployment = insertDeployment(creating, DeploymentState.CREATING_SERVER);
        insertDeployment(insertOrganization("deleting", "Deleting"), DeploymentState.DELETING);
        insertOrganization("none", "None");

        // The cluster holds a Deployment for two of the three, and one of those has been read often enough to be ready.
        cloud.notReadyReads = 1;
        applyDeployment(cloud, runningDeployment);
        applyDeployment(cloud, startingDeployment);
        applyDeployment(cloud, creatingDeployment);
        DeploymentService deployments = new DeploymentService(db, provisioning, Services.userService());
        provisioning.clusterStates(List.of(new Instance(running, runningDeployment)));
        cloud.requests.clear();

        assertEquals(deployments.listActive(), List.of(
            new DeploymentStatus(missing, missingDeployment, ClusterState.MISSING, List.of()),
            new DeploymentStatus(starting, startingDeployment, ClusterState.NOT_READY, List.of()),
            new DeploymentStatus(running, runningDeployment, ClusterState.RUNNING, List.of())
        ));

        // Each listed deployment is read once from the cluster, with a login token, and nothing else is.
        Set<String> paths = cloud.requests.stream().map(request -> request.method() + " " + request.path()).collect(Collectors.toSet());
        assertEquals(cloud.requests.size(), 3);
        assertEquals(paths, Set.of(
            "GET " + path(missingDeployment),
            "GET " + path(runningDeployment),
            "GET " + path(startingDeployment)
        ));
        cloud.requests.forEach(request -> assertTrue(request.headers().get("Authorization").startsWith("Bearer k8s-aws-v1."), request.path()));
      } finally {
        provisioning.close();
      }
    } finally {
      System.clearProperty("aws.accessKeyId");
      System.clearProperty("aws.secretAccessKey");
    }
  }

  @Test
  public void listActive_clusterFailure() {
    // Use case: A deployment that the cluster refuses to answer for is listed as unknown, not as missing.
    System.setProperty("aws.accessKeyId", "AKIAIOSFODNN7EXAMPLE");
    System.setProperty("aws.secretAccessKey", "wJalrXUtnFEMI/K7MDENG/bPxRfiCYEXAMPLEKEY");
    try (FakeCloud cloud = new FakeCloud()) {
      ProvisioningService provisioning = provisioning(cloud.url());
      try {
        Organization organization = insertOrganization("acme", "Acme");
        Deployment deployment = insertDeployment(organization, DeploymentState.DONE);
        applyDeployment(cloud, deployment);
        cloud.failures.put("GET /apis/apps", 403);

        assertEquals(new DeploymentService(db, provisioning, Services.userService()).listActive(), List.of(new DeploymentStatus(organization, deployment, ClusterState.UNKNOWN, List.of())));
      } finally {
        provisioning.close();
      }
    } finally {
      System.clearProperty("aws.accessKeyId");
      System.clearProperty("aws.secretAccessKey");
    }
  }

  @Test
  public void listActive_provisioningOff() {
    // Use case: With provisioning off there is no cluster to ask, so every deployment that is done is listed as
    // unknown, and none is listed when none is done.
    assertEquals(service.listActive(), List.of());

    Organization organization = insertOrganization("acme", "Acme");
    Deployment deployment = insertDeployment(organization, DeploymentState.DONE);
    assertEquals(service.listActive(), List.of(new DeploymentStatus(organization, deployment, ClusterState.UNKNOWN, List.of())));
  }

  // Puts a FusionAuth Deployment for the instance in the fake cluster.
  private void applyDeployment(FakeCloud cloud, Deployment deployment) {
    try (HttpClient client = HttpClient.newHttpClient()) {
      HttpRequest request = HttpRequest.newBuilder(URI.create(cloud.url() + path(deployment)))
                                       .method("PATCH", HttpRequest.BodyPublishers.ofString("kind: Deployment"))
                                       .build();
      assertEquals(client.send(request, HttpResponse.BodyHandlers.discarding()).statusCode(), 200);
    } catch (IOException | InterruptedException e) {
      throw new IllegalStateException(e);
    }
  }

  private String path(Deployment deployment) {
    return "/apis/apps/v1/namespaces/fa-" + deployment.durableId() + "/deployments/fusionauth";
  }

  // A provisioning service whose cluster and AWS services are the fake cloud.
  private ProvisioningService provisioning(String url) {
    Properties properties = new Properties();
    properties.setProperty("fusionauth.apiKey", main.config.get("fusionauth.apiKey"));
    properties.setProperty("fusionauth.issuer", main.config.get("fusionauth.issuer"));
    properties.setProperty("provisioning.enabled", "true");
    properties.setProperty("provisioning.apiKey.encryptionKey", "MDEyMzQ1Njc4OWFiY2RlZjAxMjM0NTY3ODlhYmNkZWY=");
    properties.setProperty("provisioning.aws.endpoint", url);
    properties.setProperty("provisioning.aws.region", "us-east-2");
    properties.setProperty("provisioning.cloudfront.connectionGroupId", "cg_test");
    properties.setProperty("provisioning.cloudfront.distributionId", "dist_test");
    properties.setProperty("provisioning.database.password", main.config.get("db.password"));
    properties.setProperty("provisioning.database.url", main.config.get("db.url"));
    properties.setProperty("provisioning.database.username", main.config.get("db.username"));
    properties.setProperty("provisioning.fusionauth.image", "123456789012.dkr.ecr.us-east-2.amazonaws.com/fusionauth/fusionauth-app:1.70.1");
    properties.setProperty("provisioning.instance.url", url);
    properties.setProperty("provisioning.kubernetes.cluster", "fafc");
    properties.setProperty("provisioning.kubernetes.url", url);
    properties.setProperty("provisioning.route53.zoneId", "Z0123456789TEST");

    try {
      Path file = Files.createTempFile("provisioning", ".properties");
      try (Writer writer = Files.newBufferedWriter(file)) {
        properties.store(writer, null);
      }

      ProvisioningService provisioning = new ProvisioningService(new Configuration(file), db, Services.userService());
      Files.delete(file);
      return provisioning;
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }
}
