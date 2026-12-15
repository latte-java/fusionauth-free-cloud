/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;
import module java.net.http;

import java.security.cert.Certificate;

/**
 * A small client for the Kubernetes API of the EKS cluster. It does what provisioning needs: apply, change, read and
 * delete an object.
 */
public class KubernetesClient {
  // The name Kubernetes records as the owner of every field that this app sets
  private static final String FIELD_MANAGER = "fusionauth-free-cloud";
  private static final Duration REQUEST_TIMEOUT = Duration.ofSeconds(30);
  private final String baseURL;
  private final HttpClient http;
  private final EKSToken token;

  /**
   * @param baseURL              The URL of the cluster's API.
   * @param certificateAuthority The cluster's certificate authority as a Base64 encoded PEM file, or null to use the
   *                             JVM's certificate authorities.
   * @param token                Makes the login tokens.
   */
  public KubernetesClient(String baseURL, String certificateAuthority, EKSToken token) {
    this.baseURL = baseURL.endsWith("/") ? baseURL.substring(0, baseURL.length() - 1) : baseURL;
    this.token = token;

    HttpClient.Builder builder = HttpClient.newBuilder().connectTimeout(Duration.ofSeconds(10));
    if (certificateAuthority != null) {
      builder.sslContext(sslContext(certificateAuthority));
    }

    this.http = builder.build();
  }

  // The cluster's certificate is signed by the cluster's own authority, which no JVM trusts by default.
  private static SSLContext sslContext(String certificateAuthority) {
    byte[] pem;
    try {
      pem = Base64.getMimeDecoder().decode(certificateAuthority);
    } catch (IllegalArgumentException e) {
      throw new IllegalArgumentException("The cluster certificate authority is not a Base64 encoded PEM file", e);
    }

    try {
      KeyStore trusted = KeyStore.getInstance(KeyStore.getDefaultType());
      trusted.load(null, null);

      int index = 0;
      for (Certificate certificate : CertificateFactory.getInstance("X.509").generateCertificates(new ByteArrayInputStream(pem))) {
        trusted.setCertificateEntry("cluster-" + index++, certificate);
      }

      if (index == 0) {
        throw new IllegalArgumentException("The cluster certificate authority holds no certificates");
      }

      TrustManagerFactory factory = TrustManagerFactory.getInstance(TrustManagerFactory.getDefaultAlgorithm());
      factory.init(trusted);

      SSLContext context = SSLContext.getInstance("TLS");
      context.init(null, factory.getTrustManagers(), null);
      return context;
    } catch (GeneralSecurityException | IOException e) {
      throw new IllegalArgumentException("The cluster certificate authority is not a Base64 encoded PEM file", e);
    }
  }

  /**
   * Creates the object, or changes it to match the manifest if it exists. This is a Kubernetes server-side apply, so
   * applying the same manifest again changes nothing.
   *
   * @param path     The path of the object, which ends with its name.
   * @param manifest The object as YAML.
   * @throws ProvisioningException If the cluster rejects the manifest or cannot be reached.
   */
  public void apply(String path, String manifest) {
    HttpRequest request = request(path + "?fieldManager=" + FIELD_MANAGER + "&force=true")
        .header("Content-Type", "application/apply-patch+yaml")
        .method("PATCH", HttpRequest.BodyPublishers.ofString(manifest))
        .build();
    HttpResponse<String> response = send(request, path);
    if (response.statusCode() != 200 && response.statusCode() != 201) {
      throw failure("apply", path, response);
    }
  }

  /**
   * Deletes an object. An object that does not exist is not an error. Kubernetes deletes a namespace in the
   * background, so the namespace can still be read for a while after this returns.
   *
   * @param path The path of the object.
   * @throws ProvisioningException If the cluster rejects the request or cannot be reached.
   */
  public void delete(String path) {
    HttpResponse<String> response = send(request(path).DELETE().build(), path);
    int status = response.statusCode();
    if (status != 200 && status != 202 && status != 404) {
      throw failure("delete", path, response);
    }
  }

  /**
   * Reads an object.
   *
   * @param path The path of the object.
   * @return The object as JSON, or empty if it does not exist.
   * @throws ProvisioningException If the cluster rejects the request or cannot be reached.
   */
  public Optional<String> get(String path) {
    HttpResponse<String> response = send(request(path).GET().build(), path);
    return switch (response.statusCode()) {
      case 200 -> Optional.of(response.body());
      case 404 -> Optional.empty();
      default -> throw failure("read", path, response);
    };
  }

  /**
   * Changes the fields of an object that the patch names, and leaves the others as they are. The fields are recorded
   * as owned by another name than the one {@link #apply(String, String)} uses, so that applying the object's manifest
   * again does not take them out.
   *
   * @param path  The path of the object.
   * @param patch The fields to change, as a JSON merge patch.
   * @throws ProvisioningException If the object does not exist, the cluster rejects the patch, or the cluster cannot
   *                               be reached.
   */
  public void patch(String path, String patch) {
    HttpRequest request = request(path + "?fieldManager=" + FIELD_MANAGER + "-patch")
        .header("Content-Type", "application/merge-patch+json")
        .method("PATCH", HttpRequest.BodyPublishers.ofString(patch))
        .build();
    HttpResponse<String> response = send(request, path);
    if (response.statusCode() != 200) {
      throw failure("change", path, response);
    }
  }

  private ProvisioningException failure(String action, String path, HttpResponse<String> response) {
    return new ProvisioningException("Unable to " + action + " the Kubernetes object [" + path + "]. The cluster returned HTTP [" +
        response.statusCode() + "]: [" + response.body() + "]");
  }

  private HttpRequest.Builder request(String pathAndQuery) {
    return HttpRequest.newBuilder(URI.create(baseURL + pathAndQuery))
                      .timeout(REQUEST_TIMEOUT)
                      .header("Accept", "application/json")
                      .header("Authorization", "Bearer " + token.create());
  }

  private HttpResponse<String> send(HttpRequest request, String path) {
    try {
      return http.send(request, HttpResponse.BodyHandlers.ofString());
    } catch (IOException e) {
      throw new ProvisioningException("Unable to reach the Kubernetes API for [" + path + "]", e);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
      throw new ProvisioningException("Interrupted while calling the Kubernetes API for [" + path + "]", e);
    }
  }
}
