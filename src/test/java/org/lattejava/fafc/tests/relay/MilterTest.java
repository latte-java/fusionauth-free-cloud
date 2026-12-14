/*
 * Copyright (c) 2026 The Latte Project
 * SPDX-License-Identifier: MIT
 */
package org.lattejava.fafc.tests.relay;

import module java.base;
import module org.lattejava.fafc;
import module org.testng;

import java.io.Closeable;
import java.util.Optional;

import static org.testng.Assert.*;

/**
 * Talks to the real mail filter over a socket, in the packets that Postfix sends.
 */
@Test
public class MilterTest {
  private static final String CONTINUE = "c";
  private static final String LOGIN = "abcdefghijklmnopqrstuvwxyz012345";
  private static final String SENDER = "acme@mail.fusionauth-free.cloud";
  private final Map<String, String> senders = new ConcurrentHashMap<>();
  private volatile Instant now;
  private volatile boolean sendersFail;
  private Milter milter;

  @AfterMethod
  public void afterMethod() {
    milter.close();
  }

  @BeforeMethod
  public void beforeMethod() throws IOException {
    now = Instant.parse("2026-12-14T10:00:00Z");
    senders.clear();
    senders.put(LOGIN, SENDER);
    sendersFail = false;

    Senders lookup = login -> {
      if (sendersFail) {
        throw new IllegalStateException("The database is down");
      }

      return Optional.ofNullable(senders.get(login));
    };
    milter = new Milter(InetAddress.getLoopbackAddress(), 0, lookup, new RateLimiter(3, 100, () -> now));
    milter.start();
  }

  @Test(dataProvider = "addresses")
  public void address(String header, String expected) {
    // Use case: The one address of a From header is read whatever its display name holds, and a header with no
    // address, several, or a group has none.
    assertEquals(Milter.address(header), expected);
  }

  @DataProvider
  public Object[][] addresses() {
    return new Object[][]{
        {"acme@example.com", "acme@example.com"},
        {"  acme@example.com  ", "acme@example.com"},
        {"<acme@example.com>", "acme@example.com"},
        {"Acme <acme@example.com>", "acme@example.com"},
        {"\"Acme, Inc.\" <acme@example.com>", "acme@example.com"},
        {"\"A \\\" <evil@example.com>\" <acme@example.com>", "acme@example.com"},
        {"Acme (the <evil@example.com> one) <acme@example.com>", "acme@example.com"},
        {"=?UTF-8?B?QWNtZQ==?= <acme@example.com>", "acme@example.com"},
        {"evil@example.com <acme@example.com>", "acme@example.com"},
        {"", null},
        {"Acme", "Acme"},
        {"Acme Rockets", null},
        {"<>", null},
        {"<acme@example.com> trailing", null},
        {"<acme@example.com>, <evil@example.com>", null},
        {"acme@example.com, evil@example.com", null},
        {"<acme@example.com> <evil@example.com>", null},
        {"<evil@example.com <acme@example.com>>", null},
        {"Group: acme@example.com;", null},
        {"\"Acme <acme@example.com>", null},
        {"(Acme <acme@example.com>", null}
    };
  }

  @Test
  public void aborted() throws IOException {
    // Use case: A message that the client gives up is forgotten, so its headers and recipients do not count toward the
    // next message on the same connection.
    try (Client client = new Client()) {
      client.negotiate();
      assertEquals(client.mail(LOGIN, SENDER), CONTINUE);
      assertEquals(client.send('R', "<one@example.com>"), CONTINUE);
      assertEquals(client.send('L', "X-SES-TENANT", "other"), CONTINUE);
      client.sendNoReply('A');

      assertEquals(client.mail(LOGIN, SENDER), CONTINUE);
      assertEquals(client.send('R', "<two@example.com>"), CONTINUE);
      assertEquals(client.send('L', "From", SENDER), CONTINUE);
      assertEquals(client.endOfMessage(), List.of(
          "h X-SES-TENANT|" + LOGIN,
          "h X-SES-CONFIGURATION-SET|" + LOGIN,
          CONTINUE));
    }
  }

