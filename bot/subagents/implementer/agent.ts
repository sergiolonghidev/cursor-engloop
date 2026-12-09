import { defineAgent } from "@grok/agent-sdk";

export default defineAgent({
  description:
    "Implements a locked scope with the smallest complete diff. Use after the orchestrator and explorer have defined paths, data shape, and success checks.",
  model: {
    id: "grok-4.7",
    params: [
      { id: "reasoning_effort", value: "medium" },
      { id: "fast", value: "true" },
    ],
  },
});
