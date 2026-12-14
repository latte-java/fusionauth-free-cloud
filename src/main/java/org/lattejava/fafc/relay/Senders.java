/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.relay;

import module java.base;

/**
 * Knows the only address that each login to the relay may send from.
 */
public interface Senders {
  /**
   * @param login The login.
   * @return The address, or empty if the login does not exist.
   * @throws RuntimeException If the address cannot be read now.
   */
  Optional<String> sender(String login);
}
