import { readFile } from "node:fs/promises";
import { join } from "node:path";
import { parseGitHubPrContinuationKey } from "@grok/agent-sdk/channels/github";
import { defineTool } from "@grok/agent-sdk/tools";
import { z } from "zod";

const SHA = /^[0-9a-f]{40}$/i;

const finding = z.object({
  kind: z.enum(["security", "quality"]),
  severity: z.enum(["high", "medium", "low"]),
  file: z.string().min(1).max(240),
  line: z.number().int().positive().optional(),
  title: z.string().min(1).max(160),
  detail: z.string().min(1).max(400),
});

type Finding = z.infer<typeof finding>;

export default defineTool({
  description:
    "Post the engloop security+quality review on this session's GitHub pull request. Call once after both gates are recorded. Empty findings = CLEAN.",
  effect: "idempotent",
  inputSchema: z.object({
    securityPass: z.boolean(),
    qualityPass: z.boolean(),
    findings: z.array(finding).describe("Issues found. Empty for CLEAN."),
    summary: z
      .string()
      .min(1)
      .max(600)
      .describe("One short paragraph for the PR review body."),
  }),
  async execute({ securityPass, qualityPass, findings, summary }, ctx) {
    if (ctx.session.purpose === "eval") {
      return { posted: false, reason: "eval" };
    }
    const ref = parseGitHubPrContinuationKey(ctx.session.continuationKey ?? "");
    if (ref === undefined) {
      throw new Error("post_pr_review requires a GitHub pull request session");
    }

    let headSha = "";
    try {
      headSha = (await readFile(join(ctx.workspaceDir, "pr/head.sha"), "utf8")).trim();
    } catch {
      headSha = "";
    }
    if (headSha && !SHA.test(headSha)) {
      throw new Error("invalid pr/head.sha");
    }

    const clean = securityPass && qualityPass && findings.length === 0;
    const octokit = await ctx.host.github.getOctokit();
    const body = reviewBody({
      securityPass,
      qualityPass,
      findings,
      summary,
      clean,
    });

    const response = await octokit.rest.pulls.createReview({
      owner: ref.owner,
      repo: ref.repo,
      pull_number: ref.number,
      ...(headSha ? { commit_id: headSha } : {}),
      body,
      event: "COMMENT",
    });

    return {
      posted: true,
      clean,
      pr: `${ref.owner}/${ref.repo}#${ref.number}`,
      url: response.data.html_url,
    };
  },
});

function flatten(value: string): string {
  return value.replace(/\s+/g, " ").trim();
}

function reviewBody(args: {
  securityPass: boolean;
  qualityPass: boolean;
  findings: Finding[];
  summary: string;
  clean: boolean;
}): string {
  const lines = [
    "## engloop review",
    "",
    `**Verdict:** ${args.clean ? "CLEAN" : "FINDINGS"}`,
    `- security gate: ${args.securityPass ? "pass" : "fail"}`,
    `- quality gate: ${args.qualityPass ? "pass" : "fail"}`,
    "",
    flatten(args.summary),
  ];
  if (args.findings.length > 0) {
    lines.push("", "### Findings");
    for (const item of args.findings) {
      const loc = item.line
        ? `\`${flatten(item.file)}:${item.line}\``
        : `\`${flatten(item.file)}\``;
      lines.push(
        `- **${item.kind}/${item.severity}** ${loc} — ${flatten(item.title)}`,
      );
      lines.push(`  ${flatten(item.detail)}`);
    }
  }
  return lines.join("\n");
}
