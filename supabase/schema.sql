-- INFORMATIKA LEARNING HUB – SMA N 1 JEPON | Jalankan di Supabase > SQL Editor
create extension if not exists pgcrypto;

-- ===== TABEL =====
create table classes(id uuid primary key default gen_random_uuid(), grade text not null check (grade in ('X','XI','XII')), name text not null, academic_year text not null, created_at timestamptz default now());
create table subjects(id uuid primary key default gen_random_uuid(), name text not null default 'Informatika');
create table profiles(id uuid primary key references auth.users on delete cascade, full_name text not null default '', role text not null default 'siswa' check (role in ('admin','siswa')), class_id uuid references classes, is_active boolean not null default true, avatar_url text, created_at timestamptz default now());
create table students(id uuid primary key references profiles on delete cascade, nis text unique not null, nisn text, gender text, username text unique);
create table materials(id uuid primary key default gen_random_uuid(), title text not null, grade text not null check (grade in ('X','XI','XII')), semester text check (semester in ('Ganjil','Genap')), chapter text, objectives text, description text, content text, youtube_url text, links jsonb default '[]', min_read_seconds int default 60, publish_at timestamptz, status text not null default 'draft' check (status in ('draft','published')), sort_order int default 0, created_at timestamptz default now());
create table material_attachments(id uuid primary key default gen_random_uuid(), material_id uuid references materials on delete cascade, file_path text not null, file_name text, kind text, downloadable boolean default true);
create table material_progress(id uuid primary key default gen_random_uuid(), student_id uuid references profiles on delete cascade, material_id uuid references materials on delete cascade, first_opened_at timestamptz default now(), last_accessed_at timestamptz default now(), active_seconds int default 0, percent_read int default 0 check (percent_read between 0 and 100), open_count int default 1, completed boolean default false, unique(student_id, material_id));
create table activity_logs(id uuid primary key default gen_random_uuid(), student_id uuid references profiles on delete cascade, action text not null, ref_id uuid, meta jsonb, created_at timestamptz default now());
create table question_banks(id uuid primary key default gen_random_uuid(), name text not null, grade text, created_at timestamptz default now());
create table questions(id uuid primary key default gen_random_uuid(), bank_id uuid references question_banks on delete cascade, type text not null check (type in ('pg','benar_salah','pg_kompleks','menjodohkan','isian','uraian')), body text not null, points numeric default 1, answer_key jsonb, explanation text, cognitive_level text);  -- answer_key: HANYA admin
create table question_options(id uuid primary key default gen_random_uuid(), question_id uuid references questions on delete cascade, label text, content text not null, sort_order int default 0); -- tanpa kunci jawaban
create table exams(id uuid primary key default gen_random_uuid(), title text not null, kind text not null check (kind in ('latihan','UH','ATS','ASAS','remedial','pengayaan')), class_id uuid references classes, semester text, academic_year text, starts_at timestamptz, ends_at timestamptz, duration_min int not null default 60, passing_grade numeric default 75, shuffle_questions boolean default false, shuffle_options boolean default false, max_attempts int default 1, show_score boolean default false, show_review boolean default false, published boolean default false, created_at timestamptz default now());
create table exam_questions(exam_id uuid references exams on delete cascade, question_id uuid references questions on delete cascade, sort_order int default 0, primary key(exam_id, question_id));
create table exam_attempts(id uuid primary key default gen_random_uuid(), exam_id uuid references exams on delete cascade, student_id uuid references profiles on delete cascade, attempt_no int not null default 1, started_at timestamptz default now(), submitted_at timestamptz, score numeric, status text default 'berlangsung' check (status in ('berlangsung','dikirim','dinilai')), unique(exam_id, student_id, attempt_no));
create table student_answers(attempt_id uuid references exam_attempts on delete cascade, question_id uuid references questions on delete cascade, answer jsonb, flagged boolean default false, score numeric, updated_at timestamptz default now(), primary key(attempt_id, question_id));
create table grade_components(id uuid primary key default gen_random_uuid(), kind text unique not null, weight numeric not null);
create table grade_settings(id int primary key default 1 check (id=1), rounding text default 'round', kkm numeric default 75, scores_published boolean default false);
create table grades(id uuid primary key default gen_random_uuid(), student_id uuid references profiles on delete cascade, exam_id uuid references exams, kind text not null, semester text, academic_year text, score numeric not null, is_manual boolean default false, history jsonb default '[]', published boolean default false, created_at timestamptz default now());
create table rewards(id uuid primary key default gen_random_uuid(), code text unique not null, name text not null, kind text not null check (kind in ('badge','level')), min_points int, description text);
create table student_rewards(student_id uuid references profiles on delete cascade, reward_id uuid references rewards, awarded_at timestamptz default now(), primary key(student_id, reward_id));
create table point_transactions(id uuid primary key default gen_random_uuid(), student_id uuid references profiles on delete cascade, points int not null, reason text not null, dedupe_key text not null, created_at timestamptz default now(), unique(student_id, dedupe_key)); -- dedupe_key mencegah poin ganda
create table announcements(id uuid primary key default gen_random_uuid(), title text not null, body text, grade text, created_at timestamptz default now());

