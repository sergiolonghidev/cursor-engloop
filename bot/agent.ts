import { defineAgent } from "@grok/agent-sdk";

/**
 * Orchestrator: Opus for routing / judgment. Subagents are task-fit
 * (Sonnet implement, Opus security, Gemini quality, Composer explore).
 * Fallbacks cover catalog refusal / capacity without stranding a turn.
 */
export default defineAgent({
  name: "engloop",
  description:
    "Autonomous software engineering loop. Starts with /engloop, routes a playbook, delegates, runs security and quality gates, then opens or reviews a PR.",
  model: {
    id: "claude-opus-5-5",
    params: [{ id: "reasoning_effort", value: "high" }],
  },
  fallbacks: [
    {
      id: "grok-4.7",
      params: [
        { id: "reasoning_effort", value: "high" },
        { id: "fast", value: "true" },
      ],
    },
    "composer-2.5",
  ],
});
