/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;
import module org.lattejava.fafc;

import org.lattejava.fafc.service.provisioning.internal.KubernetesDeploymentJSON;

/**
 * Creates the Kubernetes objects of an instance in the EKS cluster, and keeps the FusionAuth image on every node. The
 * objects are the manifests in {@code src/main/resources/kubernetes}, with their {@code {{name}}} placeholders
 * replaced.
 */
public class ClusterProvisioner {
  public static final String IMAGE_CACHE_NAMESPACE = "fusionauth-free-cloud";
  // The lines of the kickstart file that mark the start and the end of the request that sets the email settings
  public static final String EMAIL_BEGIN = "@email-begin";
  public static final String EMAIL_END = "@email-end";
  public static final String LICENSE_VARIABLE = "#{ENV.KICKSTART_LICENSE_ID}";
  // A value that the kickstart file puts inside a JSON string must not be able to end the string or start an escape
  private static final Pattern JSON_SAFE = Pattern.compile("[^\"\\\\\\p{Cntrl}]+");
  private static final String NAMESPACES = "/api/v1/namespaces/";
  private static final Pattern PLACEHOLDER = Pattern.compile("\\{\\{([A-Za-z0-9]+)}}");
  // Changing this annotation of the pod makes Kubernetes replace the pod, which is what kubectl rollout restart does
  private static final String RESTART_PATCH = """
      {
        "spec": {
          "template": {
            "metadata": {
              "annotations": {
                "fusionauth-free.cloud/restarted-at": "{{now}}"
              }
            }
          }
        }
      }""";
  // Every value is written inside a double-quoted YAML string. None of these characters can end one or start an escape.
  private static final Pattern SAFE_VALUE = Pattern.compile("[A-Za-z0-9 ._/:@=?&+,-]*");
  private final KubernetesClient kubernetes;
  private final Poller poller;
  private final ProvisioningSettings settings;
  private final Map<String, String> templates = new ConcurrentHashMap<>();

  public ClusterProvisioner(ProvisioningSettings settings, KubernetesClient kubernetes, Poller poller) {
    this.kubernetes = kubernetes;
    this.poller = poller;
    this.settings = settings;
  }

  private static String deploymentPath(Instance instance) {
    return "/apis/apps/v1/namespaces/" + instance.namespace() + "/deployments/fusionauth";
  }

  private static String base64(String value) {
    return Base64.getEncoder().encodeToString(value.getBytes(StandardCharsets.UTF_8));
  }

  // Takes the two marker lines out of the kickstart file, and the request between them unless the instance has email.
  private static String emailRequest(String kickstartFile, boolean keep) {
    StringBuilder result = new StringBuilder(kickstartFile.length());
    boolean inside = false;
    for (String line : (Iterable<String>) kickstartFile.lines()::iterator) {
      if (line.contains(EMAIL_BEGIN)) {
        inside = true;
      } else if (line.contains(EMAIL_END)) {
        inside = false;
      } else if (keep || !inside) {
        result.append(line).append('\n');
      }
    }

    return result.toString();
  }

  private static String load(String name) {
    try (InputStream in = ClusterProvisioner.class.getResourceAsStream("/kubernetes/" + name)) {
      if (in == null) {
        throw new IllegalStateException("The Kubernetes manifest [" + name + "] is missing from the application");
      }

      return new String(in.readAllBytes(), StandardCharsets.UTF_8);
    } catch (IOException e) {
      throw new UncheckedIOException(e);
    }
  }

  /**
   * Waits until the instance's FusionAuth pod is running and answers its status check.
   *
   * @param instance The instance.
   * @throws ProvisioningException If the pod is not ready in time.
   */
  public void awaitReady(Instance instance) {
    String path = deploymentPath(instance);
    poller.await("FusionAuth to start in the namespace [" + instance.namespace() + "]",
        () -> kubernetes.get(path).map(KubernetesDeploymentJSON::fromJSON).map(KubernetesDeployment::ready).orElse(false));
  }

