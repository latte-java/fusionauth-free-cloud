/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.service;

import module java.base;
import module java.net.http;
import module org.lattejava.fafc;
import module org.lattejava.jwt;

import org.lattejava.fafc.service.internal.UserSearchResponseJSON;
import org.lattejava.web.Configuration;

/**
 * Reads users from the login tokens, and from FusionAuth, which is the only place that holds their emails.
 */
public class UserService {
  /**
   * The FusionAuth application role of an admin of FusionAuth Free Cloud itself.
   */
  public static final String ADMIN_ROLE = "admin";
  private static final System.Logger LOG = System.getLogger(UserService.class.getName());
  // How many users one search asks FusionAuth for
  private static final int SEARCH_SIZE = 200;
  private static final Duration TIMEOUT = Duration.ofSeconds(10);
  private final String apiKey;
  private final HttpClient http = HttpClient.newBuilder().connectTimeout(TIMEOUT).build();
  private final String searchURL;

  /**
   * @param config The settings. {@code fusionauth.apiKey} is an API key that may search FusionAuth's users. Without
   *               it, no emails are read.
   */
  public UserService(Configuration config) {
    String issuer = config.get("fusionauth.issuer");
    this.apiKey = config.get("fusionauth.apiKey");
    this.searchURL = (issuer.endsWith("/") ? issuer.substring(0, issuer.length() - 1) : issuer) + "/api/user/search";
  }

  /**
   * @param jwt The JWT of a logged in user.
   * @return True if the JWT holds the admin role. A JWT without roles is not an admin's.
   */
  public static boolean isAdmin(JWT jwt) {
    List<String> roles = jwt.getList("roles", String.class);
    return roles != null && roles.contains(ADMIN_ROLE);
  }

  /**
   * Convert a JWT to a User. The `sub` claim carries the FusionAuth user UUID.
   *
   * @param jwt The JWT to convert.
   * @return The User.
   */
  public static User toUser(JWT jwt) {
    String sub = jwt.getString("sub");
    if (sub == null) {
      throw new IllegalStateException("JWT missing required [sub] claim");
    }

    return new User(UUID.fromString(sub), jwt.getString("email"), isAdmin(jwt));
  }

  /**
   * Closes the connections to FusionAuth.
   */
  public void close() {
    http.close();
  }

  /**
   * Reads the emails of users from FusionAuth.
   *
   * @param userIds The FusionAuth user UUIDs.
   * @return The email of each user that FusionAuth knows, by user UUID. It is empty if the app has no API key, and
   *     lacks the users of any search that failed. A failure is logged.
   */
  public Map<UUID, String> emails(Collection<UUID> userIds) {
    Map<UUID, String> emails = new HashMap<>();
    if (apiKey == null || apiKey.isBlank() || userIds.isEmpty()) {
      return emails;
    }

    List<UUID> ids = List.copyOf(new LinkedHashSet<>(userIds));
    for (int start = 0; start < ids.size(); start += SEARCH_SIZE) {
      List<UUID> page = ids.subList(start, Math.min(start + SEARCH_SIZE, ids.size()));
      try {
        search(page, emails);
      } catch (IOException | RuntimeException e) {
        LOG.log(System.Logger.Level.WARNING, "Unable to read the emails of [" + page.size() + "] users from FusionAuth", e);
      } catch (InterruptedException e) {
        Thread.currentThread().interrupt();
        LOG.log(System.Logger.Level.WARNING, "Interrupted while reading the emails of [" + page.size() + "] users from FusionAuth", e);
        break;
      }
    }

    return emails;
  }

  private void search(List<UUID> ids, Map<UUID, String> emails) throws IOException, InterruptedException {
    // The ids are UUIDs, so they need no JSON escaping
    String body = """
        {"search":{"ids":[{{ids}}],"numberOfResults":{{count}}}}"""
        .replace("{{ids}}", ids.stream().map(id -> "\"" + id + "\"").collect(Collectors.joining(",")))
        .replace("{{count}}", String.valueOf(ids.size()));
    HttpRequest request = HttpRequest.newBuilder(URI.create(searchURL))
                                     .timeout(TIMEOUT)
                                     .header("Authorization", apiKey)
                                     .header("Content-Type", "application/json")
                                     .POST(HttpRequest.BodyPublishers.ofString(body))
                                     .build();
    HttpResponse<String> response = http.send(request, HttpResponse.BodyHandlers.ofString());
    if (response.statusCode() != 200) {
      throw new IllegalStateException("FusionAuth answered the user search with HTTP [" + response.statusCode() + "]");
    }

    UserSearchResponse found = UserSearchResponseJSON.fromJSON(response.body());
    if (found.users() == null) {
      return;
    }

    for (UserSearchResponse.FoundUser user : found.users()) {
      if (user.id() != null && user.email() != null) {
        emails.put(UUID.fromString(user.id()), user.email());
      }
    }
  }
}
