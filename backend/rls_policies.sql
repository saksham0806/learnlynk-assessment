-- LearnLynk Tech Test - Task 2: RLS Policies on leads

alter table public.leads enable row level security;

-- Example helper: assume JWT has tenant_id, user_id, role.
-- You can use: current_setting('request.jwt.claims', true)::jsonb

-- TODO: write a policy so:
-- - counselors see leads where they are owner_id OR in one of their teams
-- - admins can see all leads of their tenant


-- Example skeleton for SELECT (replace with your own logic):

create policy "leads_select_policy"
on public.leads
for select
using (
  tenant_id = (auth.jwt() ->> 'tenant_id')::uuid
  and (
    (auth.jwt() ->> 'role' = 'admin')
    or (
      (auth.jwt() ->> 'role' = 'counselor')
      and (
        owner_id = auth.uid()
        or exists (
          select 1 from user_teams ut
          join user_teams owner_teams on ut.team_id = owner_teams.team_id
          where ut.user_id = auth.uid()
          and owner_teams.user_id = leads.owner_id
        )
      )
    )
  )
);

-- TODO: add INSERT policy that:
-- - allows counselors/admins to insert leads for their tenant
-- - ensures tenant_id is correctly set/validated

create policy "leads_insert_policy"
on public.leads
for insert
with check (
  tenant_id = (auth.jwt() ->> 'tenant_id')::uuid
  and (auth.jwt() ->> 'role' in ('admin', 'counselor'))
);