  /**
   * Makes every node, including nodes added later, pull the FusionAuth image and keep it. The image is the one in the
   * settings, so changing the setting moves every node to the new image.
   *
   * @throws ProvisioningException If the cluster rejects a manifest or cannot be reached.
   */
  public void cacheImage() {
    Map<String, String> values = Map.of("image", settings.image());
    kubernetes.apply(NAMESPACES + IMAGE_CACHE_NAMESPACE, render("image-cache-namespace.yaml", values));
    kubernetes.apply("/apis/apps/v1/namespaces/" + IMAGE_CACHE_NAMESPACE + "/daemonsets/fusionauth-image", render("image-cache.yaml", values));
  }

  /**
   * Deletes the instance's namespace, which deletes everything in it, and waits until it is gone. Running it again
   * for the same instance does nothing.
   *
   * @param instance The instance.
   * @throws ProvisioningException If the cluster rejects the request, cannot be reached, or does not finish in time.
   */
  public void delete(Instance instance) {
    String namespace = NAMESPACES + instance.namespace();
    kubernetes.delete(namespace);
    poller.await("the namespace [" + instance.namespace() + "] to be deleted", () -> kubernetes.get(namespace).isEmpty());
  }

  /**
   * Creates the instance's namespace and everything in it. Running it again for the same instance changes the objects
   * to match, and a new password replaces the FusionAuth pod so that it picks the password up.
   *
   * @param instance         The instance.
   * @param databaseURL      The JDBC URL of the instance's database.
   * @param databasePassword The password of the instance's database role.
   * @param kickstart        The instance's values for the kickstart file. FusionAuth only reads them when it first
   *                         starts on an empty database, so a change to them later has no effect.
   * @throws ProvisioningException If the cluster rejects a manifest or cannot be reached, or if a kickstart value
   *                               holds a character that cannot be inside a JSON string.
   */
  public void deploy(Instance instance, String databaseURL, String databasePassword, Kickstart kickstart) {
    // The values are left out of the message, because two of them are secrets
    List<String> checked = new ArrayList<>(List.of(kickstart.adminEmail(), kickstart.apiKey(), kickstart.clientSecret()));
    if (kickstart.licenseKey() != null) {
      checked.add(kickstart.licenseKey());
    }

    SMTPLogin smtp = kickstart.smtp();
    if (smtp != null) {
      checked.addAll(List.of(smtp.host(), smtp.username(), smtp.password(), smtp.sender(), smtp.senderName()));
    }

    for (String value : checked) {
      if (!JSON_SAFE.matcher(value).matches()) {
        throw new ProvisioningException("A kickstart value of the instance [" + instance.durableId() +
            "] is empty or holds a quote, a backslash or a control character, which the kickstart file cannot hold");
      }
    }

    byte[] password = databasePassword.getBytes(StandardCharsets.UTF_8);
    Map<String, String> values = new HashMap<>();
    values.put("accountURL", settings.accountURL());
    values.put("adminApplicationId", LoginProvisioner.ADMIN_APPLICATION_ID);
    values.put("adminEmailBase64", base64(kickstart.adminEmail()));
    values.put("apiKeyBase64", base64(kickstart.apiKey()));
    values.put("clientId", kickstart.clientId().toString());
    values.put("clientSecretBase64", base64(kickstart.clientSecret()));
    values.put("cloudHost", instance.cloudHost());
    values.put("databaseName", instance.databaseName());
    values.put("databasePasswordBase64", Base64.getEncoder().encodeToString(password));
    values.put("databaseURL", databaseURL);
    values.put("durableId", instance.durableId());
    values.put("gatewayNamespace", settings.gatewayNamespace());
    values.put("identityProviderId", LoginProvisioner.IDENTITY_PROVIDER_ID);
    values.put("image", settings.image());
    values.put("licenseKeyBase64", kickstart.licenseKey() != null ? base64(kickstart.licenseKey()) : "");
    values.put("namespace", instance.namespace());
    values.put("originHost", instance.originHost());
    values.put("secretVersion", secretVersion(instance, password));
    values.put("smtpHost", smtp != null ? smtp.host() : "");
    values.put("smtpPasswordBase64", smtp != null ? base64(smtp.password()) : "");
    values.put("smtpSender", smtp != null ? smtp.sender() : "");
    values.put("smtpSenderNameBase64", smtp != null ? base64(smtp.senderName()) : "");
    values.put("smtpUsername", smtp != null ? smtp.username() : "");
    values.put("vpcCIDR", settings.vpcCIDR());

    // The namespace comes first, and the Deployment comes after everything that its pod needs
    String namespace = NAMESPACES + instance.namespace();
    kubernetes.apply(namespace, render("namespace.yaml", values));
    kubernetes.apply(namespace + "/secrets/fusionauth-database", render("secret.yaml", values));
    kubernetes.apply(namespace + "/secrets/fusionauth-kickstart", render("kickstart-secret.yaml", values));

    // The kickstart file only names a license when there is a key, so that FusionAuth is never given an empty one
    String kickstartFile = render("kickstart-config-map.yaml", values);
    if (kickstart.licenseKey() == null) {
      kickstartFile = kickstartFile.lines().filter(line -> !line.contains(LICENSE_VARIABLE)).collect(Collectors.joining("\n", "", "\n"));
    }

    kubernetes.apply(namespace + "/configmaps/fusionauth-kickstart", emailRequest(kickstartFile, smtp != null));
    kubernetes.apply(namespace + "/resourcequotas/fusionauth", render("resource-quota.yaml", values));
    kubernetes.apply("/apis/networking.k8s.io/v1/namespaces/" + instance.namespace() + "/networkpolicies/fusionauth", render("network-policy.yaml", values));
    kubernetes.apply(deploymentPath(instance), render("deployment.yaml", values));
    kubernetes.apply(namespace + "/services/fusionauth", render("service.yaml", values));

    // Without a gateway the instance runs, but nothing outside the cluster can reach it
    if (settings.gatewayName() != null) {
      values.put("gatewayName", settings.gatewayName());
      kubernetes.apply("/apis/gateway.networking.k8s.io/v1/namespaces/" + instance.namespace() + "/httproutes/fusionauth", render("http-route.yaml", values));
    }
  }

