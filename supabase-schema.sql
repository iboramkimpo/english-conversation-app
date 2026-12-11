-- English Conversation App - Supabase schema v2
-- Project: english-talk | Seoul | https://szyxhmxbckmhfgzilgtj.supabase.co
-- 60 topics x 30 sentences = 1,800 sentences
-- Admin creates student IDs, views progress, previews student screen without saving.
-- Run this in Supabase Dashboard > SQL Editor > New query > Paste > Run

-- 1. Topics (60 topics)
create table if not exists public.topics (
  id bigint generated always as identity primary key,
  slug text unique not null,
  title_en text not null,
  title_ko text not null,
  category text not null,
  category_ko text,
  order_no int not null default 0,
  image_url text,
  created_at timestamptz default now()
);

-- 2. Sentences (30 per topic)
create table if not exists public.sentences (
  id bigint generated always as identity primary key,
  topic_id bigint references public.topics(id) on delete cascade not null,
  sentence_no int not null,
  text_en text not null,
  text_ko text,
  audio_url text,
  image_url text,
  country_name text,
  created_at timestamptz default now(),
  unique (topic_id, sentence_no)
);

-- 3. Students - created by admin only
-- student_code is the login ID the student uses, e.g. STU-001, minji01
create table if not exists public.students (
  id uuid primary key default gen_random_uuid(),
  student_code text unique not null,
  display_name text not null,
  pin_code text, -- simple 4-digit PIN for young students, optional
  is_active boolean not null default true,
  created_by text, -- admin email
  created_at timestamptz default now()
);

-- 4. Progress - per student (device_id kept for guest / preview fallback)
create table if not exists public.progress (
  id bigint generated always as identity primary key,
  student_id uuid references public.students(id) on delete cascade,
  device_id text,
  topic_id bigint references public.topics(id) on delete cascade not null,
  sentence_id bigint references public.sentences(id) on delete cascade,
  repeats_done int not null default 0,
  game_score int not null default 0,
  completed boolean not null default false,
  updated_at timestamptz default now()
);
-- A student has one progress row per sentence; a guest device has one per device+sentence
create unique index if not exists idx_progress_student_sentence on public.progress(student_id, sentence_id) where student_id is not null;
create unique index if not exists idx_progress_device_sentence on public.progress(device_id, sentence_id) where student_id is null and device_id is not null;

create index if not exists idx_sentences_topic on public.sentences(topic_id, sentence_no);
create index if not exists idx_progress_student_topic on public.progress(student_id, topic_id);
create index if not exists idx_progress_device_topic on public.progress(device_id, topic_id);
create index if not exists idx_students_code on public.students(student_code);

-- Row Level Security
alter table public.topics enable row level security;
alter table public.sentences enable row level security;
alter table public.students enable row level security;
alter table public.progress enable row level security;

-- Topics / sentences: readable by all (students, admin, preview)
drop policy if exists "topics readable by all" on public.topics;
create policy "topics readable by all" on public.topics for select using (true);

drop policy if exists "sentences readable by all" on public.sentences;
create policy "sentences readable by all" on public.sentences for select using (true);

-- Students: readable by all for login lookup in v1 prototype.
-- Tighten later with Supabase Auth: only admin (authenticated) can insert/update.
drop policy if exists "students readable by all" on public.students;
create policy "students readable by all" on public.students for select using (true);

drop policy if exists "students writable by all" on public.students;
create policy "students writable by all" on public.students for all using (true) with check (true);

-- Progress: readable/writable by all in v1 prototype.
-- IMPORTANT: Admin Preview Mode must NOT write here at all.
-- The app enforces this client-side: when preview_mode = true, it never calls insert/update on progress.
-- It only reads topics/sentences and plays audio locally.
drop policy if exists "progress readable by all" on public.progress;
create policy "progress readable by all" on public.progress for select using (true);

drop policy if exists "progress writable by all" on public.progress;
create policy "progress writable by all" on public.progress for all using (true) with check (true);
