/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests;

import module java.base;
import module org.lattejava.fafc;
import module org.lattejava.http;

/**
 * One local HTTP server that stands in for everything provisioning calls over HTTP: the Kubernetes API, CloudFront,
 * Route 53, Secrets Manager, and the FusionAuth of a customer instance. None of them can run in a test. It records
 * every request, and answers the way the real services do for the calls that provisioning makes.
 *
 * <p>The account FusionAuth is not faked. The tests use the local one.
 *
 * <p>The database is not faked. Provisioning tests create real databases and roles in the local PostgreSQL.
 */
public class FakeCloud implements Closeable {
  public static final String ADMIN_APPLICATION_ID = "3c219e58-ed0e-4b18-ad48-f4f92793ae32";
  public static final String CHANGE_ID = "C2682N5HXP0BZ4";
  public static final String TENANT_ID = "dt_2wjDZi3hD1ivOXf6rpZJO1AB";
  /**
   * The answer to a request whose method and path start with a key, such as {@code PATCH /apis/apps}, or whose
   * {@code X-Amz-Target} header is the key, such as {@code secretsmanager.GetSecretValue}. The value is the HTTP
   * status. Use a 4xx status, because the AWS SDK retries a 5xx. The key {@code restart} is the answer to a request
   * that starts a pod again.
   */
  public final Map<String, Integer> failures = new ConcurrentHashMap<>();
  /**
   * The users of the instance by email, each with the roles of their registration with the FusionAuth admin
   * application. A user with no roles list has no registration.
   */
  public final Map<String, InstanceUser> instanceUsers = new ConcurrentHashMap<>();
  /**
   * The CNAME records of the hosted zone: the name, without a dot at the end, and what it points at.
   */
  public final Map<String, String> records = new ConcurrentHashMap<>();
  public final List<Request> requests = new CopyOnWriteArrayList<>();
  /**
   * The associations of SES: the name of a tenant, a space, and the ARN of what is associated with it.
   */
  public final Set<String> sesAssociations = ConcurrentHashMap.newKeySet();
  /**
   * The names of the configuration sets of SES.
   */
  public final Set<String> sesConfigurationSets = ConcurrentHashMap.newKeySet();
  /**
   * The names of the tenants of SES.
   */
  public final Set<String> sesTenants = ConcurrentHashMap.newKeySet();
  /**
   * The JSON document held by the admin secret.
   */
  public volatile String adminSecret = "{}";
  /**
   * The identity provider of the instance, as it was last sent. Null means the instance has none.
   */
  public volatile String identityProvider;
  /**
   * The only API key that the instance accepts. Null accepts every key.
   */
  public volatile String instanceAPIKey;
  /**
   * How many times a pod, a tenant, or a DNS change reports that it is not ready before it reports that it is.
   */
  public volatile int notReadyReads = 1;
  /**
   * Called with the manifest of a Deployment when it is applied and differs from the one before, which is when
   * Kubernetes starts its pod.
   */
  public volatile Consumer<String> podStarted = manifest -> {
  };
  /**
   * How many reads of the tenant, after a change to it, still show the tenant as it was before the change: deployed,
   * and at the older version.
   */
  public volatile int staleTenantReads;
  /**
   * Called for every request, to record the state of the deployment at that moment.
   */
  public volatile Supplier<DeploymentState> stateProbe = () -> null;
  // The paths of the namespaces that Kubernetes is still deleting
  private final Set<String> deleting = ConcurrentHashMap.newKeySet();
  private final Map<String, String> objects = new ConcurrentHashMap<>();
  private final Map<String, AtomicInteger> reads = new ConcurrentHashMap<>();
  private final HTTPServer server;
  // The domains of the one tenant, in the order they were given. Empty means there is no tenant.
  private final List<String> tenantDomains = new CopyOnWriteArrayList<>();
  private volatile boolean tenantEnabled;
  // How many reads of the tenant still show it as it was before the last change
  private final AtomicInteger tenantStaleReads = new AtomicInteger();
  // Changes with every change to the tenant. CloudFront calls it the ETag.
  private final AtomicInteger tenantVersion = new AtomicInteger();

  public FakeCloud() {
    this.server = new HTTPServer().withHandler(this::handle).withListener(new HTTPListenerConfiguration(0));
    this.server.start();
  }

