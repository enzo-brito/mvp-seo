-- =============================================================================
-- LocalSEO Action MVP — Schema inicial
-- Multi-tenant: workspace único por conta pagante; PMEs = locations no workspace
-- =============================================================================

-- ---------------------------------------------------------------------------
-- Enums
-- ---------------------------------------------------------------------------

CREATE TYPE public.workspace_plan AS ENUM ('starter', 'pro', 'agency');

CREATE TYPE public.workspace_role AS ENUM ('owner', 'member');

CREATE TYPE public.location_status AS ENUM (
  'pending_setup',
  'active',
  'disconnected'
);

CREATE TYPE public.action_priority AS ENUM ('CRITICAL', 'WARNING', 'INFO');

CREATE TYPE public.action_status AS ENUM ('PENDING', 'RESOLVED');

-- ---------------------------------------------------------------------------
-- Tabelas
-- ---------------------------------------------------------------------------

CREATE TABLE public.workspaces (
  id         UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  name       TEXT NOT NULL,
  plan       public.workspace_plan NOT NULL DEFAULT 'starter',
  created_at TIMESTAMPTZ NOT NULL DEFAULT now()
);

COMMENT ON TABLE public.workspaces IS
  'Conta pagante (Agência ou PME solo). PMEs gerenciadas são locations, não workspaces.';

CREATE TABLE public.workspace_users (
  workspace_id UUID NOT NULL REFERENCES public.workspaces (id) ON DELETE CASCADE,
  user_id      UUID NOT NULL REFERENCES auth.users (id) ON DELETE CASCADE,
  role         public.workspace_role NOT NULL DEFAULT 'member',
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now(),
  PRIMARY KEY (workspace_id, user_id)
);

CREATE INDEX idx_workspace_users_user_id
  ON public.workspace_users (user_id);

CREATE TABLE public.locations (
  id           UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  workspace_id UUID NOT NULL REFERENCES public.workspaces (id) ON DELETE CASCADE,
  gbp_name     TEXT NOT NULL,
  address      TEXT,
  status       public.location_status NOT NULL DEFAULT 'pending_setup',
  health_score INTEGER NOT NULL DEFAULT 100
    CHECK (health_score >= 0 AND health_score <= 100),
  created_at   TIMESTAMPTZ NOT NULL DEFAULT now()
);

CREATE INDEX idx_locations_workspace_id
  ON public.locations (workspace_id);

CREATE TABLE public.actions (
  id          UUID PRIMARY KEY DEFAULT gen_random_uuid(),
  location_id UUID NOT NULL REFERENCES public.locations (id) ON DELETE CASCADE,
  priority    public.action_priority NOT NULL,
  title       TEXT NOT NULL,
  description TEXT,
  status      public.action_status NOT NULL DEFAULT 'PENDING',
  created_at  TIMESTAMPTZ NOT NULL DEFAULT now(),
  resolved_at TIMESTAMPTZ
);

CREATE INDEX idx_actions_location_id
  ON public.actions (location_id);

CREATE INDEX idx_actions_location_status
  ON public.actions (location_id, status);

CREATE INDEX idx_actions_pending_sort
  ON public.actions (location_id, status, priority, created_at)
  WHERE status = 'PENDING';

-- ---------------------------------------------------------------------------
-- Helpers de plano e membership (SECURITY DEFINER para uso em RLS)
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.get_plan_location_limit(p_plan public.workspace_plan)
RETURNS INTEGER
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT CASE p_plan
    WHEN 'starter' THEN 1
    WHEN 'pro'     THEN 5
    WHEN 'agency'  THEN 25
  END;
$$;

CREATE OR REPLACE FUNCTION public.get_plan_user_limit(p_plan public.workspace_plan)
RETURNS INTEGER
LANGUAGE sql
IMMUTABLE
AS $$
  SELECT CASE p_plan
    WHEN 'starter' THEN 1
    WHEN 'pro'     THEN 3
    WHEN 'agency'  THEN NULL  -- ilimitado
  END;
$$;

CREATE OR REPLACE FUNCTION public.is_workspace_member(p_workspace_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.workspace_users wu
    WHERE wu.workspace_id = p_workspace_id
      AND wu.user_id = auth.uid()
  );
$$;

