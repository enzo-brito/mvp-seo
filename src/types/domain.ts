import type { Enums, Tables } from "@/types/database";

// ---------------------------------------------------------------------------
// Enums de domínio (aliases legíveis)
// ---------------------------------------------------------------------------

export type WorkspacePlan = Enums<"workspace_plan">;
export type WorkspaceRole = Enums<"workspace_role">;
export type LocationStatus = Enums<"location_status">;
export type ActionPriority = Enums<"action_priority">;
export type ActionStatus = Enums<"action_status">;

// ---------------------------------------------------------------------------
// Entidades
// ---------------------------------------------------------------------------

export type Workspace = Tables<"workspaces">;
export type WorkspaceUser = Tables<"workspace_users">;
export type Location = Tables<"locations">;
export type Action = Tables<"actions">;

// ---------------------------------------------------------------------------
// Limites de plano (espelha get_plan_* no Postgres)
// ---------------------------------------------------------------------------

export const PLAN_LOCATION_LIMITS: Record<WorkspacePlan, number> = {
  starter: 1,
  pro: 5,
  agency: 25,
};

export const PLAN_USER_LIMITS: Record<WorkspacePlan, number | null> = {
  starter: 1,
  pro: 3,
  agency: null,
};

// ---------------------------------------------------------------------------
// Labels PT-BR (UI)
// ---------------------------------------------------------------------------

export const WORKSPACE_PLAN_LABELS: Record<WorkspacePlan, string> = {
  starter: "Starter",
  pro: "Pro",
  agency: "Agency",
};

export const WORKSPACE_ROLE_LABELS: Record<WorkspaceRole, string> = {
  owner: "Proprietário",
  member: "Membro",
};

export const LOCATION_STATUS_LABELS: Record<LocationStatus, string> = {
  pending_setup: "Configuração pendente",
  active: "Ativo",
  disconnected: "Desconectado",
};

export const ACTION_PRIORITY_LABELS: Record<ActionPriority, string> = {
  CRITICAL: "Crítica",
  WARNING: "Atenção",
  INFO: "Informativa",
};

export const ACTION_STATUS_LABELS: Record<ActionStatus, string> = {
  PENDING: "Pendente",
  RESOLVED: "Resolvida",
};

// ---------------------------------------------------------------------------
// Ordenação do Action Engine
// ---------------------------------------------------------------------------

export const ACTION_PRIORITY_ORDER: Record<ActionPriority, number> = {
  CRITICAL: 0,
  WARNING: 1,
  INFO: 2,
};

export function sortActionsByPriority<T extends Pick<Action, "priority" | "created_at">>(
  actions: T[],
): T[] {
  return [...actions].sort((a, b) => {
    const priorityDiff =
      ACTION_PRIORITY_ORDER[a.priority] - ACTION_PRIORITY_ORDER[b.priority];

    if (priorityDiff !== 0) {
      return priorityDiff;
    }

    return new Date(a.created_at).getTime() - new Date(b.created_at).getTime();
  });
}

// ---------------------------------------------------------------------------
// Health score (espelha calculate_health_score no Postgres)
// ---------------------------------------------------------------------------

export function calculateHealthScore(actions: Pick<Action, "priority" | "status">[]): number {
  const pending = actions.filter((action) => action.status === "PENDING");

  const criticalCount = pending.filter((action) => action.priority === "CRITICAL").length;
  const warningCount = pending.filter((action) => action.priority === "WARNING").length;

  return Math.max(0, 100 - criticalCount * 15 - warningCount * 5);
}

export function getHealthScoreLabel(score: number): string {
  if (score >= 80) return "Saudável";
  if (score >= 50) return "Precisa de atenção";
  return "Crítico";
}

export function getHealthScoreTone(score: number): "success" | "warning" | "destructive" {
  if (score >= 80) return "success";
  if (score >= 50) return "warning";
  return "destructive";
}

// ---------------------------------------------------------------------------
// Composições úteis para o dashboard
// ---------------------------------------------------------------------------

export type WorkspaceWithRole = Workspace & {
  role: WorkspaceRole;
};

export type LocationWithActionCounts = Location & {
  pending_actions_count: number;
  critical_actions_count: number;
};

export type ActionWithLocation = Action & {
  location: Pick<Location, "id" | "gbp_name">;
};

export function canManageLocations(role: WorkspaceRole): boolean {
  return role === "owner";
}

export function canManageMembers(role: WorkspaceRole): boolean {
  return role === "owner";
}

export function canResolveActions(_role: WorkspaceRole): boolean {
  return true;
}

export function isAtLocationLimit(plan: WorkspacePlan, currentCount: number): boolean {
  return currentCount >= PLAN_LOCATION_LIMITS[plan];
}

export function isAtUserLimit(plan: WorkspacePlan, currentCount: number): boolean {
  const limit = PLAN_USER_LIMITS[plan];
  return limit !== null && currentCount >= limit;
}
