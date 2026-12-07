
-- =====================================================
-- SAN SEBASTIAN PARISH
-- Initial Ministry Records
-- =====================================================

insert into public.ministries (name, description)
values
(
    'Ministry of Altar Servers',
    'Responsible for assisting in liturgical celebrations and altar services.'
),
(
    'Social Communication Ministry',
    'Responsible for parish communications and media services.'
),
(
    'Collectors and Ushers Ministry',
    'Responsible for collections, welcoming, and assisting parishioners.'
),
(
    'Music Ministry',
    'Responsible for music and singing during liturgical celebrations.'
)
on conflict (name) do nothing;

-- Verify registered ministries
select
    id,
    name,
    is_active,
    created_at
from public.ministries
order by name;
