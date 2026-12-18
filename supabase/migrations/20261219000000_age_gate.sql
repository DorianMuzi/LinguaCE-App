-- ============================================================================
-- LinguaCE — vérification de l'âge (décision du 2026-12-18)
-- Appliquer avec :  supabase db push   (AVANT de redéployer la fonction chat)
--
-- Compte à partir de 13 ans. Sous 15 ans : leçons et dictionnaire, ni Naxçi ni
-- nom dans le classement.
--
-- La date (mois et année seulement) vit dans sa propre table : `profiles` est
-- lisible par les autres comptes, elle ne doit pas la porter. Seul le serveur
-- écrit, une seule fois ; pour corriger une erreur de saisie, supprimer la
-- ligne depuis le tableau de bord.
-- ============================================================================

create table if not exists public.user_ages (
  user_id     uuid primary key references auth.users(id) on delete cascade,
  birth_year  smallint not null check (birth_year between 1900 and 2100),
  birth_month smallint not null check (birth_month between 1 and 12),
  created_at  timestamptz not null default now()
);

alter table public.user_ages enable row level security;

drop policy if exists "user_ages_select_own" on public.user_ages;
create policy "user_ages_select_own"
  on public.user_ages for select to authenticated
  using (user_id = auth.uid());

revoke all on public.user_ages from anon, authenticated;
grant select on public.user_ages to authenticated;

-- Âge révolu, prudent : sans le jour, l'anniversaire ne compte qu'une fois le
-- mois de naissance passé.
create or replace function public.age_years(p_year integer, p_month integer, p_today date)
returns integer
language sql
immutable
as $$
  select extract(year from p_today)::integer - p_year
         - case when extract(month from p_today)::integer <= p_month then 1 else 0 end;
$$;

-- Tranche de l'appelant : 'unknown' | 'under13' | 'under15' | 'ok'.
create or replace function public.my_age_band()
returns text
language sql
stable
security definer
set search_path = public
as $$
  select coalesce((
    select case
             when public.age_years(a.birth_year, a.birth_month, current_date) < 13 then 'under13'
             when public.age_years(a.birth_year, a.birth_month, current_date) < 15 then 'under15'
             else 'ok'
           end
    from public.user_ages a
    where a.user_id = auth.uid()
  ), 'unknown');
$$;

-- Enregistre la réponse. La première est définitive.
create or replace function public.set_birth_date(p_year integer, p_month integer)
returns text
language plpgsql
security definer
set search_path = public
as $$
begin
  if auth.uid() is null then
    raise exception 'set_birth_date: not authenticated';
  end if;
  if p_month is null or p_month not between 1 and 12
     or p_year is null
     or p_year not between extract(year from current_date)::integer - 120
                       and extract(year from current_date)::integer then
    raise exception 'set_birth_date: invalid date';
  end if;

  insert into public.user_ages (user_id, birth_year, birth_month)
  values (auth.uid(), p_year, p_month)
  on conflict (user_id) do nothing;

  return public.my_age_band();
end;
$$;

-- Suppression de compte proposée sous 13 ans, et réservée à ce cas : tout ce
-- qui référence auth.users part en cascade.
create or replace function public.delete_underage_account()
returns void
language plpgsql
security definer
set search_path = public
as $$
begin
  if public.my_age_band() <> 'under13' then
    raise exception 'delete_underage_account: not allowed';
  end if;
  delete from auth.users where id = auth.uid();
end;
$$;

revoke all on function public.age_years(integer, integer, date) from public, anon, authenticated;
revoke all on function public.my_age_band() from public, anon;
revoke all on function public.set_birth_date(integer, integer) from public, anon;
revoke all on function public.delete_underage_account() from public, anon;
grant execute on function public.my_age_band() to authenticated;
grant execute on function public.set_birth_date(integer, integer) to authenticated;
grant execute on function public.delete_underage_account() to authenticated;

-- ── Classement : les moins de 15 ans n'y figurent pas ───────────────────────
-- SECURITY DEFINER pour lire user_ages sans l'exposer. Mêmes colonnes et mêmes
-- règles de départage qu'avant.
create or replace function public.get_leaderboard(p_limit integer default 20)
returns table (
  rank     bigint,
  user_id  uuid,
  username text,
  xp       integer,
  is_me    boolean
)
language sql
stable
security definer
set search_path = public
as $$
  with visible as (
    select p.id, p.username, p.xp
    from public.profiles p
    where not exists (
      select 1 from public.user_ages a
      where a.user_id = p.id
        and public.age_years(a.birth_year, a.birth_month, current_date) < 15
    )
  ),
  top as (
    select v.id, v.username, v.xp,
           row_number() over (order by v.xp desc, v.id asc) as rnk
    from visible v
    order by v.xp desc, v.id asc
    limit least(greatest(coalesce(p_limit, 20), 1), 100)
  ),
  me as (
    select v.id, v.username, v.xp,
           (select count(*)
              from visible o
             where o.xp > v.xp
                or (o.xp = v.xp and o.id < v.id)) + 1 as rnk
    from visible v
    where v.id = auth.uid()
      and not exists (select 1 from top t where t.id = v.id)
  )
  select t.rnk, t.id, t.username, t.xp, (t.id = auth.uid())
  from top t
  union all
  select m.rnk, m.id, m.username, m.xp, true
  from me m
  order by 1;
$$;

revoke all on function public.get_leaderboard(integer) from public, anon;
grant execute on function public.get_leaderboard(integer) to authenticated;

-- Sans cette ligne, les noms resteraient lisibles directement dans `profiles`.
-- L'application ne lit que son propre profil (profiles_select_own) ; le
-- classement passe par la fonction ci-dessus.
drop policy if exists "profiles_select_all" on public.profiles;