CREATE OR REPLACE FUNCTION public.is_workspace_owner(p_workspace_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.workspace_users wu
    WHERE wu.workspace_id = p_workspace_id
      AND wu.user_id = auth.uid()
      AND wu.role = 'owner'
  );
$$;

CREATE OR REPLACE FUNCTION public.action_belongs_to_member_workspace(p_location_id UUID)
RETURNS BOOLEAN
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = public
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.locations l
    WHERE l.id = p_location_id
      AND public.is_workspace_member(l.workspace_id)
  );
$$;

-- Score: 100 − (15 × CRITICAL) − (5 × WARNING) — INFO não penaliza no MVP
CREATE OR REPLACE FUNCTION public.calculate_health_score(p_location_id UUID)
RETURNS INTEGER
LANGUAGE sql
STABLE
AS $$
  SELECT GREATEST(
    0,
    100
      - COALESCE((
          SELECT COUNT(*)::INTEGER * 15
          FROM public.actions a
          WHERE a.location_id = p_location_id
            AND a.status = 'PENDING'
            AND a.priority = 'CRITICAL'
        ), 0)
      - COALESCE((
          SELECT COUNT(*)::INTEGER * 5
          FROM public.actions a
          WHERE a.location_id = p_location_id
            AND a.status = 'PENDING'
            AND a.priority = 'WARNING'
        ), 0)
  );
$$;

-- ---------------------------------------------------------------------------
-- Triggers: limites de plano, resolved_at, health_score
-- ---------------------------------------------------------------------------

CREATE OR REPLACE FUNCTION public.enforce_location_plan_limit()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_plan          public.workspace_plan;
  v_current_count INTEGER;
  v_limit         INTEGER;
BEGIN
  SELECT w.plan INTO v_plan
  FROM public.workspaces w
  WHERE w.id = NEW.workspace_id;

  v_limit := public.get_plan_location_limit(v_plan);

  SELECT COUNT(*)::INTEGER INTO v_current_count
  FROM public.locations l
  WHERE l.workspace_id = NEW.workspace_id;

  IF v_current_count >= v_limit THEN
    RAISE EXCEPTION 'LOCATION_PLAN_LIMIT_REACHED'
      USING HINT = 'Upgrade para Pro ou Agency para adicionar mais localizações.';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_enforce_location_plan_limit
  BEFORE INSERT ON public.locations
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_location_plan_limit();

CREATE OR REPLACE FUNCTION public.enforce_workspace_user_plan_limit()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_plan          public.workspace_plan;
  v_current_count INTEGER;
  v_limit         INTEGER;
BEGIN
  SELECT w.plan INTO v_plan
  FROM public.workspaces w
  WHERE w.id = NEW.workspace_id;

  v_limit := public.get_plan_user_limit(v_plan);

  IF v_limit IS NULL THEN
    RETURN NEW;
  END IF;

  SELECT COUNT(*)::INTEGER INTO v_current_count
  FROM public.workspace_users wu
  WHERE wu.workspace_id = NEW.workspace_id;

  IF v_current_count >= v_limit THEN
    RAISE EXCEPTION 'USER_PLAN_LIMIT_REACHED'
      USING HINT = 'Upgrade para Pro ou Agency para convidar mais usuários.';
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_enforce_workspace_user_plan_limit
  BEFORE INSERT ON public.workspace_users
  FOR EACH ROW
  EXECUTE FUNCTION public.enforce_workspace_user_plan_limit();

CREATE OR REPLACE FUNCTION public.set_action_resolved_at()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
BEGIN
  IF NEW.status = 'RESOLVED' AND OLD.status IS DISTINCT FROM 'RESOLVED' THEN
    NEW.resolved_at := now();
  ELSIF NEW.status = 'PENDING' AND OLD.status = 'RESOLVED' THEN
    NEW.resolved_at := NULL;
  END IF;

  RETURN NEW;
END;
$$;

CREATE TRIGGER trg_set_action_resolved_at
  BEFORE UPDATE OF status ON public.actions
  FOR EACH ROW
  EXECUTE FUNCTION public.set_action_resolved_at();

CREATE OR REPLACE FUNCTION public.sync_location_health_score()
RETURNS TRIGGER
LANGUAGE plpgsql
AS $$
DECLARE
  v_location_id UUID;
