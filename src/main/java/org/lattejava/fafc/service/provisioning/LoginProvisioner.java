/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service.provisioning;

import module java.base;
import module java.net.http;
import module org.lattejava.fafc;

import org.lattejava.fafc.service.provisioning.internal.FusionAuthApplicationJSON;
import org.lattejava.fafc.service.provisioning.internal.FusionAuthUserJSON;

/**
 * Sets up how the members of an organization log in to its instance: with their FusionAuth Free Cloud account, through
 * an identity provider in the instance that points at the account FusionAuth.
 *
 * <p>In the account FusionAuth, each instance has its own application, and each member is registered with it. In the
 * instance, each member is a user with the admin role, and one identity provider uses that application. A kickstart
 * file creates the first user and the identity provider when the instance first starts. The calls to the instance
 * here are for members who join later, and for repairs.
 *
 * <p>Every method can be run again for the same instance.
 */
public class LoginProvisioner {
  /**
   * The id of the FusionAuth admin application, which is the same in every FusionAuth.
   */
  public static final String ADMIN_APPLICATION_ID = "3c219e58-ed0e-4b18-ad48-f4f92793ae32";
  /**
   * The id of the identity provider in every instance. The "Open" link of the account home page sends it as the
   * {@code idp_hint}.
   */
  public static final String IDENTITY_PROVIDER_ID = "9bc29c91-3a00-43f6-8ecf-1cf18d23fb78";
  private static final Duration TIMEOUT = Duration.ofSeconds(10);
  private final String accountAPIKey;
  private final String accountURL;
  private final HttpClient http = HttpClient.newBuilder().connectTimeout(TIMEOUT).build();
  private final String instanceURL;

  public LoginProvisioner(ProvisioningSettings settings) {
    this.accountAPIKey = settings.accountAPIKey();
    this.accountURL = settings.accountURL();
    this.instanceURL = settings.instanceURL();
  }

  /**
   * @param value Any text.
   * @return The text with the characters escaped that cannot be inside a JSON string.
   */
  public static String escape(String value) {
    StringBuilder escaped = new StringBuilder(value.length() + 8);
    for (int i = 0; i < value.length(); i++) {
      char c = value.charAt(i);
      switch (c) {
        case '"' -> escaped.append("\\\"");
        case '\\' -> escaped.append("\\\\");
        default -> {
          if (c < 0x20) {
            escaped.append(String.format("\\u%04x", (int) c));
          } else {
            escaped.append(c);
          }
        }
      }
    }

    return escaped.toString();
  }

  private static String encode(String value) {
    return URLEncoder.encode(value, StandardCharsets.UTF_8);
  }

  /**
   * Closes the connections to the account FusionAuth and to the instances.
   */
  public void close() {
    http.close();
  }

  /**
   * Makes a user an admin of the instance. Creates the user, without a password, if the instance has no user with
   * that email, and gives the user the admin role on the FusionAuth admin application if they lack it.
   *
   * @param instance The instance.
   * @param apiKey   The API key of the instance.
   * @param email    The email of the user, which is the email of their FusionAuth Free Cloud account.
   * @throws ProvisioningException If the instance rejects a request or cannot be reached.
   */
  public void createAdmin(Instance instance, String apiKey, String email) {
    String base = instanceURL(instance);
    Optional<FusionAuthUser.User> user = findUser(base, apiKey, email);
    if (user.isEmpty()) {
      String body = """
          {
            "user": {
              "email": "{{email}}"
            },
            "registration": {
              "applicationId": "{{applicationId}}",
              "roles": ["admin"]
            },
            "skipVerification": true
          }""".replace("{{email}}", escape(email)).replace("{{applicationId}}", ADMIN_APPLICATION_ID);
      expect(send("POST", base + "/api/user/registration", apiKey, body), "create the user [" + email + "] in", instance, 200);
      return;
    }

    FusionAuthUser.User found = user.get();
    Optional<FusionAuthUser.Registration> registration = found.registrations() == null ? Optional.empty() :
        found.registrations().stream().filter(r -> ADMIN_APPLICATION_ID.equals(r.applicationId())).findFirst();
    if (registration.isPresent() && registration.get().roles() != null && registration.get().roles().contains("admin")) {
      return;
    }

    String body = """
        {
          "registration": {
            "applicationId": "{{applicationId}}",
            "roles": ["admin"]
          }
        }""".replace("{{applicationId}}", ADMIN_APPLICATION_ID);
    String url = base + "/api/user/registration/" + found.id();
    if (registration.isPresent()) {
      expect(send("PUT", url, apiKey, body), "make the user [" + email + "] an admin of", instance, 200);
    } else {
      expect(send("POST", url, apiKey, body), "make the user [" + email + "] an admin of", instance, 200);
    }
  }

