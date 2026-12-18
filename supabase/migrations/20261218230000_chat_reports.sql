-- ============================================================================
-- LinguaCE — signalements des réponses de Naxçi
-- Appliquer avec :  supabase db push
--
-- Les moins de 18 ans peuvent utiliser l'application : toute réponse de l'IA
-- doit pouvoir être signalée. Le mainteneur les lit dans le tableau de bord
-- Supabase (Table editor → chat_reports), les contenus « inappropriate » en
-- premier ; la colonne `status` sert au suivi.
--
-- On enregistre seulement la réponse signalée et la question qui la précède,
-- à la demande de l'utilisateur ; jamais le reste de la conversation.
-- ============================================================================

create table if not exists public.chat_reports (
  id                 bigint generated always as identity primary key,
  user_id            uuid not null default auth.uid()
                       references auth.users(id) on delete cascade,
  question           text check (char_length(question) <= 2000),
  reply              text not null
                       check (char_length(reply) between 1 and 6000),
  category           text not null
                       check (category in ('inappropriate', 'wrong', 'other')),
  comment            text check (char_length(comment) <= 1000),
  interface_language text check (char_length(interface_language) <= 8),
  script             text check (char_length(script) <= 10),
  status             text not null default 'new'
                       check (status in ('new', 'reviewed', 'fixed', 'rejected')),
  created_at         timestamptz not null default now()
);

create index if not exists chat_reports_status_idx
  on public.chat_reports (status, category, created_at desc);
create index if not exists chat_reports_user_day_idx
  on public.chat_reports (user_id, created_at);

alter table public.chat_reports enable row level security;

-- Insertion : pour soi uniquement, au statut « new », et au plus 30 par jour
-- (anti-spam serveur, le client ne peut pas le contourner).
drop policy if exists "chat_reports_insert_own" on public.chat_reports;
create policy "chat_reports_insert_own"
  on public.chat_reports for insert to authenticated
  with check (
    user_id = auth.uid()
    and status = 'new'
    and (
      select count(*) from public.chat_reports r
      where r.user_id = auth.uid()
        and r.created_at > now() - interval '1 day'
    ) < 30
  );

-- Lecture : ses propres signalements seulement (jamais ceux des autres).
drop policy if exists "chat_reports_select_own" on public.chat_reports;
create policy "chat_reports_select_own"
  on public.chat_reports for select to authenticated
  using (user_id = auth.uid());

-- Comme content_reports : aucune modification ni suppression côté client.
revoke all on public.chat_reports from anon, authenticated;
grant select, insert on public.chat_reports to authenticated;