  private static String cloudFrontError(String code) {
    return """
        <?xml version="1.0"?>
        <ErrorResponse xmlns="http://cloudfront.amazonaws.com/doc/2020-05-31/">
          <Error>
            <Type>Sender</Type>
            <Code>{{code}}</Code>
            <Message>The fake cloud answered with this error.</Message>
          </Error>
          <RequestId>fake-request</RequestId>
        </ErrorResponse>""".replace("{{code}}", code);
  }

  private static String jsonText(String json, String name) {
    Matcher matcher = Pattern.compile("\"" + name + "\"\\s*:\\s*\"([^\"]*)\"").matcher(json);
    return matcher.find() ? matcher.group(1) : null;
  }

  // A JSON merge patch only changes the pod's annotations, which is how a pod is started again.
  private static boolean restart(Request request) {
    return request.method().equals("PATCH") && "application/merge-patch+json".equals(request.headers().get("Content-Type"));
  }

  private static String route53Error(String code) {
    return """
        <?xml version="1.0"?>
        <ErrorResponse xmlns="https://route53.amazonaws.com/doc/2013-04-01/">
          <Error>
            <Type>Sender</Type>
            <Code>{{code}}</Code>
            <Message>The fake cloud answered with this error.</Message>
          </Error>
          <RequestId>fake-request</RequestId>
        </ErrorResponse>""".replace("{{code}}", code);
  }

  private static String text(String xml, String tag) {
    Matcher matcher = Pattern.compile("<" + tag + ">([^<]*)</" + tag + ">").matcher(xml);
    return matcher.find() ? matcher.group(1) : null;
  }

  /**
   * @return The requests that applied a Kubernetes object, in order.
   */
  public List<Request> applied() {
    return requests.stream().filter(request -> request.method().equals("PATCH") && !restart(request)).toList();
  }

  @Override
  public void close() {
    server.close();
  }

  /**
   * @param path The path of a Kubernetes object.
   * @return The manifest that was last applied to the path, or null if none was.
   */
  public String object(String path) {
    return objects.get(path);
  }

  /**
   * Forgets everything, as if nothing had ever been created.
   */
  public void reset() {
    adminSecret = "{}";
    deleting.clear();
    failures.clear();
    identityProvider = null;
    instanceAPIKey = null;
    instanceUsers.clear();
    notReadyReads = 1;
    objects.clear();
    podStarted = manifest -> {
    };
    reads.clear();
    records.clear();
    requests.clear();
    sesAssociations.clear();
    sesConfigurationSets.clear();
    sesTenants.clear();
    staleTenantReads = 0;
    stateProbe = () -> null;
    tenantDomains.clear();
    tenantEnabled = false;
    tenantStaleReads.set(0);
    tenantVersion.set(0);
  }

  /**
   * @param method     The HTTP method.
   * @param pathPrefix The start of the path.
   * @return The requests that match, in order.
   */
  public List<Request> requests(String method, String pathPrefix) {
    return requests.stream().filter(request -> request.method().equals(method) && request.path().startsWith(pathPrefix)).toList();
  }

  public String url() {
    return "http://localhost:" + server.getActualPort();
  }

  private void changeRecords(Request request, HTTPResponse res) throws IOException {
    String name = text(request.body(), "Name").replaceAll("\\.$", "");
    String value = text(request.body(), "Value");

    // Route 53 only deletes a record that is sent back exactly as it is stored, only creates a record for a name that
    // has none, and replaces a record when asked to upsert
    boolean changed = switch (text(request.body(), "Action")) {
      case "CREATE" -> records.putIfAbsent(name, value) == null;
      case "DELETE" -> records.remove(name, value);
      default -> {
        records.put(name, value);
        yield true;
      }
    };
    if (!changed) {
      respond(res, 400, "text/xml", route53Error("InvalidChangeBatch"));
      return;
    }

    reads.remove("change");
    respond(res, 200, "text/xml", """
        <?xml version="1.0"?>
        <ChangeResourceRecordSetsResponse xmlns="https://route53.amazonaws.com/doc/2013-04-01/">
          <ChangeInfo>
            <Id>/change/{{id}}</Id>
            <Status>PENDING</Status>
            <SubmittedAt>2026-12-08T00:00:00.000Z</SubmittedAt>
          </ChangeInfo>
        </ChangeResourceRecordSetsResponse>""".replace("{{id}}", CHANGE_ID));
  }