  /**
   * Creates the instance's application in the account FusionAuth, unless it exists. The id of the application is the
   * id of the organization.
   *
   * @param organization The organization.
   * @param instance     The organization's instance.
   * @return The client secret of the application.
   * @throws ProvisioningException If the account FusionAuth rejects a request or cannot be reached.
   */
  public String createApplication(Organization organization, Instance instance) {
    String url = accountURL + "/api/application/" + organization.id();
    HttpResponse<String> found = send("GET", url, accountAPIKey, null);
    if (found.statusCode() == 404) {
      String body = """
          {
            "application": {
              "name": "Instance {{cloudId}} ({{durableId}})",
              "oauthConfiguration": {
                "authorizedRedirectURLs": [
                  "https://{{cloudHost}}/oauth2/callback",
                  "https://{{durableHost}}/oauth2/callback"
                ],
                "clientAuthenticationPolicy": "Required",
                "enabledGrants": ["authorization_code"],
                "generateRefreshTokens": false,
                "proofKeyForCodeExchangePolicy": "NotRequired",
                "requireRegistration": true
              }
            }
          }""".replace("{{cloudId}}", instance.cloudId())
              .replace("{{durableId}}", instance.durableId())
              .replace("{{cloudHost}}", instance.cloudHost())
              .replace("{{durableHost}}", instance.durableHost());
      found = send("POST", url, accountAPIKey, body);
    }

    // The answer holds the client secret, so it is left out of the message
    if (found.statusCode() != 200) {
      throw new ProvisioningException("Unable to create the application [" + organization.id() + "] in the account FusionAuth. It returned HTTP [" +
          found.statusCode() + "]");
    }

    FusionAuthApplication application = FusionAuthApplicationJSON.fromJSON(found.body());
    if (application.application() == null || application.application().oauthConfiguration() == null ||
        application.application().oauthConfiguration().clientSecret() == null) {
      throw new ProvisioningException("The application [" + organization.id() + "] in the account FusionAuth has no client secret");
    }

    return application.application().oauthConfiguration().clientSecret();
  }

  /**
   * Deletes the instance's application from the account FusionAuth, and with it the registrations of the members.
   * An application that does not exist is not an error.
   *
   * @param organizationId The id of the organization, which is the id of the application.
   * @throws ProvisioningException If the account FusionAuth rejects the request or cannot be reached.
   */
  public void deleteApplication(UUID organizationId) {
    HttpResponse<String> response = send("DELETE", accountURL + "/api/application/" + organizationId + "?hardDelete=true", accountAPIKey, null);
    if (response.statusCode() != 200 && response.statusCode() != 404) {
      throw new ProvisioningException("Unable to delete the application [" + organizationId + "] from the account FusionAuth. It returned HTTP [" +
          response.statusCode() + "]: [" + response.body() + "]");
    }
  }

  /**
   * Deletes a user from the instance. An instance that has no user with that email is not an error.
   *
   * @param instance The instance.
   * @param apiKey   The API key of the instance.
   * @param email    The email of the user.
   * @throws ProvisioningException If the instance rejects a request or cannot be reached.
   */
  public void deleteUser(Instance instance, String apiKey, String email) {
    String base = instanceURL(instance);
    Optional<FusionAuthUser.User> user = findUser(base, apiKey, email);
    if (user.isEmpty()) {
      return;
    }

    HttpResponse<String> response = send("DELETE", base + "/api/user/" + user.get().id() + "?hardDelete=true", apiKey, null);
    expect(response, "delete the user [" + email + "] from", instance, 200, 404);
  }

  /**
   * Creates the identity provider of the instance, or replaces it so that it is as a new instance has it.
   *
   * @param instance     The instance.
   * @param apiKey       The API key of the instance.
   * @param clientId     The id of the instance's application in the account FusionAuth.
   * @param clientSecret The client secret of that application.
   * @throws ProvisioningException If the instance rejects a request or cannot be reached.
   */
  public void putIdentityProvider(Instance instance, String apiKey, UUID clientId, String clientSecret) {
    String body = """
        {
          "identityProvider": {
            "type": "OpenIDConnect",
            "name": "FusionAuth Free Cloud",
            "enabled": true,
            "buttonText": "Log in with FusionAuth Free Cloud",
            "linkingStrategy": "LinkByEmailForExistingUser",
            "oauth2": {
              "authorization_endpoint": "{{accountURL}}/oauth2/authorize",
              "token_endpoint": "{{accountURL}}/oauth2/token",
              "userinfo_endpoint": "{{accountURL}}/oauth2/userinfo",
              "client_id": "{{clientId}}",
              "client_secret": "{{clientSecret}}",
              "scope": "openid email"
            },
            "applicationConfiguration": {
              "{{applicationId}}": {
                "enabled": true,
                "createRegistration": false
              }
            }
          }
        }""".replace("{{accountURL}}", escape(accountURL))
            .replace("{{clientId}}", clientId.toString())
            .replace("{{clientSecret}}", escape(clientSecret))
            .replace("{{applicationId}}", ADMIN_APPLICATION_ID);

    String url = instanceURL(instance) + "/api/identity-provider/" + IDENTITY_PROVIDER_ID;
    HttpResponse<String> response = send("PUT", url, apiKey, body);
    if (response.statusCode() == 404) {
      response = send("POST", url, apiKey, body);
    }

    expect(response, "set the identity provider of", instance, 200);
  }

