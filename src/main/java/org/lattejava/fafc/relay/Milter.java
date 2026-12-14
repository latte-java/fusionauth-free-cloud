/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.relay;

import module java.base;

/**
 * The mail filter of the email relay. Postfix asks it about every message before it takes the message, over the
 * milter protocol, and tells it which login is sending. For each message the filter:
 *
 * <ol>
 *   <li>Rejects the message unless the envelope sender and the one {@code From} header are the address of the
 *   login.</li>
 *   <li>Rejects the message for now if the login has reached its limit.</li>
 *   <li>Removes every header that tells Amazon SES how to send, and the {@code Sender} and {@code Return-Path}
 *   headers, because the instance wrote them.</li>
 *   <li>Adds the SES headers that name the tenant and the configuration set of the login, which are both the login's
 *   name.</li>
 * </ol>
 *
 * <p>This is what stops one instance from sending as another, or under another's tenant: SES itself accepts any
 * address of the shared domain, and any tenant, from the relay.
 */
public class Milter implements Closeable {
  public static final String CONFIGURATION_SET_HEADER = "X-SES-CONFIGURATION-SET";
  public static final String TENANT_HEADER = "X-SES-TENANT";
  // What the filter may do to a message: add headers and change headers
  private static final int ACTIONS = 0x01 | 0x10;
  private static final System.Logger LOG = System.getLogger(Milter.class.getName());
  private static final String LOGIN_MACRO = "{auth_authen}";
  // A packet is a command and a few strings. The body is never sent.
  private static final int MAX_PACKET_BYTES = 128 * 1024;
  // The steps that Postfix need not send: connect, HELO, body, unknown commands, and DATA
  private static final int SKIPPED_STEPS = 0x01 | 0x02 | 0x10 | 0x100 | 0x200;
  private static final int VERSION = 6;
  private final ExecutorService executor = Executors.newVirtualThreadPerTaskExecutor();
  private final RateLimiter limiter;
  private final Senders senders;
  private final ServerSocket server;

  /**
   * Opens the port. Call {@link #start()} to take connections.
   *
   * @param address The address to listen on.
   * @param port    The port, or zero for any free port.
   * @param senders The address of each login.
   * @param limiter The limits of each login.
   * @throws IOException If the port cannot be opened.
   */
  public Milter(InetAddress address, int port, Senders senders, RateLimiter limiter) throws IOException {
    this.limiter = limiter;
    this.senders = senders;
    this.server = new ServerSocket(port, 50, address);
  }

  /**
   * Reads the one address of a {@code From} header.
   *
   * @param value The value of the header.
   * @return The address, or null if the header holds no address, more than one, or a group.
   */
  public static String address(String value) {
    // Take out quoted strings and comments, which may hold any character
    StringBuilder plain = new StringBuilder();
    boolean quoted = false;
    int comments = 0;
    for (int i = 0; i < value.length(); i++) {
      char c = value.charAt(i);
      if (c == '\\' && (quoted || comments > 0)) {
        i++;
      } else if (c == '"' && comments == 0) {
        quoted = !quoted;
      } else if (c == '(' && !quoted) {
        comments++;
      } else if (c == ')' && !quoted && comments > 0) {
        comments--;
      } else if (!quoted && comments == 0) {
        plain.append(c);
      }
    }

    String text = plain.toString().trim();
    if (quoted || comments > 0 || text.indexOf(',') >= 0 || text.indexOf(';') >= 0) {
      return null;
    }

    int open = text.indexOf('<');
    int close = text.indexOf('>');
    if (open < 0 && close < 0) {
      return text.isEmpty() || text.chars().anyMatch(Character::isWhitespace) ? null : text;
    }

    // One address in angle brackets, with nothing after it
    if (open < 0 || close != text.length() - 1 || text.indexOf('<', open + 1) >= 0 || text.indexOf('>') != close) {
      return null;
    }

    String address = text.substring(open + 1, close).trim();
    return address.isEmpty() || address.chars().anyMatch(Character::isWhitespace) ? null : address;
  }

