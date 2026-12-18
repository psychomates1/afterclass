-- AFTERCLASS foundation schema. Review and test in a new Supabase project before production.
create extension if not exists pgcrypto;

create table if not exists public.profiles (
 id uuid primary key references auth.users(id) on delete cascade,
 display_name text, avatar_url text,
 role text not null default 'student' check (role in ('student','editor','admin')),
 created_at timestamptz not null default now(), updated_at timestamptz not null default now()
);
create table if not exists public.universities (
 id uuid primary key default gen_random_uuid(), name text not null, country text not null default 'India',
 website_url text, is_active boolean not null default true, created_at timestamptz not null default now(), unique(name,country)
);
create table if not exists public.programs (
 id uuid primary key default gen_random_uuid(), university_id uuid references public.universities(id) on delete set null,
 name text not null, degree_level text, discipline text not null default 'Psychology', academic_year text,
 is_public boolean not null default true, created_at timestamptz not null default now()
);
create table if not exists public.semesters (
 id uuid primary key default gen_random_uuid(), program_id uuid not null references public.programs(id) on delete cascade,
 semester_number int not null check (semester_number between 1 and 12), title text not null, unique(program_id,semester_number)
);
create table if not exists public.subjects (
 id uuid primary key default gen_random_uuid(), semester_id uuid not null references public.semesters(id) on delete cascade,
 code text, title text not null, course_type text, credits numeric(4,1), syllabus_source text,
 sort_order int not null default 0, unique(semester_id,title)
);
create table if not exists public.units (
 id uuid primary key default gen_random_uuid(), subject_id uuid not null references public.subjects(id) on delete cascade,
 unit_number int not null check (unit_number > 0), title text not null, syllabus_text text,
 learning_outcomes jsonb not null default '[]'::jsonb, sort_order int not null default 0, unique(subject_id,unit_number)
);
create table if not exists public.learning_resources (
 id uuid primary key default gen_random_uuid(), unit_id uuid references public.units(id) on delete cascade,
 subject_id uuid references public.subjects(id) on delete cascade,
 resource_type text not null check (resource_type in ('lesson','notes','revision','case_study','question_paper','flashcards','glossary','research_guide','practical_guide','book','article')),
 title text not null, slug text unique, summary text, content_md text,
 author_id uuid references public.profiles(id) on delete set null,
 status text not null default 'draft' check (status in ('draft','review','published','archived')),
 provenance text not null default 'editorial' check (provenance in ('editorial','ai_draft','open_licensed_source','public_domain','external_link')),
 ai_model text, reviewed_by uuid references public.profiles(id) on delete set null, reviewed_at timestamptz,
 references_json jsonb not null default '[]'::jsonb, metadata jsonb not null default '{}'::jsonb,
 created_at timestamptz not null default now(), updated_at timestamptz not null default now(),
 check (unit_id is not null or subject_id is not null or resource_type in ('book','article','glossary'))
);
create table if not exists public.questions (
 id uuid primary key default gen_random_uuid(), resource_id uuid references public.learning_resources(id) on delete cascade,
 subject_id uuid references public.subjects(id) on delete cascade, unit_id uuid references public.units(id) on delete set null,
 question_type text not null default 'short_answer' check (question_type in ('mcq','short_answer','long_answer','case_analysis','true_false')),
 prompt text not null, options jsonb not null default '[]'::jsonb, answer_key jsonb, explanation text,
 marks numeric(5,1), difficulty text check (difficulty in ('introductory','intermediate','advanced')),
 status text not null default 'draft' check (status in ('draft','review','published')), created_at timestamptz not null default now()
);
create table if not exists public.book_catalog (
 id uuid primary key default gen_random_uuid(), title text not null, author text,
 category text not null check (category in ('academic','psychology','fiction','story','reference','other')),
 description text, language text, licence_name text, licence_url text, source_name text not null,
 reader_url text not null, download_url text, hosting_mode text not null default 'external' check (hosting_mode in ('external','afterclass_storage')),
 storage_path text, rights_verified boolean not null default false, is_published boolean not null default false,
 created_at timestamptz not null default now(),
 check ((hosting_mode='external' and reader_url like 'https://%') or (hosting_mode='afterclass_storage' and storage_path is not null and rights_verified=true))
);
create table if not exists public.bookmarks (
 user_id uuid not null references public.profiles(id) on delete cascade,
 resource_id uuid not null references public.learning_resources(id) on delete cascade,
 created_at timestamptz not null default now(), primary key(user_id,resource_id)
);
create table if not exists public.learning_progress (
 user_id uuid not null references public.profiles(id) on delete cascade,
 resource_id uuid not null references public.learning_resources(id) on delete cascade,
 status text not null default 'not_started' check (status in ('not_started','in_progress','completed')),
 progress_percent int not null default 0 check (progress_percent between 0 and 100),
 last_position jsonb not null default '{}'::jsonb, updated_at timestamptz not null default now(), primary key(user_id,resource_id)
);
create table if not exists public.ai_generation_jobs (
 id uuid primary key default gen_random_uuid(), requested_by uuid not null references public.profiles(id) on delete cascade,
 resource_type text not null, subject_id uuid references public.subjects(id) on delete set null,
 unit_id uuid references public.units(id) on delete set null, prompt_input jsonb not null, output_md text,
 status text not null default 'queued' check (status in ('queued','running','needs_review','approved','rejected','failed')),
 model text, error_message text, created_at timestamptz not null default now(),
 reviewed_by uuid references public.profiles(id) on delete set null, reviewed_at timestamptz
);

