-- ============================================================================
-- LinguaCE — suppression de compte par l'utilisateur
-- Appliquer avec :  supabase db push
--
-- Exigée par Google Play dès qu'une app permet de créer un compte. Presque
-- tout part en cascade avec auth.users. Deux exceptions, pour les
-- enregistreurs :
--   * `lexeme_recordings.recorder_id` référence `recorders` SANS cascade : les
--     prises sont supprimées ici, avant le compte ;
--   * les fichiers audio ne se suppriment pas en SQL (le fichier resterait
--     dans le bucket) : l'application les retire d'abord par l'API Storage, et
--     la suppression du compte est refusée tant qu'il en reste.
-- ============================================================================

-- ── Tables créées à la main dans le tableau de bord ──────────────────────────
-- `profiles`, `progress` et `league` existaient avant les migrations : leurs
-- clés étrangères n'effacent rien en cascade, ce qui bloque la suppression de
-- tout compte ayant un profil. On les recrée à l'identique, avec la cascade.
do $fk$
declare
  r record;
begin
  for r in
    select c.conrelid::regclass as t, c.conname,
           pg_get_constraintdef(c.oid) as def
      from pg_constraint c
     where c.contype = 'f'
       and c.confdeltype = 'a'
       and c.conrelid in (to_regclass('public.profiles'),
                          to_regclass('public.progress'),
                          to_regclass('public.league'))
  loop
    execute format('alter table %s drop constraint %I', r.t, r.conname);
    execute format('alter table %s add constraint %I %s on delete cascade',
                   r.t, r.conname, r.def);
  end loop;
end
$fk$;

-- Ce fichier est-il l'une des prises de l'appelant ?
create or replace function public.is_my_recording(p_path text)
returns boolean
language sql
stable
security definer
set search_path = public
as $$
  select exists (
    select 1 from public.lexeme_recordings
     where storage_path = p_path and recorder_id = auth.uid()
  );
$$;

-- Fichiers audio de l'appelant encore présents : ceux qu'il a déposés (même
-- restés sans prise enregistrée) et ceux de ses prises.
create or replace function public.my_recording_paths()
returns text[]
language sql
stable
security definer
set search_path = public
as $$
  select coalesce(array_agg(o.name), '{}')
    from storage.objects o
   where o.bucket_id = 'lexeme-audio'
     and (o.owner_id = auth.uid()::text or public.is_my_recording(o.name));
$$;

-- Ne supprime que le compte de l'appelant : aucun paramètre.
create or replace function public.delete_my_account()
returns void
language plpgsql
security definer
set search_path = public
as $$
declare
  v_uid uuid := auth.uid();
begin
  if v_uid is null then
    raise exception 'delete_my_account: not authenticated'
      using errcode = '42501';
  end if;
  if cardinality(public.my_recording_paths()) > 0 then
    raise exception 'delete_my_account: audio files remain'
      using errcode = '55000';
  end if;

  -- Les mots dont la prononciation active était la sienne redeviennent muets.
  update public.lexemes set audio_url = null
   where audio_url in (select storage_path from public.lexeme_recordings
                        where recorder_id = v_uid);
  delete from public.lexeme_recordings where recorder_id = v_uid;

  delete from auth.users where id = v_uid;
end;
$$;

revoke all on function public.is_my_recording(text) from public, anon;
revoke all on function public.my_recording_paths() from public, anon;
revoke all on function public.delete_my_account() from public, anon;
grant execute on function public.is_my_recording(text) to authenticated;
grant execute on function public.my_recording_paths() to authenticated;
grant execute on function public.delete_my_account() to authenticated;

-- ── Stockage : chacun peut retirer ses propres fichiers ─────────────────────
-- L'API Storage demande les droits SELECT et DELETE. Personne ne voit ni ne
-- supprime les fichiers d'un autre.
drop policy if exists "lexeme_audio_select_own" on storage.objects;
create policy "lexeme_audio_select_own"
  on storage.objects for select to authenticated
  using (bucket_id = 'lexeme-audio'
         and (owner_id = auth.uid()::text or public.is_my_recording(name)));

drop policy if exists "lexeme_audio_delete_own" on storage.objects;
create policy "lexeme_audio_delete_own"
  on storage.objects for delete to authenticated
  using (bucket_id = 'lexeme-audio'
         and (owner_id = auth.uid()::text or public.is_my_recording(name)));

-- ── Moins de 13 ans ─────────────────────────────────────────────────────────
-- Si la vérification de l'âge (20261219000000_age_gate) est en place, sa
-- suppression passe par la même fonction, avec la même restriction.
do $do$
begin
  if to_regprocedure('public.my_age_band()') is not null then
    execute $sql$
      create or replace function public.delete_underage_account()
      returns void
      language plpgsql
      security definer
      set search_path = public
      as $fn$
      begin
        if public.my_age_band() <> 'under13' then
          raise exception 'delete_underage_account: not allowed';
        end if;
        perform public.delete_my_account();
      end;
      $fn$
    $sql$;
  end if;
end
$do$;