  private void createTenant(Request request, HTTPResponse res) throws IOException {
    Matcher domains = Pattern.compile("<Domain>([^<]+)</Domain>").matcher(request.body());
    while (domains.find()) {
      tenantDomains.add(domains.group(1));
    }

    tenantEnabled = true;
    tenantVersion.set(1);
    reads.remove("tenant");
    res.setHeader("ETag", "E1");
    respond(res, 201, "text/xml", tenant("InProgress"));
  }

  private void handle(HTTPRequest req, HTTPResponse res) throws IOException {
    String method = req.getMethod().name();
    String path = req.getPath();
    Map<String, String> headers = new HashMap<>();
    for (String name : List.of("Authorization", "Content-Type", "If-Match", "X-Amz-Target")) {
      if (req.getHeader(name) != null) {
        headers.put(name, req.getHeader(name));
      }
    }

    Request request = new Request(method, path, req.getQueryString(), headers, new String(req.getBodyBytes(), StandardCharsets.UTF_8), stateProbe.get());
    requests.add(request);

    // A failure that a test asked for
    for (Map.Entry<String, Integer> failure : failures.entrySet()) {
      if ((method + " " + path).startsWith(failure.getKey()) || failure.getKey().equals(headers.get("X-Amz-Target"))) {
        boolean kubernetes = path.startsWith("/api");
        respond(res, failure.getValue(), kubernetes ? "application/json" : "text/xml", kubernetes ? """
            {"kind":"Status","status":"Failure","message":"The fake cloud answered with this error."}""" : cloudFrontError("AccessDenied"));
        return;
      }
    }

    if (path.startsWith("/api/user") || path.startsWith("/api/identity-provider")) {
      instance(req, request, res);
    } else if (path.startsWith("/api")) {
      kubernetes(request, res);
    } else if (path.equals("/2020-05-31/distribution-tenant") && method.equals("GET")) {
      tenantByDomain(req, res);
    } else if (path.equals("/2020-05-31/distribution-tenant") && method.equals("POST")) {
      createTenant(request, res);
    } else if (path.startsWith("/2020-05-31/distribution-tenant/")) {
      tenantById(request, res);
    } else if (path.startsWith("/2013-04-01/hostedzone/") && method.equals("POST")) {
      changeRecords(request, res);
    } else if (path.startsWith("/2013-04-01/hostedzone/") && method.equals("GET")) {
      listRecords(req, res);
    } else if (path.startsWith("/2013-04-01/change/")) {
      respond(res, 200, "text/xml", """
          <?xml version="1.0"?>
          <GetChangeResponse xmlns="https://route53.amazonaws.com/doc/2013-04-01/">
            <ChangeInfo>
              <Id>/change/{{id}}</Id>
              <Status>{{status}}</Status>
              <SubmittedAt>2026-12-08T00:00:00.000Z</SubmittedAt>
            </ChangeInfo>
          </GetChangeResponse>""".replace("{{id}}", CHANGE_ID).replace("{{status}}", ready("change") ? "INSYNC" : "PENDING"));
    } else if (path.startsWith("/v2/email/")) {
      ses(request, res);
    } else if ("secretsmanager.GetSecretValue".equals(headers.get("X-Amz-Target"))) {
      secret(res);
    } else {
      respond(res, 400, "text/plain", "The fake cloud does not know the request [" + method + " " + path + "]");
    }
  }

