-- =========================================================
-- DHA — Tous les compteurs du tracker « Mes stats » sur une période
-- (vues des vidéos, site + VSL, candidatures, inscriptions, copy trading)
-- =========================================================
create or replace function public.dha_admin_chiffres(p_key text, p_debut timestamptz, p_fin timestamptz) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare d0 date := (p_debut at time zone 'Europe/Paris')::date; d1 date := (p_fin at time zone 'Europe/Paris')::date;
begin
  perform public._dha_admin(p_key);
  return jsonb_build_object(
    'vues_ig',   (select coalesce(sum(vues),0) from ig_jours where jour >= d0 and jour < d1),
    'vues_tt',   (select coalesce(sum(vues),0) from tt_jours where jour >= d0 and jour < d1),
    'posts_ig',  (select count(*) from ig_posts where publie_le >= d0 and publie_le < d1),
    'posts_tt',  (select count(*) from tt_videos where publie_le >= d0 and publie_le < d1),
    'visiteurs', (select count(distinct visiteur) from landing_events where event='vue' and created_at >= p_debut and created_at < p_fin),
    'play',      (select count(distinct visiteur) from landing_events where event='play' and created_at >= p_debut and created_at < p_fin),
    'clic',      (select count(distinct visiteur) from landing_events where event='clic_cta' and created_at >= p_debut and created_at < p_fin),
    'leads',     (select count(*) from dha_vsl_leads where created_at >= p_debut and created_at < p_fin),
    'leads_50',  (select count(*) from dha_vsl_leads where created_at >= p_debut and created_at < p_fin and coalesce(vu_pct,0) >= 50),
    'cand',      (select count(*) from candidatures where created_at >= p_debut and created_at < p_fin),
    'cand_src',  coalesce((select jsonb_object_agg(k, n) from (select coalesce(nullif(source,''),'Autre') k, count(*) n from candidatures where created_at >= p_debut and created_at < p_fin group by 1) x), '{}'::jsonb),
    'inscrits',  (select count(*) from membres where coalesce(plan,'') <> 'demo' and date_inscription >= (p_debut at time zone 'Europe/Paris') and date_inscription < (p_fin at time zone 'Europe/Paris')),
    'demos',     (select count(*) from membres where plan = 'demo' and date_inscription >= (p_debut at time zone 'Europe/Paris') and date_inscription < (p_fin at time zone 'Europe/Paris')),
    -- copy trading : état à aujourd'hui
    'copy_actifs', (select count(*) from membres where copy_abo = 'actif' and pack in ('copy','180')),
    'copy_mrr',    (select coalesce(sum(case when pack = '180' then 20 else 30 end),0) from membres where copy_abo = 'actif' and pack in ('copy','180')),
    'copy_echec',  (select count(*) from membres where copy_abo = 'echec'),
    'copy_acces',  (select count(*) from membres where copy_trading),
    'ig_dernier',  (select max(jour) from ig_jours),
    'tt_dernier',  (select max(jour) from tt_jours)
  );
end $$;

revoke all on function public.dha_admin_chiffres(text, timestamptz, timestamptz) from public;
grant execute on function public.dha_admin_chiffres(text, timestamptz, timestamptz) to anon, authenticated;
