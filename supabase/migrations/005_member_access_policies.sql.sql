-- Check whether the current user can manage members.
CREATE OR REPLACE FUNCTION public.can_manage_members()
RETURNS boolean
LANGUAGE sql
STABLE
SECURITY DEFINER
SET search_path = ''
AS $$
  SELECT EXISTS (
    SELECT 1
    FROM public.profiles p
    JOIN public.user_roles ur
      ON ur.user_id = p.id
    WHERE p.id = (SELECT auth.uid())
      AND p.is_active = true
      AND ur.role IN ('super_admin', 'youth_admin')
  );
$$;

-- MEMBERS: remove existing policies if present.
DROP POLICY IF EXISTS "Admins can view members"
ON public.members;

DROP POLICY IF EXISTS "Admins can create members"
ON public.members;

DROP POLICY IF EXISTS "Admins can update members"
ON public.members;

DROP POLICY IF EXISTS "Admins can delete members"
ON public.members;

-- MEMBERS: SELECT.
CREATE POLICY "Admins can view members"
ON public.members
FOR SELECT
TO authenticated
USING (public.can_manage_members());

-- MEMBERS: INSERT.
CREATE POLICY "Admins can create members"
ON public.members
FOR INSERT
TO authenticated
WITH CHECK (public.can_manage_members());

-- MEMBERS: UPDATE.
CREATE POLICY "Admins can update members"
ON public.members
FOR UPDATE
TO authenticated
USING (public.can_manage_members())
WITH CHECK (public.can_manage_members());

-- MEMBERS: DELETE.
CREATE POLICY "Admins can delete members"
ON public.members
FOR DELETE
TO authenticated
USING (public.can_manage_members());


-- MEMBER_MINISTRIES: remove existing policies if present.
DROP POLICY IF EXISTS "Admins can view member ministry assignments"
ON public.member_ministries;

DROP POLICY IF EXISTS "Admins can create member ministry assignments"
ON public.member_ministries;

DROP POLICY IF EXISTS "Admins can update member ministry assignments"
ON public.member_ministries;

DROP POLICY IF EXISTS "Admins can delete member ministry assignments"
ON public.member_ministries;

-- MEMBER_MINISTRIES: SELECT.
CREATE POLICY "Admins can view member ministry assignments"
ON public.member_ministries
FOR SELECT
TO authenticated
USING (public.can_manage_members());

-- MEMBER_MINISTRIES: INSERT.
CREATE POLICY "Admins can create member ministry assignments"
ON public.member_ministries
FOR INSERT
TO authenticated
WITH CHECK (public.can_manage_members());

-- MEMBER_MINISTRIES: UPDATE.
CREATE POLICY "Admins can update member ministry assignments"
ON public.member_ministries
FOR UPDATE
TO authenticated
USING (public.can_manage_members())
WITH CHECK (public.can_manage_members());

-- MEMBER_MINISTRIES: DELETE.
CREATE POLICY "Admins can delete member ministry assignments"
ON public.member_ministries
FOR DELETE
TO authenticated
USING (public.can_manage_members());