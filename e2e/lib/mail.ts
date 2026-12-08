import { MAILPIT } from './env';

interface Summary {
  ID: string;
  Subject: string;
}

async function search(email: string): Promise<Summary[]> {
  const query = encodeURIComponent(`to:"${email}"`);
  const res = await fetch(`${MAILPIT}/api/v1/search?query=${query}`);
  return ((await res.json()) as { messages: Summary[] }).messages ?? [];
}

/** Deletes every message to the address, so an older mail can't be mistaken for the one a step is waiting on. */
export async function clearMail(email: string): Promise<void> {
  const query = encodeURIComponent(`to:"${email}"`);
  await fetch(`${MAILPIT}/api/v1/search?query=${query}`, { method: 'DELETE' });
}

/**
 * Waits for a message to the address that contains a link matching the pattern and returns the link, the subject and
 * the message id. Links in `seen` are skipped, so a resend can wait for the new one. Returns null if none arrives in
 * time.
 */
export async function waitForLink(
  email: string,
  pattern: RegExp,
  seen: string[] = [],
  timeoutMs = 20_000,
): Promise<{ id: string; link: string; subject: string } | null> {
  const deadline = Date.now() + timeoutMs;
  while (Date.now() < deadline) {
    for (const summary of await search(email)) {
      const message = (await (await fetch(`${MAILPIT}/api/v1/message/${summary.ID}`)).json()) as { Text: string; HTML: string };
      const match = pattern.exec(message.Text) ?? pattern.exec(message.HTML);
      if (match && !seen.includes(match[0])) {
        return { id: summary.ID, link: match[0], subject: summary.Subject };
      }
    }
    await new Promise((resolve) => setTimeout(resolve, 300));
  }
  return null;
}

/** The address of Mailpit's rendering of a message's HTML part, for a screenshot of the email as a person sees it. */
export function htmlView(id: string): string {
  return `${MAILPIT}/view/${id}.html`;
}
