import { defineEval } from "@grok/agent-sdk/evals";

export default defineEval({
  tags: ["smoke"],
  description: "record_gate stores a security pass for the session.",
  async test(t) {
    await t.send(
      'Call record_gate with gate "security", status "pass", and summary "smoke clean". Do not do anything else.',
    );
    t.succeeded();
    t.calledTool("record_gate");
  },
});