  // The FusionAuth of an instance: its users, their registrations with the admin application, and the identity provider.
  private void instance(HTTPRequest req, Request request, HTTPResponse res) throws IOException {
    if (instanceAPIKey != null && !instanceAPIKey.equals(request.headers().get("Authorization"))) {
      res.setStatus(401);
      return;
    }

    String method = request.method();
    String path = request.path();
    if (path.startsWith("/api/identity-provider/")) {
      // FusionAuth only replaces an identity provider that exists
      if (method.equals("PUT") && identityProvider == null) {
        respond(res, 404, "application/json", "{}");
        return;
      }

      identityProvider = request.body();
      respond(res, 200, "application/json", "{}");
    } else if (path.equals("/api/user") && method.equals("GET")) {
      String email = req.getURLParameter("email");
      InstanceUser user = instanceUsers.get(email);
      if (user == null) {
        respond(res, 404, "application/json", "{}");
        return;
      }

      String registrations = user.adminRoles() == null ? "" : """
          {
            "applicationId": "{{applicationId}}",
            "roles": [{{roles}}]
          }""".replace("{{applicationId}}", ADMIN_APPLICATION_ID)
              .replace("{{roles}}", user.adminRoles().stream().map(role -> "\"" + role + "\"").collect(Collectors.joining(",")));
      respond(res, 200, "application/json", """
          {
            "user": {
              "email": "{{email}}",
              "id": "{{id}}",
              "registrations": [{{registrations}}]
            }
          }""".replace("{{email}}", email).replace("{{id}}", user.id()).replace("{{registrations}}", registrations));
    } else if (path.equals("/api/user/registration") && method.equals("POST")) {
      // A new user together with the registration
      Matcher email = Pattern.compile("\"email\"\\s*:\\s*\"([^\"]+)\"").matcher(request.body());
      if (!email.find() || instanceUsers.containsKey(email.group(1))) {
        respond(res, 400, "application/json", "{}");
        return;
      }

      instanceUsers.put(email.group(1), new InstanceUser(UUID.randomUUID().toString(), List.of("admin")));
      respond(res, 200, "application/json", "{}");
    } else if (path.startsWith("/api/user/registration/") && (method.equals("POST") || method.equals("PUT"))) {
      String id = path.substring(path.lastIndexOf('/') + 1);
      instanceUsers.replaceAll((email, user) -> user.id().equals(id) ? new InstanceUser(id, List.of("admin")) : user);
      respond(res, 200, "application/json", "{}");
    } else if (path.startsWith("/api/user/") && method.equals("DELETE")) {
      String id = path.substring(path.lastIndexOf('/') + 1);
      boolean removed = instanceUsers.values().removeIf(user -> user.id().equals(id));
      respond(res, removed ? 200 : 404, "application/json", "{}");
    } else {
      respond(res, 400, "text/plain", "The fake instance does not know the request [" + method + " " + path + "]");
    }
  }

  private void kubernetes(Request request, HTTPResponse res) throws IOException {
    // The pods of a Deployment that exists start again. The manifest that was applied stays as it is.
    if (restart(request)) {
      Integer failure = failures.get("restart");
      if (failure != null || !objects.containsKey(request.path())) {
        respond(res, failure != null ? failure : 404, "application/json", """
            {"kind":"Status","status":"Failure","message":"The fake cloud answered with this error."}""");
        return;
      }

      reads.remove(request.path());
      respond(res, 200, "application/json", "{}");
      return;
    }

    if (request.method().equals("PATCH")) {
      // A changed Deployment has pods that must start again
      if (!request.body().equals(objects.put(request.path(), request.body()))) {
        reads.remove(request.path());
        if (request.path().contains("/deployments/")) {
          podStarted.accept(request.body());
        }
      }

      respond(res, 200, "application/json", "{}");
      return;
    }

    if (!objects.containsKey(request.path())) {
      respond(res, 404, "application/json", """
          {"kind":"Status","status":"Failure","reason":"NotFound","code":404}""");
      return;
    }

    // Kubernetes deletes a namespace in the background, and everything inside it goes with it
    if (request.method().equals("DELETE")) {
      deleting.add(request.path());
      reads.remove(request.path());
      respond(res, 202, "application/json", "{}");
      return;
    }

    if (deleting.contains(request.path())) {
      if (ready(request.path())) {
        String namespace = request.path().substring(request.path().lastIndexOf("/namespaces/"));
        objects.keySet().removeIf(path -> path.endsWith(namespace) || path.contains(namespace + "/"));
        deleting.remove(request.path());
        respond(res, 404, "application/json", """
            {"kind":"Status","status":"Failure","reason":"NotFound","code":404}""");
      } else {
        respond(res, 200, "application/json", """
            {
              "status": {
                "phase": "Terminating"
              }
            }""");
      }

      return;
    }

    respond(res, 200, "application/json", ready(request.path()) ? """
        {
          "metadata": {
            "generation": 2
          },
          "status": {
            "availableReplicas": 1,
            "observedGeneration": 2,
            "replicas": 1,
            "updatedReplicas": 1
          }
        }""" : """
        {
          "metadata": {
            "generation": 2
          },
          "status": {
            "observedGeneration": 1,
            "replicas": 1,
            "updatedReplicas": 1
          }
        }""");
  }

