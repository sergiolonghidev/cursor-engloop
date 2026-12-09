/**
 * Repos the GitHub channel watches.
 * Prefer deploy-time --cursor-events-repo; keep this list for local serve.
 * Edit to your org/user repos, or leave empty and pass --repo at serve.
 */
export const REPOS: readonly string[] = [];

export function watches(fullName: string): boolean {
  if (REPOS.length === 0) {
    // cursorAccount: true with no list → admit any connected repo at runtime
    return true;
  }
  return REPOS.some((repo) => repo.toLowerCase() === fullName.toLowerCase());
}
