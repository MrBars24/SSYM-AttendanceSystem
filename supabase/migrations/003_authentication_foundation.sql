
-- =====================================================
-- MIGRATION 003
-- AUTHENTICATION FOUNDATION
-- =====================================================

-- 1. Automatically create a profile whenever a new
-- Supabase Auth user is created.

create or replace function public.handle_new_user()
returns trigger
language plpgsql
security definer
set search_path = ''
as $$
begin
    insert into public.profiles (
        id,
        full_name
    )
    values (
        new.id,
        coalesce(
            nullif(trim(new.raw_user_meta_data ->> 'full_name'), ''),
            split_part(new.email, '@', 1)
        )
    );

    return new;
end;
$$;

drop trigger if exists on_auth_user_created on auth.users;

create trigger on_auth_user_created
after insert on auth.users
for each row
execute function public.handle_new_user();


-- 2. Enable RLS policies for authenticated users.

create policy "Users can view their own profile"
on public.profiles
for select
to authenticated
using (id = (select auth.uid()));


create policy "Users can view their own global roles"
on public.user_roles
for select
to authenticated
using (user_id = (select auth.uid()));


create policy "Users can view their own ministry assignments"
on public.ministry_officers
for select
to authenticated
using (user_id = (select auth.uid()));


-- 3. No client-side INSERT, UPDATE, or DELETE
-- policies are granted for these administrative tables.
-- Administrative writes will be handled by trusted
-- server-side operations in a future migration.


-- 4. Verify trigger exists.

select
    trigger_name,
    event_object_table,
    action_timing,
    event_manipulation
from information_schema.triggers
where trigger_name = 'on_auth_user_created';

-- =====================================================
-- END MIGRATION 003
-- =====================================================