  @Test
  public void accepted() throws IOException {
    // Use case: A message from the login's own address is let through with the SES headers of the login added, and
    // without the headers the client wrote to steer SES or to name another sender. The last of a repeated header is
    // removed first.
    try (Client client = new Client()) {
      client.negotiate();
      assertEquals(client.mail(LOGIN, "<ACME@mail.fusionauth-free.cloud>"), CONTINUE);
      assertEquals(client.send('R', "<user@example.com>"), CONTINUE);
      assertEquals(client.send('L', "From", "\"Acme\" <Acme@Mail.FusionAuth-Free.cloud>"), CONTINUE);
      assertEquals(client.send('L', "X-SES-TENANT", "other"), CONTINUE);
      assertEquals(client.send('L', "Subject", "Reset your password"), CONTINUE);
      assertEquals(client.send('L', "x-ses-tenant", "another"), CONTINUE);
      assertEquals(client.send('L', "X-SES-Configuration-Set", "other"), CONTINUE);
      assertEquals(client.send('L', "Sender", "other@mail.fusionauth-free.cloud"), CONTINUE);
      assertEquals(client.send('L', "Return-Path", "<other@mail.fusionauth-free.cloud>"), CONTINUE);
      assertEquals(client.send('L', "Reply-To", "support@acme.example"), CONTINUE);

      assertEquals(client.endOfMessage(), List.of(
          "m 2 x-ses-tenant|",
          "m 1 x-ses-tenant|",
          "m 1 x-ses-configuration-set|",
          "m 1 sender|",
          "m 1 return-path|",
          "h X-SES-TENANT|" + LOGIN,
          "h X-SES-CONFIGURATION-SET|" + LOGIN,
          CONTINUE));
    }
  }

  @Test(dataProvider = "fromHeaders")
  public void fromHeader(String useCase, List<String> headers, boolean accepted) throws IOException {
    // Use case: A message is only let through when it has exactly one From header and that header's one address is
    // the address of the login, because SES would take any address of the shared domain.
    try (Client client = new Client()) {
      client.negotiate();
      assertEquals(client.mail(LOGIN, SENDER), CONTINUE);
      assertEquals(client.send('R', "<user@example.com>"), CONTINUE);
      for (String header : headers) {
        assertEquals(client.send('L', "From", header), CONTINUE);
      }

      List<String> replies = client.endOfMessage();
      if (accepted) {
        assertEquals(replies.getLast(), CONTINUE, useCase);
      } else {
        assertEquals(replies, List.of("y 550 5.7.1 The From header must be the one address " + SENDER), useCase);
      }
    }
  }

  @DataProvider
  public Object[][] fromHeaders() {
    return new Object[][]{
        {"the address alone", List.of(SENDER), true},
        {"the address with a name", List.of("Acme <" + SENDER + ">"), true},
        {"no From header", List.of(), false},
        {"two From headers", List.of(SENDER, SENDER), false},
        {"another instance's address", List.of("globex@mail.fusionauth-free.cloud"), false},
        {"another instance's address after its own in a name", List.of("\"" + SENDER + "\" <globex@mail.fusionauth-free.cloud>"), false},
        {"two addresses", List.of(SENDER + ", globex@mail.fusionauth-free.cloud"), false},
        {"an empty header", List.of(""), false}
    };
  }

  @Test
  public void limit() throws IOException {
    // Use case: Each recipient counts as one email. A message that would take the login over its limit is refused for
    // now and not counted, another login is not affected, and the login may send again in the next minute.
    senders.put("other", "globex@mail.fusionauth-free.cloud");
    try (Client client = new Client()) {
      client.negotiate();

      // Two recipients of the three that a minute allows.
      assertEquals(message(client, LOGIN, SENDER, 2).getLast(), CONTINUE);

      // Two more would be four, so the message is refused. One more is let through, and then the limit is reached.
      assertEquals(message(client, LOGIN, SENDER, 2), List.of("y 451 4.7.1 This instance has reached its sending limit. Try again later"));
      assertEquals(message(client, LOGIN, SENDER, 1).getLast(), CONTINUE);
      assertEquals(message(client, LOGIN, SENDER, 1), List.of("y 451 4.7.1 This instance has reached its sending limit. Try again later"));

      // The other login has its own count.
      assertEquals(message(client, "other", "globex@mail.fusionauth-free.cloud", 3).getLast(), CONTINUE);

      now = now.plusSeconds(60);
      assertEquals(message(client, LOGIN, SENDER, 3).getLast(), CONTINUE);
    }
  }

  @Test
  public void negotiate() throws IOException {
    // Use case: The filter asks Postfix for the right to add and change headers, and tells it not to send the steps
    // that the filter does not read, which include the body.
    try (Client client = new Client()) {
      assertEquals(client.negotiate(), List.of(6, 0x11, 0x313));
    }
  }

  @Test
  public void oversizedPacket() throws IOException {
    // Use case: A packet that is far larger than anything Postfix sends closes the connection without being read, so
    // that it cannot use up memory.
    try (Client client = new Client()) {
      // Only the length is sent, so the filter has read everything when it closes and the close is a clean one.
      client.out.writeInt(64 * 1024 * 1024);
      client.out.flush();
      assertEquals(client.in.read(), -1);
    }
  }