  /**
   * Registers a user of the account FusionAuth with the instance's application, which lets the user log in to the
   * instance. A user that is registered already is not an error.
   *
   * @param organizationId The id of the organization, which is the id of the application.
   * @param userId         The FusionAuth user UUID of the member.
   * @throws ProvisioningException If the account FusionAuth rejects a request or cannot be reached.
   */
  public void register(UUID organizationId, UUID userId) {
    HttpResponse<String> found = send("GET", accountURL + "/api/user/registration/" + userId + "/" + organizationId, accountAPIKey, null);
    if (found.statusCode() == 200) {
      return;
    }

    String body = """
        {
          "registration": {
            "applicationId": "{{applicationId}}"
          }
        }""".replace("{{applicationId}}", organizationId.toString());
    HttpResponse<String> response = send("POST", accountURL + "/api/user/registration/" + userId, accountAPIKey, body);
    if (response.statusCode() != 200) {
      throw new ProvisioningException("Unable to register the user [" + userId + "] with the application [" + organizationId +
          "] in the account FusionAuth. It returned HTTP [" + response.statusCode() + "]: [" + response.body() + "]");
    }
  }

  /**
   * Deletes the registration of a user with the instance's application, which stops the user from logging in to the
   * instance. A user that is not registered is not an error.
   *
   * @param organizationId The id of the organization, which is the id of the application.
   * @param userId         The FusionAuth user UUID of the member.
   * @throws ProvisioningException If the account FusionAuth rejects the request or cannot be reached.
   */
  public void unregister(UUID organizationId, UUID userId) {
    HttpResponse<String> response = send("DELETE", accountURL + "/api/user/registration/" + userId + "/" + organizationId, accountAPIKey, null);
    if (response.statusCode() != 200 && response.statusCode() != 404) {
      throw new ProvisioningException("Unable to delete the registration of the user [" + userId + "] with the application [" + organizationId +
          "] in the account FusionAuth. It returned HTTP [" + response.statusCode() + "]: [" + response.body() + "]");
    }
  }

  private void expect(HttpResponse<String> response, String action, Instance instance, int... statuses) {
    for (int status : statuses) {
      if (response.statusCode() == status) {
        return;
      }
    }

    // 401 means that the instance does not know the API key, which is the case when its admin has deleted the key
    String reason = response.statusCode() == 401 ? "The instance refused the API key" :
        "It returned HTTP [" + response.statusCode() + "]: [" + response.body() + "]";
    throw new ProvisioningException("Unable to " + action + " the instance [" + instance.durableId() + "]. " + reason);
  }

  private Optional<FusionAuthUser.User> findUser(String base, String apiKey, String email) {
    HttpResponse<String> response = send("GET", base + "/api/user?email=" + encode(email), apiKey, null);
    return switch (response.statusCode()) {
      case 200 -> Optional.ofNullable(FusionAuthUserJSON.fromJSON(response.body()).user());
      case 404 -> Optional.empty();
      case 401 -> throw new ProvisioningException("Unable to read the user [" + email + "]. The instance refused the API key");
      default -> throw new ProvisioningException("Unable to read the user [" + email + "] from the instance. It returned HTTP [" +
          response.statusCode() + "]: [" + response.body() + "]");
    };
  }

  private String instanceURL(Instance instance) {
    return instanceURL != null ? instanceURL : "https://" + instance.durableHost();
  }

  private HttpResponse<String> send(String method, String url, String apiKey, String body) {
    HttpRequest.Builder request = HttpRequest.newBuilder(URI.create(url))
                                             .timeout(TIMEOUT)
                                             .header("Authorization", apiKey)
                                             .method(method, body != null ? HttpRequest.BodyPublishers.ofString(body) : HttpRequest.BodyPublishers.noBody());
    if (body != null) {
      request.header("Content-Type", "application/json");
    }

    // The query string can hold an email, so only the address before it goes in a message
    String address = url.contains("?") ? url.substring(0, url.indexOf('?')) : url;
    try {
      return http.send(request.build(), HttpResponse.BodyHandlers.ofString());
    } catch (IOException e) {
      throw new ProvisioningException("Unable to reach FusionAuth at [" + address + "]", e);
    } catch (InterruptedException e) {
      Thread.currentThread().interrupt();
      throw new ProvisioningException("Interrupted while calling FusionAuth at [" + address + "]", e);
    }
  }
}
