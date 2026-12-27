
-- ==========================================
-- MIGRATION 006: EVENT MANAGEMENT POLICIES
-- ==========================================

CREATE OR REPLACE FUNCTION public.can_manage_events()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles p
    JOIN public.user_roles ur ON ur.user_id = p.id
    WHERE p.id = (SELECT auth.uid())
      AND p.is_active = true
      AND ur.role IN ('super_admin', 'youth_admin')
  );
$$;

-- EVENTS ------------------------------------

DROP POLICY IF EXISTS "Authorized users can view events"
ON public.events;

CREATE POLICY "Authorized users can view events"
ON public.events
FOR SELECT
USING (public.has_app_access());

DROP POLICY IF EXISTS "Admins can create events"
ON public.events;

CREATE POLICY "Admins can create events"
ON public.events
FOR INSERT
WITH CHECK (public.can_manage_events());

DROP POLICY IF EXISTS "Admins can update events"
ON public.events;

CREATE POLICY "Admins can update events"
ON public.events
FOR UPDATE
USING (public.can_manage_events())
WITH CHECK (public.can_manage_events());

DROP POLICY IF EXISTS "Admins can delete events"
ON public.events;

CREATE POLICY "Admins can delete events"
ON public.events
FOR DELETE
USING (public.can_manage_events());

-- EVENT MINISTRIES --------------------------

DROP POLICY IF EXISTS "Authorized users can view event ministries"
ON public.event_ministries;

CREATE POLICY "Authorized users can view event ministries"
ON public.event_ministries
FOR SELECT
USING (public.has_app_access());

DROP POLICY IF EXISTS "Admins can assign event ministries"
ON public.event_ministries;

CREATE POLICY "Admins can assign event ministries"
ON public.event_ministries
FOR INSERT
WITH CHECK (public.can_manage_events());

DROP POLICY IF EXISTS "Admins can update event ministries"
ON public.event_ministries;

CREATE POLICY "Admins can update event ministries"
ON public.event_ministries
FOR UPDATE
USING (public.can_manage_events())
WITH CHECK (public.can_manage_events());

DROP POLICY IF EXISTS "Admins can remove event ministries"
ON public.event_ministries;

CREATE POLICY "Admins can remove event ministries"
ON public.event_ministries
FOR DELETE
USING (public.can_manage_events());