insert into grade_settings(id) values(1);
insert into grade_components(kind,weight) values('latihan',10),('UH',30),('ATS',25),('ASAS',35);
insert into rewards(code,name,kind,min_points) values
('bronze','Bronze Learner','level',0),('silver','Silver Learner','level',100),('gold','Gold Learner','level',250),('platinum','Platinum Learner','level',500),('master','Informatics Master','level',900);

-- ===== FUNGSI BANTU & TRIGGER =====
create function is_admin() returns boolean language sql security definer stable set search_path=public as $$ select exists(select 1 from profiles where id=auth.uid() and role='admin' and is_active) $$;
create function my_grade() returns text language sql security definer stable set search_path=public as $$ select c.grade from profiles p join classes c on c.id=p.class_id where p.id=auth.uid() $$;

-- Akun baru SELALU 'siswa'. Metadata dari klien tidak pernah dipakai untuk menentukan peran.
create function handle_new_user() returns trigger language plpgsql security definer set search_path=public as $$
begin insert into profiles(id, full_name) values (new.id, coalesce(new.raw_user_meta_data->>'full_name','')); return new; end $$;
create trigger on_auth_user_created after insert on auth.users for each row execute function handle_new_user();

-- Siswa tidak boleh mengubah role, class_id, is_active lewat update profil sendiri.
create function protect_profile() returns trigger language plpgsql security definer set search_path=public as $$
begin if not is_admin() and auth.uid() is not null and (new.role<>old.role or new.class_id is distinct from old.class_id or new.is_active<>old.is_active) then raise exception 'Tidak diizinkan'; end if; return new; end $$;
create trigger protect_profile_t before update on profiles for each row execute function protect_profile();

-- ===== RLS =====
do $$ declare t text; begin
 for t in select unnest(array['classes','subjects','profiles','students','materials','material_attachments','material_progress','activity_logs','question_banks','questions','question_options','exams','exam_questions','exam_attempts','student_answers','grade_components','grade_settings','grades','rewards','student_rewards','point_transactions','announcements'])
 loop execute format('alter table %I enable row level security', t);
      execute format('create policy admin_all on %I for all using (is_admin()) with check (is_admin())', t); end loop; end $$;