  /**
   * Starts the instance's FusionAuth pod again. Kubernetes starts the new pod first, and stops the old one when the
   * new one is ready, so the instance keeps answering. Follow it with {@link #awaitReady(Instance)} to wait for the
   * new pod.
   *
   * @param instance The instance.
   * @throws ProvisioningException If the instance has no Deployment, or the cluster rejects the change or cannot be
   *                               reached.
   */
  public void restart(Instance instance) {
    kubernetes.patch(deploymentPath(instance), RESTART_PATCH.replace("{{now}}", Instant.now().toString()));
  }

  /**
   * Reads what the cluster holds for the instance.
   *
   * @param instance The instance.
   * @return {@link ClusterState#MISSING} if the cluster has no FusionAuth Deployment for the instance,
   *     {@link ClusterState#RUNNING} if its pod is running and answers its status check, and
   *     {@link ClusterState#NOT_READY} otherwise.
   * @throws ProvisioningException If the cluster rejects the request or cannot be reached.
   */
  public ClusterState state(Instance instance) {
    return kubernetes.get(deploymentPath(instance))
                     .map(KubernetesDeploymentJSON::fromJSON)
                     .map(deployment -> deployment.ready() ? ClusterState.RUNNING : ClusterState.NOT_READY)
                     .orElse(ClusterState.MISSING);
  }

  private String render(String name, Map<String, String> values) {
    String template = templates.computeIfAbsent(name, ClusterProvisioner::load);
    return PLACEHOLDER.matcher(template).replaceAll(match -> {
      String key = match.group(1);
      String value = values.get(key);
      if (value == null) {
        throw new IllegalStateException("The Kubernetes manifest [" + name + "] needs a value for [" + key + "]");
      }

      // The value is left out of the message, because it can be a password
      if (!SAFE_VALUE.matcher(value).matches()) {
        throw new IllegalArgumentException("The value of [" + key + "] holds a character that is not allowed in the Kubernetes manifest [" + name + "]");
      }

      return Matcher.quoteReplacement(value);
    });
  }

  // A short hash of the password, so the value changes only when the password does. The password is long and random,
  // so the hash tells a reader of the Deployment nothing about it.
  private String secretVersion(Instance instance, byte[] password) {
    try {
      MessageDigest digest = MessageDigest.getInstance("SHA-256");
      digest.update(instance.durableId().getBytes(StandardCharsets.UTF_8));
      digest.update(password);
      return HexFormat.of().formatHex(digest.digest(), 0, 8);
    } catch (NoSuchAlgorithmException e) {
      throw new IllegalStateException(e);
    }
  }
}
