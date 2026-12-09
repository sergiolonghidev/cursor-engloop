import {
  defaultGitHubAuth,
  defaultGitHubPullRequestDispatch,
  githubChannel,
} from "@grok/agent-sdk/channels/github";
import { watches } from "../lib/repos.js";

const MAX_DIFF_CHARS = 150_000;

export default githubChannel({
  botName: "engloop",
  // Repos come from deploy --cursor-events-repo / serve --repo.
  // Optional static list lives in bot/lib/repos.ts.
  cursorAccount: true,
  deliverReplies: false,
  onPullRequest: (ctx, pr) => {
    if (!watches(ctx.repository.fullName) || pr.draft) {
      return null;
    }
    const dispatch = defaultGitHubPullRequestDispatch(ctx, pr);
    if (dispatch === null) {
      return null;
    }
    return {
      auth: dispatch.auth,
      context: [
        "Run the engloop review playbook on this PR.",
        "Read pr/diff.patch. Delegate security-gate and quality-reviewer.",
        "Record both gates with record_gate, then call post_pr_review once.",
      ],
      async workspaceFiles() {
        const octokit = await ctx.github.getOctokit();
        const pull = {
          owner: ctx.repository.owner,
          repo: ctx.repository.name,
          pull_number: pr.number,
        };
        const [meta, diff] = await Promise.all([
          octokit.rest.pulls.get(pull),
          octokit.rest.pulls.get({ ...pull, mediaType: { format: "diff" } }),
        ]);
        const text = typeof diff.data === "string" ? diff.data : "";
        return {
          "pr/diff.patch":
            text.length > MAX_DIFF_CHARS
              ? `${text.slice(0, MAX_DIFF_CHARS)}\n…[truncated]\n`
              : text,
          "pr/head.sha": meta.data.head.sha,
          "pr/title.txt": meta.data.title ?? "",
          "pr/number.txt": String(pr.number),
        };
      },
    };
  },
  onComment: (ctx, comment) => {
    if (!watches(ctx.repository.fullName)) {
      return null;
    }
    const body = (comment.body ?? "").toLowerCase();
    if (!body.includes("/engloop") && !body.includes("@engloop")) {
      return null;
    }
    return {
      auth: defaultGitHubAuth(ctx),
      context: [
        "A human invoked /engloop on this GitHub thread.",
        "Load the engloop skill. Match a playbook from the comment and PR context.",
        "If pr/diff.patch exists, prefer the review playbook unless the comment asks for a fix.",
      ],
    };
  },
  onCheckSuite: (ctx, suite) => {
    if (!watches(ctx.repository.fullName)) {
      return null;
    }
    if (suite.conclusion !== "failure" || suite.pullRequests.length === 0) {
      return null;
    }
    return {
      auth: defaultGitHubAuth(ctx),
      context: [
        "CI failed on a pull request. Run the engloop ship playbook lightly:",
        "diagnose the failure, propose the smallest fix, do not merge.",
      ],
    };
  },
});
