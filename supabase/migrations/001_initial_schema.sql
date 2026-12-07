
-- =====================================================
-- SAN SEBASTIAN PARISH YOUTH MINISTRY
-- DIGITAL ATTENDANCE SYSTEM
-- Initial Database Schema
-- =====================================================

create extension if not exists pgcrypto;

-- =====================================================
-- 1. PROFILES
-- Application accounts linked to Supabase Auth
-- =====================================================

create table public.profiles (
    id uuid primary key references auth.users(id) on delete cascade,
    full_name text not null,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- =====================================================
-- 2. USER ROLES
-- Global application permissions
-- =====================================================

create table public.user_roles (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles(id) on delete cascade,
    role text not null check (
        role in ('super_admin', 'youth_admin')
    ),
    created_at timestamptz not null default now(),
    unique (user_id, role)
);

-- =====================================================
-- 3. MINISTRIES
-- =====================================================

create table public.ministries (
    id uuid primary key default gen_random_uuid(),
    name text not null unique,
    description text,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

-- =====================================================
-- 4. MEMBERS
-- Registered Youth Ministry members
-- =====================================================

create table public.members (
    id uuid primary key default gen_random_uuid(),
    member_code text not null unique,
    user_id uuid unique references public.profiles(id) on delete set null,
    first_name text not null,
    last_name text not null,
    email text,
    contact_number text,
    qr_token_hash text unique,
    is_active boolean not null default true,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now()
);

create index members_name_idx
on public.members (last_name, first_name);

-- =====================================================
-- 5. MEMBER MINISTRIES
-- Many-to-many member/ministry relationship
-- =====================================================

create table public.member_ministries (
    member_id uuid not null references public.members(id) on delete cascade,
    ministry_id uuid not null references public.ministries(id) on delete cascade,
    joined_at timestamptz not null default now(),

    primary key (member_id, ministry_id)
);

create index member_ministries_ministry_idx
on public.member_ministries (ministry_id);

-- =====================================================
-- 6. MINISTRY OFFICERS
-- Officers assigned to specific ministries
-- =====================================================

create table public.ministry_officers (
    id uuid primary key default gen_random_uuid(),
    user_id uuid not null references public.profiles(id) on delete cascade,
    ministry_id uuid not null references public.ministries(id) on delete cascade,
    role text not null check (
        role in ('ministry_officer', 'attendance_officer')
    ),
    created_at timestamptz not null default now(),

    unique (user_id, ministry_id, role)
);

create index ministry_officers_ministry_idx
on public.ministry_officers (ministry_id);

-- =====================================================
-- 7. EVENTS
-- =====================================================

create table public.events (
    id uuid primary key default gen_random_uuid(),
    title text not null,
    description text,
    venue text,
    starts_at timestamptz not null,
    ends_at timestamptz not null,
    status text not null default 'draft' check (
        status in ('draft', 'published', 'ongoing', 'completed', 'cancelled')
    ),
    created_by uuid references public.profiles(id) on delete set null,
    created_at timestamptz not null default now(),
    updated_at timestamptz not null default now(),

    constraint valid_event_dates check (ends_at > starts_at)
);

create index events_starts_at_idx
on public.events (starts_at);

-- =====================================================
-- 8. EVENT MINISTRIES
-- Determines which ministries are included in an event
-- No rows means parish-wide Youth Ministry event
-- =====================================================

create table public.event_ministries (
    event_id uuid not null references public.events(id) on delete cascade,
    ministry_id uuid not null references public.ministries(id) on delete restrict,

    primary key (event_id, ministry_id)
);

-- =====================================================
-- 9. ATTENDANCE SESSIONS
-- Active QR attendance sessions
-- Store only the hash of dynamic QR tokens
-- =====================================================

create table public.attendance_sessions (
    id uuid primary key default gen_random_uuid(),
    event_id uuid not null references public.events(id) on delete cascade,
    mode text not null check (
        mode in ('event_qr', 'officer_scan')
    ),
    token_hash text,
    token_expires_at timestamptz,
    starts_at timestamptz not null default now(),
    ends_at timestamptz,
    is_active boolean not null default true,
    created_by uuid references public.profiles(id) on delete set null,
    created_at timestamptz not null default now(),

    constraint valid_session_dates check (
        ends_at is null or ends_at > starts_at
    ),

    constraint valid_session_token check (
        mode <> 'event_qr'
        or token_hash is not null
    )
);

create index attendance_sessions_event_idx
on public.attendance_sessions (event_id);

-- =====================================================
-- 10. ATTENDANCE
-- Actual attendance records
-- =====================================================

create table public.attendance (
    id uuid primary key default gen_random_uuid(),
    event_id uuid not null references public.events(id) on delete restrict,
    member_id uuid not null references public.members(id) on delete restrict,
    session_id uuid references public.attendance_sessions(id) on delete set null,

    check_in_method text not null check (
        check_in_method in (
            'member_qr',
            'event_qr',
            'officer_scan',
            'manual'
        )
    ),

    status text not null default 'present' check (
        status in ('present', 'late', 'excused')
    ),

    checked_in_at timestamptz not null default now(),

    recorded_by uuid references public.profiles(id) on delete set null,
    verified_by uuid references public.profiles(id) on delete set null,

    created_at timestamptz not null default now(),

    -- A member can only have one attendance record per event
    constraint unique_member_event unique (member_id, event_id)
);

create index attendance_event_idx
on public.attendance (event_id);

create index attendance_member_idx
on public.attendance (member_id);

create index attendance_checked_in_idx
on public.attendance (checked_in_at);

-- =====================================================
-- 11. AUDIT LOGS
-- Records administrative changes
-- =====================================================

create table public.audit_logs (
    id uuid primary key default gen_random_uuid(),
    actor_id uuid references public.profiles(id) on delete set null,
    action text not null,
    entity_type text not null,
    entity_id uuid,
    old_values jsonb,
    new_values jsonb,
    created_at timestamptz not null default now()
);

create index audit_logs_created_at_idx
on public.audit_logs (created_at desc);

-- =====================================================
-- 12. UPDATED_AT TRIGGER
-- =====================================================

create or replace function public.set_updated_at()
returns trigger
language plpgsql
as $$
begin
    new.updated_at = now();
    return new;
end;
$$;

create trigger profiles_updated_at
before update on public.profiles
for each row execute function public.set_updated_at();

create trigger members_updated_at
before update on public.members
for each row execute function public.set_updated_at();

create trigger ministries_updated_at
before update on public.ministries
for each row execute function public.set_updated_at();

create trigger events_updated_at
before update on public.events
for each row execute function public.set_updated_at();

-- =====================================================
-- 13. ENABLE ROW LEVEL SECURITY
-- No client access until policies are configured
-- =====================================================

alter table public.profiles enable row level security;
alter table public.user_roles enable row level security;
alter table public.members enable row level security;
alter table public.ministries enable row level security;
alter table public.member_ministries enable row level security;
alter table public.ministry_officers enable row level security;
alter table public.events enable row level security;
alter table public.event_ministries enable row level security;
alter table public.attendance_sessions enable row level security;
alter table public.attendance enable row level security;
alter table public.audit_logs enable row level security;

-- =====================================================
-- END OF INITIAL SCHEMA
-- =====================================================
