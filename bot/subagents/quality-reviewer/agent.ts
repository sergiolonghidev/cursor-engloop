import { defineAgent } from "@grok/agent-sdk";

export default defineAgent({
  description:
    "Quality and deslop review on a diff: bugs, missing tests for risky logic, real load, and code to cut. Use before record_gate quality.",
  model: {
    id: "grok-4.7",
    params: [
      { id: "reasoning_effort", value: "medium" },
      { id: "fast", value: "true" },
    ],
  },
});