  @Test(dataProvider = "senders")
  public void sender(String useCase, String login, String envelope, boolean lookupFails, String expected) throws IOException {
    // Use case: A message is refused at its first step unless the client is logged in, the login exists, and the
    // envelope sender is the address of the login. A login that cannot be checked now is refused for now.
    sendersFail = lookupFails;
    try (Client client = new Client()) {
      client.negotiate();
      assertEquals(client.mail(login, envelope), expected, useCase);

      // Nothing of the refused message is let through, even if the client carries on.
      if (!expected.equals(CONTINUE)) {
        assertEquals(client.send('L', "From", SENDER), CONTINUE);
        assertEquals(client.endOfMessage(), List.of("y 550 5.7.1 Log in to send email"));
      }
    }
  }

  @DataProvider
  public Object[][] senders() {
    return new Object[][]{
        {"the login's address", LOGIN, "<" + SENDER + ">", false, CONTINUE},
        {"the login's address without brackets", LOGIN, SENDER, false, CONTINUE},
        {"no login", null, "<" + SENDER + ">", false, "y 550 5.7.1 Log in to send email"},
        {"a blank login", " ", "<" + SENDER + ">", false, "y 550 5.7.1 Log in to send email"},
        {"a login that does not exist", "nobody", "<" + SENDER + ">", false, "y 550 5.7.1 This login may not send email"},
        {"another instance's address", LOGIN, "<globex@mail.fusionauth-free.cloud>", false, "y 550 5.7.1 The sender must be " + SENDER},
        {"the empty sender of a bounce", LOGIN, "<>", false, "y 550 5.7.1 The sender must be " + SENDER},
        {"the database is down", LOGIN, "<" + SENDER + ">", true, "y 451 4.3.0 The relay cannot check this login now. Try again later"}
    };
  }

  // Sends one whole message with the given number of recipients, and returns the replies to its end.
  private List<String> message(Client client, String login, String sender, int recipients) throws IOException {
    assertEquals(client.mail(login, sender), CONTINUE);
    for (int i = 0; i < recipients; i++) {
      assertEquals(client.send('R', "<user" + i + "@example.com>"), CONTINUE);
    }

    assertEquals(client.send('L', "From", sender), CONTINUE);
    return client.endOfMessage();
  }

  /**
   * The side of the milter protocol that Postfix speaks. A reply is shown as its command letter, then its strings
   * joined with a bar. The reply that changes a header shows the position before the strings.
   */
  private class Client implements Closeable {
    private final DataInputStream in;
    private final DataOutputStream out;
    private final Socket socket;

    private Client() throws IOException {
      this.socket = new Socket(InetAddress.getLoopbackAddress(), milter.port());
      this.socket.setSoTimeout(10_000);
      this.in = new DataInputStream(socket.getInputStream());
      this.out = new DataOutputStream(socket.getOutputStream());
    }

    @Override
    public void close() throws IOException {
      socket.close();
    }

    private List<String> endOfMessage() throws IOException {
      sendNoReply('E');
      List<String> replies = new ArrayList<>();
      while (true) {
        String reply = read();
        replies.add(reply);
        if (!reply.startsWith("m ") && !reply.startsWith("h ")) {
          return replies;
        }
      }
    }

    // The start of a message, with the macros that carry the login just before it. A null login sends no login.
    private String mail(String login, String sender) throws IOException {
      ByteArrayOutputStream macros = new ByteArrayOutputStream();
      macros.write('M');
      macros.writeBytes(strings("i", "QUEUE1"));
      if (login != null) {
        macros.writeBytes(strings("{auth_authen}", login));
      }

      write('D', macros.toByteArray());
      return send('M', sender);
    }

    private List<Integer> negotiate() throws IOException {
      write('O', ByteBuffer.allocate(12).putInt(6).putInt(0x1FF).putInt(0x1FFFFF).array());
      out.flush();
      assertEquals(in.readInt(), 13);
      assertEquals(in.read(), 'O');
      return List.of(in.readInt(), in.readInt(), in.readInt());
    }

    private String read() throws IOException {
      int length = in.readInt();
      char command = (char) in.read();
      byte[] data = in.readNBytes(length - 1);
      if (data.length == 0) {
        return String.valueOf(command);
      }

      int from = command == 'm' ? 4 : 0;
      String text = new String(data, from, data.length - from - 1, StandardCharsets.UTF_8).replace('\0', '|');
      return command + " " + (command == 'm' ? ByteBuffer.wrap(data).getInt() + " " : "") + text;
    }

    private String send(char command, String... strings) throws IOException {
      write(command, strings(strings));
      out.flush();
      return read();
    }

    private void sendNoReply(char command) throws IOException {
      write(command, new byte[0]);
      out.flush();
    }

    private byte[] strings(String... strings) {
      ByteArrayOutputStream bytes = new ByteArrayOutputStream();
      for (String string : strings) {
        bytes.writeBytes(string.getBytes(StandardCharsets.UTF_8));
        bytes.write(0);
      }

      return bytes.toByteArray();
    }

    private void write(char command, byte[] data) throws IOException {
      out.writeInt(data.length + 1);
      out.write(command);
      out.write(data);
    }
  }
}
