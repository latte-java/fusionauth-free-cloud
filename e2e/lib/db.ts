import { execFileSync } from 'node:child_process';
import { config } from './env';

/**
 * Runs SQL against the app's database with the local `psql`, using the connection the app itself is configured with.
 * Values are passed as psql variables and referenced as :'name' in the SQL, so nothing is spliced into the statement.
 */
export function sql(statement: string, values: Record<string, string> = {}): void {
  run(statement, values, []);
}

/**
 * Runs a query the same way and returns its rows, one per line, with the columns of a row separated by `|`.
 */
export function query(statement: string, values: Record<string, string> = {}): string[] {
  return run(statement, values, ['-A', '-t']).split('\n').filter((row) => row !== '');
}

function run(statement: string, values: Record<string, string>, options: string[]): string {
  const url = /^jdbc:postgresql:\/\/([^:/]+):(\d+)\/(.+)$/.exec(config('db.url'));
  if (!url) {
    throw new Error(`Unsupported database URL [${config('db.url')}]`);
  }

  const args = ['-q', '-h', url[1], '-p', url[2], '-U', config('db.username'), '-d', url[3], '-v', 'ON_ERROR_STOP=1', ...options];
  for (const [name, value] of Object.entries(values)) {
    args.push('-v', `${name}=${value}`);
  }

  // psql only substitutes variables in SQL read from a file or standard input, not from -c.
  return execFileSync('psql', args, {
    encoding: 'utf8',
    env: { ...process.env, PGPASSWORD: config('db.password') },
    input: statement,
    stdio: ['pipe', 'pipe', 'inherit'],
  });
}
