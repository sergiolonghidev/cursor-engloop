import { defineAgent } from "@grok/agent-sdk";

export default defineAgent({
  description:
    "Quality and deslop review on a diff: bugs, missing tests for risky logic, real load, and code to cut. Use before record_gate quality. Different vendor from the implementer to catch writer-blind spots.",
  model: "gemini-4-neon",
});
