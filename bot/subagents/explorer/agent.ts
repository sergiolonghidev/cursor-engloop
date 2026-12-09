import { defineAgent } from "@grok/agent-sdk";

export default defineAgent({
  description:
    "Read-only code explorer. Map subsystems, callers, and evidence before any edit. Use for investigation and pre-implement scoping.",
  model: "composer-2.5",
});