create policy classes_read on classes for select using (auth.uid() is not null);
create policy subjects_read on subjects for select using (auth.uid() is not null);
create policy rewards_read on rewards for select using (auth.uid() is not null);
create policy profiles_self on profiles for select using (id=auth.uid());
create policy profiles_self_upd on profiles for update using (id=auth.uid()) with check (id=auth.uid());
create policy students_self on students for select using (id=auth.uid());
create policy materials_read on materials for select using (status='published' and grade=my_grade() and (publish_at is null or publish_at<=now()));
create policy attach_read on material_attachments for select using (exists(select 1 from materials m where m.id=material_id and m.status='published' and m.grade=my_grade()));
create policy progress_self on material_progress for select using (student_id=auth.uid());
create policy logs_self on activity_logs for select using (student_id=auth.uid());
create policy exams_read on exams for select using (published and class_id=(select class_id from profiles where id=auth.uid()));
create policy attempts_self on exam_attempts for select using (student_id=auth.uid());
create policy answers_self on student_answers for select using (exists(select 1 from exam_attempts a where a.id=attempt_id and a.student_id=auth.uid()));
create policy grades_self on grades for select using (student_id=auth.uid() and published);
create policy sr_self on student_rewards for select using (student_id=auth.uid());
create policy pt_self on point_transactions for select using (student_id=auth.uid());
create policy ann_read on announcements for select using (auth.uid() is not null and (grade is null or grade=my_grade()));
-- questions & answer_key: tidak ada policy siswa → terkunci. Siswa menerima soal lewat view tanpa kunci:
create view student_questions with (security_invoker=false) as
 select q.id, q.type, q.body, q.points, eq.exam_id, eq.sort_order from questions q
 join exam_questions eq on eq.question_id=q.id
 join exam_attempts a on a.exam_id=eq.exam_id and a.student_id=auth.uid() and a.status='berlangsung';
create view student_options with (security_invoker=false) as
 select o.id, o.question_id, o.label, o.content, o.sort_order from question_options o
 join student_questions sq on sq.id=o.question_id;
grant select on student_questions, student_options to authenticated;

-- Siswa menulis jawaban lewat RPC (divalidasi di server), bukan insert langsung.
create function save_answer(p_attempt uuid, p_question uuid, p_answer jsonb, p_flagged boolean default false) returns void language plpgsql security definer set search_path=public as $$
begin
 if not exists(select 1 from exam_attempts a join exams e on e.id=a.exam_id where a.id=p_attempt and a.student_id=auth.uid() and a.status='berlangsung' and now()<=a.started_at+make_interval(mins=>e.duration_min)+interval '30 seconds') then raise exception 'Ujian tidak aktif'; end if;
 insert into student_answers(attempt_id,question_id,answer,flagged) values(p_attempt,p_question,p_answer,p_flagged)
 on conflict(attempt_id,question_id) do update set answer=excluded.answer, flagged=excluded.flagged, updated_at=now();
end $$;

-- Progres membaca: server yang menentukan 'completed' (≥90% dan durasi minimum).
create function track_material(p_material uuid, p_percent int, p_add_seconds int) returns void language plpgsql security definer set search_path=public as $$
declare m materials; pr material_progress;
begin
 select * into m from materials where id=p_material and status='published' and grade=my_grade();
 if not found then raise exception 'Materi tidak tersedia'; end if;
 insert into material_progress(student_id,material_id,percent_read,active_seconds) values(auth.uid(),p_material,least(p_percent,100),least(greatest(p_add_seconds,0),30))
 on conflict(student_id,material_id) do update set last_accessed_at=now(), open_count=material_progress.open_count+(case when p_add_seconds=0 then 1 else 0 end),
   percent_read=greatest(material_progress.percent_read,least(p_percent,100)), active_seconds=material_progress.active_seconds+least(greatest(p_add_seconds,0),30)
 returning * into pr;
 if not pr.completed and pr.percent_read>=90 and pr.active_seconds>=m.min_read_seconds then
   update material_progress set completed=true where id=pr.id;
   insert into point_transactions(student_id,points,reason,dedupe_key) values(auth.uid(),10,'Menyelesaikan materi','read:'||p_material) on conflict do nothing;
 end if;
end $$;
grant execute on function save_answer, track_material to authenticated;

-- Storage: bucket privat 'materials' (buat di Dashboard > Storage). Baca: login; tulis: admin.
-- create policy "mat_read" on storage.objects for select using (bucket_id='materials' and auth.uid() is not null);
-- create policy "mat_write" on storage.objects for all using (bucket_id='materials' and is_admin()) with check (bucket_id='materials' and is_admin());
