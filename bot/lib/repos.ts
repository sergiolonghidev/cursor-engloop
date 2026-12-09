/**
 * Repos the GitHub channel watches when not overridden at serve/deploy.
 * Prefer also passing --cursor-events-repo / --repo so deploy config stays explicit.
 * Agent SDK channel only (not Cloud Agents). See docs/github-setup.md.
 */
export const REPOS: readonly string[] = ["sergiolonghidev/cursor-engloop"];

export function watches(fullName: string): boolean {
  if (REPOS.length === 0) {
    // cursorAccount: true with no list → admit any connected repo at runtime
    return true;
  }
  return REPOS.some((repo) => repo.toLowerCase() === fullName.toLowerCase());
}
