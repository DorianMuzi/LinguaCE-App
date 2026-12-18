-- ============================================================================
-- LinguaCE — profils des autres illisibles (suite de age_gate)
-- Appliquer avec :  supabase db push
--
-- Cette règle avait été créée à la main dans le tableau de bord, en double de
-- profiles_select_all : tant qu'elle existe, tout compte connecté lit tous les
-- profils, donc les pseudos des moins de 15 ans. L'application ne lit que son
-- propre profil ; le classement passe par get_leaderboard.
--
-- Pour revenir en arrière :
--   create policy "Classement visible (authentifies)" on public.profiles
--     for select to authenticated using (true);
-- ============================================================================

drop policy if exists "Classement visible (authentifies)" on public.profiles;