  // Like Route 53, answers with the record of that name, or with the next record when there is none of that name.
  private void listRecords(HTTPRequest req, HTTPResponse res) throws IOException {
    String name = req.getURLParameter("name");
    Optional<String> found = records.containsKey(name) ? Optional.of(name) : records.keySet().stream().sorted().findFirst();
    String sets = found.map(record -> """
        <ResourceRecordSet>
          <Name>{{name}}.</Name>
          <Type>CNAME</Type>
          <TTL>300</TTL>
          <ResourceRecords>
            <ResourceRecord>
              <Value>{{value}}</Value>
            </ResourceRecord>
          </ResourceRecords>
        </ResourceRecordSet>""".replace("{{name}}", record).replace("{{value}}", records.get(record))).orElse("");
    respond(res, 200, "text/xml", """
        <?xml version="1.0"?>
        <ListResourceRecordSetsResponse xmlns="https://route53.amazonaws.com/doc/2013-04-01/">
          <ResourceRecordSets>{{sets}}</ResourceRecordSets>
          <IsTruncated>false</IsTruncated>
          <MaxItems>1</MaxItems>
        </ListResourceRecordSetsResponse>""".replace("{{sets}}", sets));
  }

  // True once the thing has been read more times than it must report that it is not ready.
  private boolean ready(String key) {
    return reads.computeIfAbsent(key, k -> new AtomicInteger()).incrementAndGet() > notReadyReads;
  }

  private void respond(HTTPResponse res, int status, String contentType, String body) throws IOException {
    res.setStatus(status);
    res.setContentType(contentType);
    res.getOutputStream().write(body.getBytes(StandardCharsets.UTF_8));
  }

  private void secret(HTTPResponse res) throws IOException {
    if (adminSecret == null) {
      respond(res, 400, "application/x-amz-json-1.1", """
          {"__type":"ResourceNotFoundException","Message":"Secrets Manager can't find the specified secret value for staging label: AWSCURRENT"}""");
      return;
    }

    // The secret's own JSON document is a string value, so its quotes, backslashes, and line breaks are escaped
    String escaped = adminSecret.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n");
    respond(res, 200, "application/x-amz-json-1.1", """
        {
          "ARN": "arn:aws:secretsmanager:us-east-2:123456789012:secret:admin",
          "Name": "admin",
          "SecretString": "{{secret}}"
        }""".replace("{{secret}}", escaped));
  }

  // The tenants, configuration sets and associations of SES. Like SES, it refuses to associate a configuration set
  // for a short time after the set is created, and names the error of a repeat or of something that is missing.
  private void ses(Request request, HTTPResponse res) throws IOException {
    String call = request.method() + " " + request.path();
    String tenant = jsonText(request.body(), "TenantName");
    String association = tenant + " " + jsonText(request.body(), "ResourceArn");
    String set = request.path().startsWith("/v2/email/configuration-sets/") ? request.path().substring("/v2/email/configuration-sets/".length()) :
        jsonText(request.body(), "ConfigurationSetName");

    String error = switch (call) {
      case "POST /v2/email/tenants" -> sesTenants.add(tenant) ? null : "AlreadyExistsException";
      case "POST /v2/email/tenants/delete" -> sesTenants.remove(tenant) ? null : "NotFoundException";
      case "POST /v2/email/configuration-sets" -> sesConfigurationSets.add(set) ? null : "AlreadyExistsException";
      case "POST /v2/email/tenants/resources" -> {
        if (association.contains(":configuration-set/") && !ready("set " + association)) {
          yield "BadRequestException";
        }

        yield sesAssociations.add(association) ? null : "AlreadyExistsException";
      }
      case "POST /v2/email/tenants/resources/delete" -> sesAssociations.remove(association) ? null : "NotFoundException";
      default -> request.method().equals("DELETE") && request.path().startsWith("/v2/email/configuration-sets/") ?
          (sesConfigurationSets.remove(set) ? null : "NotFoundException") : "UnknownOperationException";
    };

    if (error != null) {
      res.setHeader("x-amzn-ErrorType", error);
      respond(res, error.equals("NotFoundException") ? 404 : 400, "application/json", """
          {"message":"The fake cloud answered with this error."}""");
    } else {
      respond(res, 200, "application/json", "{}");
    }
  }

