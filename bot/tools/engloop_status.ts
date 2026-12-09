import { defineTool } from "@grok/agent-sdk/tools";
import { z } from "zod";
import {
  emptyState,
  engloopKey,
  isEngloopState,
  type EngloopState,
} from "../lib/keys.js";

export default defineTool({
  description:
    "Read engloop run state for this session: playbook, goal, and security/quality gates. Call before opening a PR. readyToOpenPr is true only when both gates pass.",
  effect: "read",
  inputSchema: z.object({
    playbook: z
      .string()
      .max(64)
      .optional()
      .describe("Optional: set or update the active playbook id."),
    goal: z
      .string()
      .max(500)
      .optional()
      .describe("Optional: set or update the restated goal."),
    note: z
      .string()
      .max(300)
      .optional()
      .describe("Optional short progress note to append."),
  }),
  async execute({ playbook, goal, note }, ctx) {
    const now = new Date().toISOString();
    const key = engloopKey(ctx.session.id);
    const prior = await ctx.host.kv.get(key);
    let state: EngloopState = isEngloopState(prior)
      ? prior
      : emptyState(now);

    let wrote = false;
    if (playbook || goal || note) {
      if (!state.startedAt) state.startedAt = now;
      state.updatedAt = now;
      if (playbook) state.playbook = playbook;
      if (goal) state.goal = goal;
      if (note) {
        state.notes = [...state.notes.slice(-19), note];
      }
      await ctx.host.kv.put(key, state);
      wrote = true;
    }

    const readyToOpenPr =
      state.gates.security.status === "pass" &&
      state.gates.quality.status === "pass";

    return {
      wrote,
      readyToOpenPr,
      playbook: state.playbook,
      goal: state.goal,
      startedAt: state.startedAt,
      updatedAt: state.updatedAt,
      gates: state.gates,
      notes: state.notes,
    };
  },
});
