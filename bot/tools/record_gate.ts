import { defineTool } from "@grok/agent-sdk/tools";
import { z } from "zod";
import {
  emptyState,
  engloopKey,
  isEngloopState,
  type EngloopState,
  type GateName,
} from "../lib/keys.js";

export default defineTool({
  description:
    "Record a security or quality gate result for this engloop session. Call after the matching subagent finishes. Both gates must pass before open-pr.",
  effect: "idempotent",
  inputSchema: z.object({
    gate: z.enum(["security", "quality"]),
    status: z.enum(["pass", "fail"]),
    summary: z
      .string()
      .min(1)
      .max(400)
      .describe("One-line reason: what was checked and the outcome."),
    playbook: z
      .string()
      .max(64)
      .optional()
      .describe("Optional playbook id to store on the run state."),
    goal: z
      .string()
      .max(500)
      .optional()
      .describe("Optional goal restatement to store on the run state."),
  }),
  async execute({ gate, status, summary, playbook, goal }, ctx) {
    const now = new Date().toISOString();
    const key = engloopKey(ctx.session.id);
    const prior = await ctx.host.kv.get(key);
    const state: EngloopState = isEngloopState(prior)
      ? prior
      : emptyState(now);

    if (!state.startedAt) {
      state.startedAt = now;
    }
    state.updatedAt = now;
    if (playbook) state.playbook = playbook;
    if (goal) state.goal = goal;

    const name = gate as GateName;
    state.gates[name] = { status, summary, at: now };

    await ctx.host.kv.put(key, state);

    const blocked =
      state.gates.security.status !== "pass" ||
      state.gates.quality.status !== "pass";

    return {
      recorded: true,
      gate: name,
      status,
      blocked,
      gates: state.gates,
      playbook: state.playbook,
    };
  },
});