BEGIN
  v_location_id := COALESCE(NEW.location_id, OLD.location_id);

  UPDATE public.locations
  SET health_score = public.calculate_health_score(v_location_id)
  WHERE id = v_location_id;

  RETURN COALESCE(NEW, OLD);
END;
$$;

CREATE TRIGGER trg_sync_health_score_on_action_change
  AFTER INSERT OR UPDATE OR DELETE ON public.actions
  FOR EACH ROW
  EXECUTE FUNCTION public.sync_location_health_score();

-- ---------------------------------------------------------------------------
-- Row Level Security
-- ---------------------------------------------------------------------------

ALTER TABLE public.workspaces      ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.workspace_users ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.locations       ENABLE ROW LEVEL SECURITY;
ALTER TABLE public.actions         ENABLE ROW LEVEL SECURITY;

-- workspaces ----------------------------------------------------------------

CREATE POLICY workspaces_select_member
  ON public.workspaces
  FOR SELECT
  TO authenticated
  USING (public.is_workspace_member(id));

CREATE POLICY workspaces_insert_authenticated
  ON public.workspaces
  FOR INSERT
  TO authenticated
  WITH CHECK (auth.uid() IS NOT NULL);

CREATE POLICY workspaces_update_owner
  ON public.workspaces
  FOR UPDATE
  TO authenticated
  USING (public.is_workspace_owner(id))
  WITH CHECK (public.is_workspace_owner(id));

CREATE POLICY workspaces_delete_owner
  ON public.workspaces
  FOR DELETE
  TO authenticated
  USING (public.is_workspace_owner(id));

-- workspace_users -----------------------------------------------------------

CREATE POLICY workspace_users_select_member
  ON public.workspace_users
  FOR SELECT
  TO authenticated
  USING (public.is_workspace_member(workspace_id));

-- Signup: primeiro owner ao criar workspace (ainda sem membros)
CREATE POLICY workspace_users_insert_owner_bootstrap
  ON public.workspace_users
  FOR INSERT
  TO authenticated
  WITH CHECK (
    user_id = auth.uid()
    AND role = 'owner'
    AND NOT EXISTS (
      SELECT 1
      FROM public.workspace_users existing
      WHERE existing.workspace_id = workspace_users.workspace_id
    )
  );

-- Convites: owner adiciona membros
CREATE POLICY workspace_users_insert_owner_invite
  ON public.workspace_users
  FOR INSERT
  TO authenticated
  WITH CHECK (
    public.is_workspace_owner(workspace_id)
    AND role = 'member'
  );

CREATE POLICY workspace_users_update_owner
  ON public.workspace_users
  FOR UPDATE
  TO authenticated
  USING (public.is_workspace_owner(workspace_id))
  WITH CHECK (public.is_workspace_owner(workspace_id));

CREATE POLICY workspace_users_delete_owner_or_self
  ON public.workspace_users
  FOR DELETE
  TO authenticated
  USING (
    public.is_workspace_owner(workspace_id)
    OR user_id = auth.uid()
  );

-- locations -----------------------------------------------------------------

CREATE POLICY locations_select_member
  ON public.locations
  FOR SELECT
  TO authenticated
  USING (public.is_workspace_member(workspace_id));

CREATE POLICY locations_insert_owner
  ON public.locations
  FOR INSERT
  TO authenticated
  WITH CHECK (public.is_workspace_owner(workspace_id));

CREATE POLICY locations_update_owner
  ON public.locations
  FOR UPDATE
  TO authenticated
  USING (public.is_workspace_owner(workspace_id))
  WITH CHECK (public.is_workspace_owner(workspace_id));

CREATE POLICY locations_delete_owner
  ON public.locations
  FOR DELETE
  TO authenticated
  USING (public.is_workspace_owner(workspace_id));

-- actions -------------------------------------------------------------------
-- MVP: actions criadas via seed/service role; usuários leem e resolvem.

CREATE POLICY actions_select_member
  ON public.actions
  FOR SELECT
  TO authenticated
  USING (public.action_belongs_to_member_workspace(location_id));

CREATE POLICY actions_update_member
  ON public.actions
  FOR UPDATE
  TO authenticated
  USING (public.action_belongs_to_member_workspace(location_id))
  WITH CHECK (public.action_belongs_to_member_workspace(location_id));
