import { API_KEY, AUTH, EMAIL_DOMAIN, INSTANCE_TIMEOUT, PREFIX, PROVISIONING } from './env';
import { query, sql } from './db';

function organizations(): string[] {
  return query(`SELECT cloud_id FROM organizations WHERE cloud_id LIKE :'prefix' || '%' ORDER BY cloud_id;`, { prefix: PREFIX });
}

// Has the app delete the instances, because only the app can remove what it created in AWS. A deployment is marked as
// being deleted, and the app's timer then deletes the instance and, at the end, the organization. A deployment that
// the app is working on right now is left alone until the app lets go of it, because the app would write over the
// mark. An organization with no deployment has no instance, so its row is deleted here.
async function deleteInstances(): Promise<void> {
  const deadline = Date.now() + INSTANCE_TIMEOUT;
  for (;;) {
    sql(
      `UPDATE deployments SET state = 'DELETING'
       WHERE state <> 'DELETING'
         AND (claimed_by IS NULL OR claim_expires_at < extract(epoch FROM now()) * 1000)
         AND organization_id IN (SELECT id FROM organizations WHERE cloud_id LIKE :'prefix' || '%');
       DELETE FROM organizations
       WHERE cloud_id LIKE :'prefix' || '%' AND id NOT IN (SELECT organization_id FROM deployments);`,
      { prefix: PREFIX },
    );

    const left = organizations();
    if (left.length === 0) {
      return;
    }

    if (Date.now() > deadline) {
      throw new Error(`The app did not delete the instances of [${left.join(', ')}] in [${INSTANCE_TIMEOUT / 60_000}] minutes. ` +
        'They stay marked as being deleted, and the app deletes them once it can. Check the app log. The app needs AWS credentials, so start it with `AWS_PROFILE=fafc-local latte run`.');
    }

    await new Promise((resolve) => setTimeout(resolve, 2_000));
  }
}

/**
 * Removes everything that a run created: the organizations whose cloud id starts with the e2e prefix, with their
 * members, deployments and instances, and the users in FusionAuth whose email starts with it. It runs before the tests,
 * for a run that was stopped early, and again after them.
 */
export async function cleanup(): Promise<void> {
  if (PROVISIONING) {
    await deleteInstances();
  } else {
    // The app has created no instance. Members and deployments go with their organization.
    sql(`DELETE FROM organizations WHERE cloud_id LIKE :'prefix' || '%';`, { prefix: PREFIX });
  }

  const headers = { Authorization: API_KEY, 'Content-Type': 'application/json' };
  const res = await fetch(`${AUTH}/api/user/search?queryString=${encodeURIComponent(PREFIX)}&numberOfResults=200`, { headers });
  const users = ((await res.json()) as { users?: { id: string; email?: string }[] }).users ?? [];
  for (const user of users) {
    if (user.email?.startsWith(PREFIX) && user.email.endsWith(EMAIL_DOMAIN)) {
      await fetch(`${AUTH}/api/user/${user.id}?hardDelete=true`, { method: 'DELETE', headers });
    }
  }
}
