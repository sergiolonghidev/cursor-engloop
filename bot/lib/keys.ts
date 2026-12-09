/** Session-scoped kv key for engloop run state. */
export function engloopKey(sessionId: string): string {
  return `engloop:${sessionId}:state`;
}

export type GateName = "security" | "quality";
export type GateStatus = "pass" | "fail" | "pending";

export type GateRecord = {
  status: GateStatus;
  summary: string;
  at: string;
};

export type EngloopState = {
  playbook: string | null;
  goal: string | null;
  startedAt: string | null;
  updatedAt: string;
  gates: Record<GateName, GateRecord>;
  notes: string[];
};

export function emptyState(now: string): EngloopState {
  return {
    playbook: null,
    goal: null,
    startedAt: null,
    updatedAt: now,
    gates: {
      security: { status: "pending", summary: "", at: now },
      quality: { status: "pending", summary: "", at: now },
    },
    notes: [],
  };
}

export function isEngloopState(value: unknown): value is EngloopState {
  if (value === null || typeof value !== "object") return false;
  const v = value as Record<string, unknown>;
  return typeof v.updatedAt === "string" && typeof v.gates === "object" && v.gates !== null;
}