create or replace function public.current_user_role() returns text language sql stable security definer set search_path=public as $$
 select coalesce((select role from public.profiles where id=auth.uid()),'student'); $$;
create or replace function public.is_editor_or_admin() returns boolean language sql stable security definer set search_path=public as $$
 select public.current_user_role() in ('editor','admin'); $$;

alter table public.profiles enable row level security;
alter table public.universities enable row level security;
alter table public.programs enable row level security;
alter table public.semesters enable row level security;
alter table public.subjects enable row level security;
alter table public.units enable row level security;
alter table public.learning_resources enable row level security;
alter table public.questions enable row level security;
alter table public.book_catalog enable row level security;
alter table public.bookmarks enable row level security;
alter table public.learning_progress enable row level security;
alter table public.ai_generation_jobs enable row level security;

create policy "active universities readable" on public.universities for select using (is_active);
create policy "public programs readable" on public.programs for select using (is_public);
create policy "semesters readable" on public.semesters for select using (exists(select 1 from public.programs p where p.id=program_id and p.is_public));
create policy "subjects readable" on public.subjects for select using (exists(select 1 from public.semesters s join public.programs p on p.id=s.program_id where s.id=semester_id and p.is_public));
create policy "units readable" on public.units for select using (exists(select 1 from public.subjects s join public.semesters se on se.id=s.semester_id join public.programs p on p.id=se.program_id where s.id=subject_id and p.is_public));
create policy "published resources readable" on public.learning_resources for select using (status='published' or author_id=auth.uid() or public.is_editor_or_admin());
create policy "published questions readable" on public.questions for select using (status='published' or public.is_editor_or_admin());
create policy "published books readable" on public.book_catalog for select using (is_published);
create policy "own profile readable" on public.profiles for select using (id=auth.uid() or public.current_user_role()='admin');
create policy "own profile insert" on public.profiles for insert with check (id=auth.uid());
create policy "own profile update" on public.profiles for update using (id=auth.uid() or public.current_user_role()='admin') with check (id=auth.uid() or public.current_user_role()='admin');
create policy "own bookmarks all" on public.bookmarks for all using (user_id=auth.uid()) with check (user_id=auth.uid());
create policy "own progress all" on public.learning_progress for all using (user_id=auth.uid()) with check (user_id=auth.uid());
create policy "own ai jobs readable" on public.ai_generation_jobs for select using (requested_by=auth.uid() or public.is_editor_or_admin());
create policy "own ai jobs create" on public.ai_generation_jobs for insert with check (requested_by=auth.uid());
create policy "editors manage universities" on public.universities for all using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy "editors manage programs" on public.programs for all using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy "editors manage semesters" on public.semesters for all using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy "editors manage subjects" on public.subjects for all using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy "editors manage units" on public.units for all using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy "editors manage resources" on public.learning_resources for all using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy "editors manage questions" on public.questions for all using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());
create policy "editors manage books" on public.book_catalog for all using (public.is_editor_or_admin()) with check (public.is_editor_or_admin());

create or replace function public.handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin
 insert into public.profiles(id,display_name) values(new.id,coalesce(new.raw_user_meta_data->>'display_name','')) on conflict(id) do nothing;
 return new;
end; $$;
drop trigger if exists on_auth_user_created on auth.users;
create trigger on_auth_user_created after insert on auth.users for each row execute procedure public.handle_new_user();
