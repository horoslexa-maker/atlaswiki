-- AtlasWiki schema for Supabase (run in SQL Editor)
create extension if not exists pgcrypto;

create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text unique not null,
  created_at timestamptz not null default now()
);

create table if not exists public.wikis (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  slug text unique not null,
  description text not null default '',
  category text not null default 'Other',
  color text not null default 'game',
  owner_id uuid not null references auth.users(id) on delete cascade,
  owner_name text not null,
  created_at timestamptz not null default now()
);

create table if not exists public.articles (
  id uuid primary key default gen_random_uuid(),
  wiki_id uuid not null references public.wikis(id) on delete cascade,
  title text not null,
  content text not null default '',
  author_id uuid not null references auth.users(id) on delete cascade,
  author_name text not null,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.comments (
  id uuid primary key default gen_random_uuid(),
  article_id uuid not null references public.articles(id) on delete cascade,
  user_id uuid not null references auth.users(id) on delete cascade,
  username text not null,
  body text not null check (char_length(body) between 1 and 1500),
  created_at timestamptz not null default now()
);

create or replace function public.atlaswiki_new_profile()
returns trigger language plpgsql security definer set search_path = public
as $$
declare requested_username text;
begin
  requested_username := coalesce(new.raw_user_meta_data->>'username', split_part(new.email, '@', 1));
  insert into public.profiles(id, username)
  values(new.id, requested_username)
  on conflict (id) do nothing;
  return new;
end;
$$;

drop trigger if exists atlaswiki_auth_user_created on auth.users;
create trigger atlaswiki_auth_user_created
after insert on auth.users
for each row execute procedure public.atlaswiki_new_profile();

alter table public.profiles enable row level security;
alter table public.wikis enable row level security;
alter table public.articles enable row level security;
alter table public.comments enable row level security;

drop policy if exists "Profiles are publicly readable" on public.profiles;
create policy "Profiles are publicly readable" on public.profiles for select using (true);
drop policy if exists "Users update own profile" on public.profiles;
create policy "Users update own profile" on public.profiles for update to authenticated using (auth.uid() = id) with check (auth.uid() = id);

drop policy if exists "Wikis are publicly readable" on public.wikis;
create policy "Wikis are publicly readable" on public.wikis for select using (true);
drop policy if exists "Signed-in users create wikis" on public.wikis;
create policy "Signed-in users create wikis" on public.wikis for insert to authenticated with check (auth.uid() = owner_id);
drop policy if exists "Wiki owners update their wikis" on public.wikis;
create policy "Wiki owners update their wikis" on public.wikis for update to authenticated using (auth.uid() = owner_id) with check (auth.uid() = owner_id);
drop policy if exists "Wiki owners delete their wikis" on public.wikis;
create policy "Wiki owners delete their wikis" on public.wikis for delete to authenticated using (auth.uid() = owner_id);

drop policy if exists "Articles are publicly readable" on public.articles;
create policy "Articles are publicly readable" on public.articles for select using (true);
drop policy if exists "Signed-in users create articles" on public.articles;
create policy "Signed-in users create articles" on public.articles for insert to authenticated with check (auth.uid() = author_id);
drop policy if exists "Signed-in users edit articles" on public.articles;
create policy "Signed-in users edit articles" on public.articles for update to authenticated using (auth.uid() = author_id or exists (select 1 from public.wikis where wikis.id = articles.wiki_id and wikis.owner_id = auth.uid())) with check (auth.uid() = author_id or exists (select 1 from public.wikis where wikis.id = articles.wiki_id and wikis.owner_id = auth.uid()));

drop policy if exists "Comments are publicly readable" on public.comments;
create policy "Comments are publicly readable" on public.comments for select using (true);
drop policy if exists "Signed-in users add comments" on public.comments;
create policy "Signed-in users add comments" on public.comments for insert to authenticated with check (auth.uid() = user_id);
drop policy if exists "Users delete own comments" on public.comments;
create policy "Users delete own comments" on public.comments for delete to authenticated using (auth.uid() = user_id);

create index if not exists wikis_slug_idx on public.wikis(slug);
create index if not exists articles_wiki_idx on public.articles(wiki_id);
create index if not exists articles_updated_idx on public.articles(updated_at desc);
create index if not exists comments_article_idx on public.comments(article_id);