  private static byte[] bytes(String... strings) {
    ByteArrayOutputStream out = new ByteArrayOutputStream();
    for (String string : strings) {
      out.writeBytes(string.getBytes(StandardCharsets.UTF_8));
      out.write(0);
    }

    return out.toByteArray();
  }

  // The strings of a packet, each of which ends with a zero byte.
  private static List<String> strings(byte[] data, int from) {
    List<String> strings = new ArrayList<>();
    int start = from;
    for (int i = from; i < data.length; i++) {
      if (data[i] == 0) {
        strings.add(new String(data, start, i - start, StandardCharsets.UTF_8));
        start = i + 1;
      }
    }

    return strings;
  }

  private static String unbracket(String address) {
    String trimmed = address.trim();
    return trimmed.startsWith("<") && trimmed.endsWith(">") ? trimmed.substring(1, trimmed.length() - 1) : trimmed;
  }

  private static void write(DataOutputStream out, char command, byte[] data) throws IOException {
    out.writeInt(data.length + 1);
    out.write(command);
    out.write(data);
  }

  @Override
  public void close() {
    try {
      server.close();
    } catch (IOException e) {
      // Nothing to do for a socket that will not close
    }

    executor.shutdownNow();
  }

  /**
   * @return The port that the filter listens on.
   */
  public int port() {
    return server.getLocalPort();
  }

  /**
   * Takes connections in the background, each on its own virtual thread, until the filter is closed.
   */
  public void start() {
    executor.execute(() -> {
      while (!server.isClosed()) {
        try {
          Socket socket = server.accept();
          executor.execute(() -> serve(socket));
        } catch (IOException | RejectedExecutionException e) {
          if (!server.isClosed()) {
            LOG.log(System.Logger.Level.ERROR, "Unable to take a connection from Postfix", e);
          }
        }
      }
    });
  }

  // The end of a message: every check that needs the whole message, then the changes to its headers.
  private void endOfMessage(DataOutputStream out, Message message) throws IOException {
    if (message == null) {
      reply(out, "550 5.7.1 Log in to send email");
      return;
    }

    if (message.fromHeaders != 1 || !message.sender.equalsIgnoreCase(address(message.from))) {
      LOG.log(System.Logger.Level.WARNING, "Rejected a message of the login [" + message.login + "] whose From header is not [" + message.sender + "]");
      reply(out, "550 5.7.1 The From header must be the one address " + message.sender);
      return;
    }

    if (!limiter.allow(message.login, Math.max(1, message.recipients))) {
      LOG.log(System.Logger.Level.WARNING, "The login [" + message.login + "] has reached its sending limit");
      reply(out, "451 4.7.1 This instance has reached its sending limit. Try again later");
      return;
    }

    // The last one of a name is removed first, so that the positions of the others do not change
    Map<String, Integer> removed = new LinkedHashMap<>();
    for (String name : message.headers) {
      String lower = name.toLowerCase(Locale.ROOT);
      if (lower.startsWith("x-ses-") || lower.equals("sender") || lower.equals("return-path")) {
        removed.merge(lower, 1, Integer::sum);
      }
    }

    for (Map.Entry<String, Integer> header : removed.entrySet()) {
      for (int index = header.getValue(); index >= 1; index--) {
        ByteArrayOutputStream data = new ByteArrayOutputStream();
        data.writeBytes(ByteBuffer.allocate(4).putInt(index).array());
        data.writeBytes(bytes(header.getKey(), ""));
        write(out, 'm', data.toByteArray());
      }
    }

    write(out, 'h', bytes(TENANT_HEADER, message.login));
    write(out, 'h', bytes(CONFIGURATION_SET_HEADER, message.login));
    write(out, 'c', new byte[0]);
  }

