import { defineAgent } from "@grok/agent-sdk";

export default defineAgent({
  description:
    "Security gate on a diff or PR. Finds exploitable issues in added/modified code only. Use before record_gate security.",
  model: {
    id: "claude-opus-5-5",
    params: [{ id: "reasoning_effort", value: "high" }],
  },
});
