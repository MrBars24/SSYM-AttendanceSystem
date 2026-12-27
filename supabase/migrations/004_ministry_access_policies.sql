-- Check whether the authenticated user has application access.
create or replace function public.has_app_access()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select
    exists (
      select 1
      from public.profiles p
      where p.id = (select auth.uid())
        and p.is_active = true
    )
    and (
      exists (
        select 1
        from public.user_roles ur
        where ur.user_id = (select auth.uid())
      )
      or
      exists (
        select 1
        from public.ministry_officers mo
        where mo.user_id = (select auth.uid())
      )
    );
$$;

-- Check whether the authenticated user can manage ministries.
create or replace function public.can_manage_ministries()
returns boolean
language sql
stable
security definer
set search_path = ''
as $$
  select exists (
    select 1
    from public.profiles p
    join public.user_roles ur on ur.user_id = p.id
    where p.id = (select auth.uid())
      and p.is_active = true
      and ur.role in ('super_admin', 'youth_admin')
  );
$$;

-- Allow authorized users to view ministries.
drop policy if exists "Authorized users can view ministries"
on public.ministries;

create policy "Authorized users can view ministries"
on public.ministries
for select
to authenticated
using (public.has_app_access());

-- Only administrators can create ministries.
drop policy if exists "Admins can create ministries"
on public.ministries;

create policy "Admins can create ministries"
on public.ministries
for insert
to authenticated
with check (public.can_manage_ministries());

-- Only administrators can update ministries.
drop policy if exists "Admins can update ministries"
on public.ministries;

create policy "Admins can update ministries"
on public.ministries
for update
to authenticated
using (public.can_manage_ministries())
with check (public.can_manage_ministries());

-- Only administrators can delete ministries.
drop policy if exists "Admins can delete ministries"
on public.ministries;

create policy "Admins can delete ministries"
on public.ministries
for delete
to authenticated
using (public.can_manage_ministries());