  // The start of a message. Postfix sends the login just before it.
  private Message mailFrom(DataOutputStream out, Map<String, String> macros, List<String> arguments) throws IOException {
    String login = macros.get(LOGIN_MACRO);
    if (login == null || login.isBlank()) {
      reply(out, "550 5.7.1 Log in to send email");
      return null;
    }

    Optional<String> sender;
    try {
      sender = senders.sender(login);
    } catch (RuntimeException e) {
      LOG.log(System.Logger.Level.ERROR, "Unable to read the sender of the login [" + login + "]", e);
      reply(out, "451 4.3.0 The relay cannot check this login now. Try again later");
      return null;
    }

    if (sender.isEmpty()) {
      reply(out, "550 5.7.1 This login may not send email");
      return null;
    }

    String envelope = arguments.isEmpty() ? "" : unbracket(arguments.getFirst());
    if (!sender.get().equalsIgnoreCase(envelope)) {
      LOG.log(System.Logger.Level.WARNING, "Rejected a message of the login [" + login + "] whose sender is not [" + sender.get() + "]");
      reply(out, "550 5.7.1 The sender must be " + sender.get());
      return null;
    }

    write(out, 'c', new byte[0]);
    return new Message(login, sender.get());
  }

  private void reply(DataOutputStream out, String text) throws IOException {
    write(out, 'y', bytes(text));
  }

  // One connection from Postfix, which carries the messages of one SMTP client, one after another.
  private void serve(Socket socket) {
    try (socket; DataInputStream in = new DataInputStream(new BufferedInputStream(socket.getInputStream()));
         DataOutputStream out = new DataOutputStream(new BufferedOutputStream(socket.getOutputStream()))) {
      Map<String, String> macros = new HashMap<>();
      Message message = null;
      while (true) {
        int length;
        try {
          length = in.readInt();
        } catch (EOFException e) {
          return;
        }

        if (length < 1 || length > MAX_PACKET_BYTES) {
          LOG.log(System.Logger.Level.WARNING, "Closed a connection that sent a packet of [" + length + "] bytes");
          return;
        }

        char command = (char) in.readUnsignedByte();
        byte[] data = in.readNBytes(length - 1);
        if (data.length != length - 1) {
          return;
        }

        switch (command) {
          case 'O' -> write(out, 'O', ByteBuffer.allocate(12).putInt(VERSION).putInt(ACTIONS).putInt(SKIPPED_STEPS).array());
          case 'D' -> {
            // The macros of the step that follows. Only the ones of the start of a message are needed.
            if (data.length > 0 && data[0] == 'M') {
              macros.clear();
              List<String> pairs = strings(data, 1);
              for (int i = 0; i + 1 < pairs.size(); i += 2) {
                macros.put(pairs.get(i), pairs.get(i + 1));
              }
            }
          }
          case 'M' -> {
            message = mailFrom(out, macros, strings(data, 0));
            macros.clear();
          }
          case 'R' -> {
            if (message != null) {
              message.recipients++;
            }

            write(out, 'c', new byte[0]);
          }
          case 'L' -> {
            List<String> header = strings(data, 0);
            if (message != null && !header.isEmpty()) {
              message.headers.add(header.getFirst());
              if (header.getFirst().equalsIgnoreCase("From")) {
                message.fromHeaders++;
                message.from = header.size() > 1 ? header.get(1) : "";
              }
            }

            write(out, 'c', new byte[0]);
          }
          case 'E' -> {
            endOfMessage(out, message);
            message = null;
          }
          case 'A', 'K' -> message = null;
          case 'Q' -> {
            return;
          }
          default -> write(out, 'c', new byte[0]);
        }

        out.flush();
      }
    } catch (IOException e) {
      LOG.log(System.Logger.Level.WARNING, "A connection from Postfix ended with an error", e);
    }
  }

  /**
   * What the filter knows of the message that is being sent.
   */
  private static class Message {
    private final List<String> headers = new ArrayList<>();
    private final String login;
    private final String sender;
    private String from;
    private int fromHeaders;
    private int recipients;

    private Message(String login, String sender) {
      this.login = login;
      this.sender = sender;
    }
  }
}
