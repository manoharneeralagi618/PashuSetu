-- PashuSetu initial schema

create extension if not exists postgis with schema extensions;

-- Types

create type user_role as enum ('farmer', 'veterinarian', 'lab', 'officer', 'admin');
create type species as enum ('cattle', 'buffalo', 'goat', 'sheep', 'other');
create type animal_sex as enum ('female', 'male');
create type risk_level as enum ('low', 'moderate', 'high', 'urgent');
create type case_status as enum (
  'submitted',     -- farmer sent the case
  'screened',      -- AI screening finished
  'vet_review',    -- farmer asked for vet review
  'lab_pending',   -- vet requested a lab test
  'confirmed',     -- lab or vet confirmed a disease
  'closed'         -- resolved or no further action
);
create type lab_status as enum ('requested', 'sample_collected', 'received', 'testing', 'completed', 'rejected');
create type lab_outcome as enum ('positive', 'negative', 'inconclusive');
create type alert_severity as enum ('info', 'warning', 'critical');

-- Reference data

create table diseases (
  code        text primary key,
  name_en     text not null,
  name_kn     text,
  name_hi     text,
  notifiable  boolean not null default false
);

create table symptoms (
  code        text primary key,
  name_en     text not null,
  name_kn     text,
  name_hi     text,
  category    text not null,
  is_red_flag boolean not null default false,
  sort_order  int not null default 0
);

-- People

create table profiles (
  id          uuid primary key references auth.users (id) on delete cascade,
  role        user_role not null default 'farmer',
  full_name   text not null default '',
  phone       text,
  language    text not null default 'en' check (language in ('en', 'kn', 'hi')),
  village     text,
  district    text,
  state       text,
  location    extensions.geography(point, 4326),
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);

-- Animals and health records

create table animals (
  id          uuid primary key default gen_random_uuid(),
  owner_id    uuid not null references profiles (id) on delete cascade,
  tag_number  text unique,
  name        text,
  species     species not null default 'cattle',
  breed       text,
  sex         animal_sex,
  birth_date  date,
  photo_path  text,
  notes       text,
  created_at  timestamptz not null default now(),
  updated_at  timestamptz not null default now()
);
create index animals_owner_idx on animals (owner_id);

create table vaccinations (
  id          uuid primary key default gen_random_uuid(),
  animal_id   uuid not null references animals (id) on delete cascade,
  vaccine     text not null,
  given_on    date not null,
  next_due    date,
  given_by    text,
  notes       text,
  created_at  timestamptz not null default now()
);
create index vaccinations_animal_idx on vaccinations (animal_id);

-- Screening cases

create table cases (
  id               uuid primary key default gen_random_uuid(),
  case_number      text unique not null default ('PS-' || to_char(now(), 'YYMMDD') || '-' || upper(substr(md5(random()::text), 1, 5))),
  animal_id        uuid not null references animals (id) on delete cascade,
  farmer_id        uuid not null references profiles (id) on delete cascade,
  assigned_vet_id  uuid references profiles (id) on delete set null,
  status           case_status not null default 'submitted',
  symptom_duration text,
  notes            text,
  voice_path       text,
  voice_transcript text,
  location         extensions.geography(point, 4326),
  risk_level       risk_level,
  risk_score       numeric(5, 2),
  confirmed_disease text references diseases (code),
  created_at       timestamptz not null default now(),
  updated_at       timestamptz not null default now()
);
create index cases_farmer_idx on cases (farmer_id);
create index cases_vet_idx on cases (assigned_vet_id);
create index cases_status_idx on cases (status);
create index cases_created_idx on cases (created_at desc);
create index cases_location_idx on cases using gist (location);

create table case_photos (
  id           uuid primary key default gen_random_uuid(),
  case_id      uuid not null references cases (id) on delete cascade,
  body_area    text not null check (body_area in ('mouth', 'skin', 'eyes', 'hooves', 'other')),
  storage_path text not null,
  created_at   timestamptz not null default now()
);
create index case_photos_case_idx on case_photos (case_id);

create table case_symptoms (
  case_id      uuid not null references cases (id) on delete cascade,
  symptom_code text not null references symptoms (code),
  primary key (case_id, symptom_code)
);

create table ai_results (
  id              uuid primary key default gen_random_uuid(),
  case_id         uuid not null references cases (id) on delete cascade,
  model_version   text not null,
  risk_level      risk_level not null,
  risk_score      numeric(5, 2) not null,
  confidence      numeric(4, 3) not null check (confidence between 0 and 1),
  suspected       jsonb not null default '[]',   -- [{"disease": "lsd", "probability": 0.71}, ...]
  image_findings  jsonb not null default '[]',
  symptom_findings jsonb not null default '[]',
  advice          text,
  created_at      timestamptz not null default now()
);
create index ai_results_case_idx on ai_results (case_id);