  // The tenant in the form that CloudFront returns it.
  private String tenant(String status) {
    return tenant(status, tenantEnabled);
  }

  private String tenant(String status, boolean enabled) {
    String domains = tenantDomains.stream().map(domain -> """
        <member>
          <Domain>{{domain}}</Domain>
          <Status>active</Status>
        </member>""".replace("{{domain}}", domain)).collect(Collectors.joining());
    return """
        <?xml version="1.0"?>
        <DistributionTenant xmlns="http://cloudfront.amazonaws.com/doc/2020-05-31/">
          <Id>{{id}}</Id>
          <DistributionId>dist_test</DistributionId>
          <Domains>{{domains}}</Domains>
          <Parameters>
            <member>
              <Name>durableId</Name>
              <Value>{{durableId}}</Value>
            </member>
          </Parameters>
          <ConnectionGroupId>cg_test</ConnectionGroupId>
          <Enabled>{{enabled}}</Enabled>
          <Status>{{status}}</Status>
        </DistributionTenant>""".replace("{{id}}", TENANT_ID)
                                .replace("{{domains}}", domains)
                                .replace("{{durableId}}", tenantDomains.getFirst().substring(0, tenantDomains.getFirst().indexOf('.')))
                                .replace("{{enabled}}", String.valueOf(enabled))
                                .replace("{{status}}", status);
  }

  private void tenantByDomain(HTTPRequest req, HTTPResponse res) throws IOException {
    String domain = req.getURLParameter("domain");
    if (tenantDomains.contains(domain)) {
      res.setHeader("ETag", "E" + tenantVersion.get());
      respond(res, 200, "text/xml", tenant("Deployed"));
    } else {
      respond(res, 404, "text/xml", cloudFrontError("EntityNotFound"));
    }
  }

  // Reads, changes, or deletes the tenant. Like CloudFront, it refuses to delete a tenant that is turned on, or one
  // at another version than the request names.
  private void tenantById(Request request, HTTPResponse res) throws IOException {
    if (tenantDomains.isEmpty()) {
      respond(res, 404, "text/xml", cloudFrontError("EntityNotFound"));
      return;
    }

    switch (request.method()) {
      case "DELETE" -> {
        if (!("E" + tenantVersion.get()).equals(request.headers().get("If-Match"))) {
          respond(res, 412, "text/xml", cloudFrontError("PreconditionFailed"));
        } else if (tenantEnabled) {
          respond(res, 409, "text/xml", cloudFrontError("ResourceNotDisabled"));
        } else {
          tenantDomains.clear();
          res.setStatus(204);
        }
      }
      case "PUT" -> {
        tenantEnabled = Boolean.parseBoolean(text(request.body(), "Enabled"));
        tenantStaleReads.set(staleTenantReads);
        reads.remove("tenant");
        res.setHeader("ETag", "E" + tenantVersion.incrementAndGet());
        respond(res, 200, "text/xml", tenant("InProgress"));
      }
      default -> {
        if (tenantStaleReads.getAndUpdate(left -> Math.max(0, left - 1)) > 0) {
          res.setHeader("ETag", "E" + (tenantVersion.get() - 1));
          respond(res, 200, "text/xml", tenant("Deployed", !tenantEnabled));
        } else {
          res.setHeader("ETag", "E" + tenantVersion.get());
          respond(res, 200, "text/xml", tenant(ready("tenant") ? "Deployed" : "InProgress"));
        }
      }
    }
  }

  /**
   * A user of the fake instance.
   *
   * @param adminRoles The roles of the user's registration with the FusionAuth admin application. Null means the user
   *                   has no registration.
   */
  public record InstanceUser(String id, List<String> adminRoles) {
  }

  /**
   * A request that the fake cloud received.
   *
   * @param state The state of the deployment when the request arrived, if a test set the probe.
   */
  public record Request(String method, String path, String query, Map<String, String> headers, String body, DeploymentState state) {
  }
}
