-- Quizify AI - Minimal Supabase Schema
-- Mục tiêu: đủ cho đồ án MVP: Admin quản lý lớp/môn/tài khoản, GV quản lý tài liệu/câu hỏi, HS ôn tập và xem lịch sử.

create extension if not exists "pgcrypto";

-- =========================
-- 1. ENUMS
-- =========================
do $$ begin
  create type user_role as enum ('admin', 'teacher', 'student');
exception when duplicate_object then null; end $$;

do $$ begin
  create type question_status as enum ('draft', 'pending', 'approved', 'hidden', 'rejected');
exception when duplicate_object then null; end $$;

do $$ begin
  create type difficulty_level as enum ('easy', 'medium', 'hard');
exception when duplicate_object then null; end $$;

-- =========================
-- 2. USERS / PROFILES
-- Supabase Auth vẫn lưu user thật trong auth.users.
-- App dùng username + password; backend map username -> username@quizify.local.
-- =========================
create table if not exists public.profiles (
  id uuid primary key references auth.users(id) on delete cascade,
  username text not null unique,
  internal_email text not null unique,
  full_name text not null,
  role user_role not null,
  is_active boolean not null default true,
  must_change_password boolean not null default true,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

-- =========================
-- 3. ADMIN DATA: CLASSES / SUBJECTS
-- =========================
create table if not exists public.classes (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  code text not null unique,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.subjects (
  id uuid primary key default gen_random_uuid(),
  name text not null,
  code text not null unique,
  description text,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.class_subjects (
  class_id uuid references public.classes(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete cascade,
  primary key (class_id, subject_id)
);

create table if not exists public.class_students (
  class_id uuid references public.classes(id) on delete cascade,
  student_id uuid references public.profiles(id) on delete cascade,
  primary key (class_id, student_id)
);

create table if not exists public.teacher_subjects (
  teacher_id uuid references public.profiles(id) on delete cascade,
  subject_id uuid references public.subjects(id) on delete cascade,
  primary key (teacher_id, subject_id)
);

-- =========================
-- 4. TEACHER: MATERIALS / QUESTIONS
-- =========================
create table if not exists public.materials (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  subject_id uuid not null references public.subjects(id) on delete cascade,
  title text not null,
  topic text,
  description text,
  file_path text not null,
  file_type text,
  file_size bigint,
  is_active boolean not null default true,
  created_at timestamptz not null default now()
);

create table if not exists public.questions (
  id uuid primary key default gen_random_uuid(),
  teacher_id uuid not null references public.profiles(id) on delete cascade,
  subject_id uuid not null references public.subjects(id) on delete cascade,
  material_id uuid references public.materials(id) on delete set null,
  content text not null,
  topic text,
  difficulty difficulty_level not null default 'medium',
  explanation text,
  source_excerpt text,
  status question_status not null default 'draft',
  is_deleted boolean not null default false,
  created_at timestamptz not null default now(),
  updated_at timestamptz not null default now()
);

create table if not exists public.question_options (
  id uuid primary key default gen_random_uuid(),
  question_id uuid not null references public.questions(id) on delete cascade,
  content text not null,
  is_correct boolean not null default false,
  option_order int not null default 1
);

-- =========================
-- 5. STUDENT: PRACTICE ATTEMPTS
-- =========================
create table if not exists public.practice_attempts (
  id uuid primary key default gen_random_uuid(),
  student_id uuid not null references public.profiles(id) on delete cascade,
  subject_id uuid not null references public.subjects(id) on delete cascade,
  total_questions int not null default 0,
  correct_count int not null default 0,
  score numeric(5,2) not null default 0,
  started_at timestamptz not null default now(),
  finished_at timestamptz
);

create table if not exists public.practice_answers (
  id uuid primary key default gen_random_uuid(),
  attempt_id uuid not null references public.practice_attempts(id) on delete cascade,
  question_id uuid references public.questions(id) on delete set null,
  selected_option_id uuid references public.question_options(id) on delete set null,
  is_correct boolean not null default false,
  question_snapshot text not null,
  options_snapshot jsonb not null,
  correct_answer_snapshot text,
  explanation_snapshot text
);

-- =========================
-- 6. BASIC HELPERS
-- =========================
create or replace function public.is_admin()
returns boolean language sql stable as $$
  select exists (
    select 1 from public.profiles
    where id = auth.uid() and role = 'admin' and is_active = true
  );
$$;

create or replace function public.mark_my_password_changed()
returns void language sql security definer as $$
  update public.profiles
  set must_change_password = false, updated_at = now()
  where id = auth.uid();
$$;

-- =========================
-- 7. RLS - BẢN NGẮN GỌN ĐỦ DÙNG CHO ĐỒ ÁN
-- =========================
alter table public.profiles enable row level security;
alter table public.classes enable row level security;
alter table public.subjects enable row level security;
alter table public.class_subjects enable row level security;
alter table public.class_students enable row level security;
alter table public.teacher_subjects enable row level security;
alter table public.materials enable row level security;
alter table public.questions enable row level security;
alter table public.question_options enable row level security;
alter table public.practice_attempts enable row level security;
alter table public.practice_answers enable row level security;

-- Profiles
create policy "profiles_select_own_or_admin" on public.profiles
for select using (id = auth.uid() or public.is_admin());
create policy "profiles_admin_all" on public.profiles
for all using (public.is_admin()) with check (public.is_admin());

-- Admin master data
create policy "classes_read_authenticated" on public.classes
for select using (auth.uid() is not null);
create policy "classes_admin_all" on public.classes
for all using (public.is_admin()) with check (public.is_admin());

create policy "subjects_read_authenticated" on public.subjects
for select using (auth.uid() is not null);
create policy "subjects_admin_all" on public.subjects
for all using (public.is_admin()) with check (public.is_admin());

create policy "class_subjects_read_authenticated" on public.class_subjects
for select using (auth.uid() is not null);
create policy "class_subjects_admin_all" on public.class_subjects
for all using (public.is_admin()) with check (public.is_admin());

create policy "class_students_read_own_or_admin" on public.class_students
for select using (student_id = auth.uid() or public.is_admin());
create policy "class_students_admin_all" on public.class_students
for all using (public.is_admin()) with check (public.is_admin());

create policy "teacher_subjects_read_own_or_admin" on public.teacher_subjects
for select using (teacher_id = auth.uid() or public.is_admin());
create policy "teacher_subjects_admin_all" on public.teacher_subjects
for all using (public.is_admin()) with check (public.is_admin());

-- Materials: GV quản lý tài liệu của mình; admin xem/sửa tất cả
create policy "materials_teacher_or_admin" on public.materials
for all using (teacher_id = auth.uid() or public.is_admin())
with check (teacher_id = auth.uid() or public.is_admin());

-- Questions: GV quản lý câu hỏi của mình; HS chỉ xem câu approved không bị xóa/ẩn
create policy "questions_teacher_or_admin_all" on public.questions
for all using (teacher_id = auth.uid() or public.is_admin())
with check (teacher_id = auth.uid() or public.is_admin());
create policy "questions_student_read_approved" on public.questions
for select using (status = 'approved' and is_deleted = false);

-- Options: đọc option nếu đọc được câu hỏi; GV/admin quản lý theo câu hỏi của mình
create policy "options_read_authenticated" on public.question_options
for select using (auth.uid() is not null);
create policy "options_teacher_or_admin_all" on public.question_options
for all using (
  public.is_admin() or exists (
    select 1 from public.questions q
    where q.id = question_id and q.teacher_id = auth.uid()
  )
) with check (
  public.is_admin() or exists (
    select 1 from public.questions q
    where q.id = question_id and q.teacher_id = auth.uid()
  )
);

-- Attempts: HS chỉ quản lý lượt làm của mình; admin xem tất cả
create policy "attempts_student_own_or_admin" on public.practice_attempts
for all using (student_id = auth.uid() or public.is_admin())
with check (student_id = auth.uid() or public.is_admin());

create policy "answers_student_own_or_admin" on public.practice_answers
for all using (
  public.is_admin() or exists (
    select 1 from public.practice_attempts a
    where a.id = attempt_id and a.student_id = auth.uid()
  )
) with check (
  public.is_admin() or exists (
    select 1 from public.practice_attempts a
    where a.id = attempt_id and a.student_id = auth.uid()
  )
);

-- =========================
-- 8. STORAGE BUCKET
-- =========================
insert into storage.buckets (id, name, public)
values ('materials', 'materials', false)
on conflict (id) do nothing;

-- Storage policies: đơn giản cho đồ án, user đăng nhập được upload/read.
-- Nếu muốn chặt hơn, xử lý upload qua server action bằng service role.
create policy "materials_storage_authenticated_read"
on storage.objects for select
using (bucket_id = 'materials' and auth.uid() is not null);

create policy "materials_storage_authenticated_upload"
on storage.objects for insert
with check (bucket_id = 'materials' and auth.uid() is not null);

-- =========================
-- 9. INDEXES
-- =========================
create index if not exists idx_profiles_username on public.profiles(username);
create index if not exists idx_materials_teacher on public.materials(teacher_id);
create index if not exists idx_questions_subject_status on public.questions(subject_id, status);
create index if not exists idx_attempts_student on public.practice_attempts(student_id);
create index if not exists idx_answers_attempt on public.practice_answers(attempt_id);

-- =========================
-- 10. GHI CHÚ DÙNG APP
-- =========================
-- Admin tạo user bằng Supabase Admin API ở server:
-- username: hs001  => internal_email: hs001@quizify.local
-- Login form vẫn chỉ hiển thị: username + password.
-- Khi login: app đổi username thành username@quizify.local rồi gọi signInWithPassword.