-- Veterinary review (also serves as the consultation record)

create table vet_reviews (
  id            uuid primary key default gen_random_uuid(),
  case_id       uuid not null references cases (id) on delete cascade,
  vet_id        uuid not null references profiles (id),
  observations  text not null,
  diagnosis     text,
  disease_code  text references diseases (code),
  advice        text,
  agrees_with_ai boolean,
  created_at    timestamptz not null default now()
);
create index vet_reviews_case_idx on vet_reviews (case_id);

create table treatments (
  id            uuid primary key default gen_random_uuid(),
  animal_id     uuid not null references animals (id) on delete cascade,
  case_id       uuid references cases (id) on delete set null,
  prescribed_by uuid references profiles (id),
  medicine      text not null,
  dosage        text,
  start_date    date not null default current_date,
  end_date      date,
  notes         text,
  created_at    timestamptz not null default now()
);
create index treatments_animal_idx on treatments (animal_id);

-- Laboratory

create table lab_requests (
  id            uuid primary key default gen_random_uuid(),
  case_id       uuid not null references cases (id) on delete cascade,
  requested_by  uuid not null references profiles (id),
  lab_user_id   uuid references profiles (id),
  test_type     text not null,
  sample_type   text not null,
  suspected_disease text references diseases (code),
  status        lab_status not null default 'requested',
  sample_id     text,
  notes         text,
  created_at    timestamptz not null default now(),
  updated_at    timestamptz not null default now()
);
create index lab_requests_case_idx on lab_requests (case_id);
create index lab_requests_status_idx on lab_requests (status);

create table lab_results (
  id            uuid primary key default gen_random_uuid(),
  request_id    uuid not null unique references lab_requests (id) on delete cascade,
  disease_code  text references diseases (code),
  outcome       lab_outcome not null,
  method        text,
  details       text,
  reported_by   uuid not null references profiles (id),
  reported_at   timestamptz not null default now()
);

-- Early-warning alerts

create table alerts (
  id            uuid primary key default gen_random_uuid(),
  created_by    uuid not null references profiles (id),
  disease_code  text references diseases (code),
  severity      alert_severity not null default 'warning',
  title         text not null,
  message       text not null,
  center        extensions.geography(point, 4326) not null,
  radius_m      int not null check (radius_m between 100 and 200000),
  active        boolean not null default true,
  created_at    timestamptz not null default now(),
  expires_at    timestamptz
);
create index alerts_center_idx on alerts using gist (center);

-- updated_at maintenance

create or replace function set_updated_at() returns trigger
language plpgsql as $$
begin
  new.updated_at = now();
  return new;
end;
$$;

create trigger profiles_updated before update on profiles for each row execute function set_updated_at();
create trigger animals_updated before update on animals for each row execute function set_updated_at();
create trigger cases_updated before update on cases for each row execute function set_updated_at();
create trigger lab_requests_updated before update on lab_requests for each row execute function set_updated_at();

-- New sign-ups always get a farmer profile. Professional roles are assigned by an admin.

create or replace function handle_new_user() returns trigger
language plpgsql security definer set search_path = public as $$
begin
  insert into public.profiles (id, full_name, phone, language)
  values (
    new.id,
    coalesce(new.raw_user_meta_data ->> 'full_name', ''),
    new.raw_user_meta_data ->> 'phone',
    coalesce(nullif(new.raw_user_meta_data ->> 'language', ''), 'en')
  );
  return new;
end;
$$;

create trigger on_auth_user_created
  after insert on auth.users
  for each row execute function handle_new_user();

-- All access goes through the FastAPI backend. RLS on with no policies blocks
-- direct reads and writes from the public Data API.

alter table diseases      enable row level security;
alter table symptoms      enable row level security;
alter table profiles      enable row level security;
alter table animals       enable row level security;
alter table vaccinations  enable row level security;
alter table cases         enable row level security;
alter table case_photos   enable row level security;
alter table case_symptoms enable row level security;
alter table ai_results    enable row level security;
alter table vet_reviews   enable row level security;
alter table treatments    enable row level security;
alter table lab_requests  enable row level security;
alter table lab_results   enable row level security;
alter table alerts        enable row level security;

-- Private storage buckets; the backend uploads and issues signed URLs.

insert into storage.buckets (id, name, public, file_size_limit, allowed_mime_types) values
  ('case-photos',   'case-photos',   false, 10485760, array['image/jpeg', 'image/png', 'image/webp']),
  ('animal-photos', 'animal-photos', false, 10485760, array['image/jpeg', 'image/png', 'image/webp']),
  ('voice-notes',   'voice-notes',   false, 10485760, array['audio/mp4', 'audio/aac', 'audio/m4a', 'audio/mpeg', 'audio/wav', 'audio/webm', 'audio/ogg'])
on conflict (id) do nothing;
