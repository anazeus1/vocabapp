-- Vocabulary content (shared, read-only for the app) and per-user learning data.

create table public.levels (
  id bigint generated always as identity primary key,
  position int not null unique,
  name text not null,
  color_name text not null default 'grey',
  color_shade int
);

create table public.lessons (
  id bigint generated always as identity primary key,
  level_id bigint not null references public.levels (id) on delete cascade,
  position int not null,
  name text not null,
  color_name text not null default 'grey',
  color_shade int,
  unique (level_id, position)
);

create table public.words (
  id bigint generated always as identity primary key,
  lesson_id bigint not null references public.lessons (id) on delete cascade,
  position int not null,
  english text not null,
  german text not null,
  article text not null default '-',
  plural text not null default '-',
  word_type text not null default 'other' check (word_type in ('noun', 'verb', 'other')),
  unique (lesson_id, position)
);

create table public.user_wrong_words (
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  word_id bigint not null references public.words (id) on delete cascade,
  created_at timestamptz not null default now(),
  primary key (user_id, word_id)
);

create table public.test_results (
  id bigint generated always as identity primary key,
  user_id uuid not null default auth.uid() references auth.users (id) on delete cascade,
  lesson_id bigint not null references public.lessons (id) on delete cascade,
  correct int not null check (correct >= 0),
  total int not null check (total > 0 and correct <= total),
  created_at timestamptz not null default now()
);

create index on public.lessons (level_id);
create index on public.words (lesson_id);
create index on public.test_results (user_id, created_at desc);

-- Row level security
alter table public.levels enable row level security;
alter table public.lessons enable row level security;
alter table public.words enable row level security;
alter table public.user_wrong_words enable row level security;
alter table public.test_results enable row level security;

-- Vocabulary: any signed-in user can read, nobody can write from the client.
create policy "levels readable by signed-in users" on public.levels
  for select to authenticated using (true);
create policy "lessons readable by signed-in users" on public.lessons
  for select to authenticated using (true);
create policy "words readable by signed-in users" on public.words
  for select to authenticated using (true);

-- Per-user data: each user only sees and changes their own rows.
create policy "own wrong words: select" on public.user_wrong_words
  for select to authenticated using (user_id = (select auth.uid()));
create policy "own wrong words: insert" on public.user_wrong_words
  for insert to authenticated with check (user_id = (select auth.uid()));
create policy "own wrong words: delete" on public.user_wrong_words
  for delete to authenticated using (user_id = (select auth.uid()));

create policy "own results: select" on public.test_results
  for select to authenticated using (user_id = (select auth.uid()));
create policy "own results: insert" on public.test_results
  for insert to authenticated with check (user_id = (select auth.uid()));
