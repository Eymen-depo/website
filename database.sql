create table if not exists participants (
  id uuid primary key default gen_random_uuid(),
  name text unique not null,
  pin_hash text,
  registered boolean not null default false,
  created_at timestamptz not null default now()
);

create table if not exists exclusions (
  participant_id uuid not null references participants(id) on delete cascade,
  excluded_id uuid not null references participants(id) on delete cascade,
  primary key (participant_id, excluded_id),
  check (participant_id <> excluded_id)
);

create table if not exists app_settings (
  id integer primary key default 1 check (id = 1),
  max_exclusions integer not null default 3,
  draw_published boolean not null default false,
  active_draw_id uuid,
  updated_at timestamptz not null default now()
);
insert into app_settings (id) values (1) on conflict (id) do nothing;

create table if not exists draws (
  id uuid primary key default gen_random_uuid(),
  created_at timestamptz not null default now(),
  created_by text not null default 'admin',
  status text not null check (status in ('draft','published','cancelled'))
);

create table if not exists assignments (
  draw_id uuid not null references draws(id) on delete cascade,
  giver_id uuid not null references participants(id),
  receiver_id uuid not null references participants(id),
  primary key (draw_id, giver_id),
  unique (draw_id, receiver_id),
  check (giver_id <> receiver_id)
);

create table if not exists audit_logs (
  id bigint generated always as identity primary key,
  created_at timestamptz not null default now(),
  action text not null,
  details jsonb not null default '{}'::jsonb
);

-- Keep tables private: the browser must never use the service-role key.
alter table participants enable row level security;
alter table exclusions enable row level security;
alter table app_settings enable row level security;
alter table draws enable row level security;
alter table assignments enable row level security;
alter table audit_logs enable row level security;
