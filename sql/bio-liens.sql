-- Lien en bio (liens/index.html) : vues de la page et clics sur chaque bouton.
-- Réutilise la table landing_events (événements bio_vue et bio_clic).
-- Les visiteurs peuvent seulement AJOUTER une ligne ; seul le Cerveau (code admin) lit les chiffres.

alter table public.landing_events drop constraint if exists landing_events_event_check;
alter table public.landing_events add constraint landing_events_event_check
  check (event in ('vue','play','clic_cta','bio_vue','bio_clic'));

-- Stats pour le Cerveau, depuis une date (null = depuis le début)
create or replace function public.dha_admin_bio(p_key text, p_depuis timestamptz default null) returns jsonb
language plpgsql stable security definer set search_path = public as $$
declare d timestamptz := coalesce(p_depuis, '-infinity'::timestamptz);
begin
  perform public._dha_admin(p_key);
  return jsonb_build_object(
    'visiteurs', (select count(distinct visiteur) from landing_events where event='bio_vue' and created_at>=d),
    'cliqueurs', (select count(distinct visiteur) from landing_events where event='bio_clic' and created_at>=d),
    'clics',     (select count(*) from landing_events where event='bio_clic' and created_at>=d),
    -- par bouton : personnes différentes qui ont cliqué
    'boutons', coalesce((select jsonb_object_agg(k, n) from (
        select emplacement as k, count(distinct visiteur) as n from landing_events
        where event='bio_clic' and created_at>=d group by 1) x), '{}'::jsonb),
    -- inscriptions arrivées par le lien en bio (le lien ajoute ?src=bio-…)
    'inscrits', jsonb_build_object(
        'video', (select count(*) from dha_vsl_leads where created_at>=d and source ilike 'bio%'),
        'ebook', (select count(*) from dha_vsl_leads where created_at>=d and source ilike 'ebook%bio%'),
        'broker', (select count(*) from dha_vsl_leads where created_at>=d and source ilike 'broker%bio%'),
        'candidature', (select count(*) from candidatures where created_at>=d and source_lien ilike 'bio%')),
    'provenances', coalesce((select jsonb_agg(x order by x.n desc) from (
        select coalesce(provenance,'direct') as k, count(distinct visiteur) as n from landing_events
        where event='bio_vue' and created_at>=d group by 1 limit 8) x), '[]'::jsonb),
    -- 30 derniers jours max : visites + clics par bouton, jour par jour (heure de Paris)
    'jours', coalesce((select jsonb_agg(x order by x.j desc) from (
        select (created_at at time zone 'Europe/Paris')::date as j,
               count(distinct visiteur) filter (where event='bio_vue') as v,
               count(distinct visiteur) filter (where event='bio_clic' and emplacement='video') as video,
               count(distinct visiteur) filter (where event='bio_clic' and emplacement='ebook') as ebook,
               count(distinct visiteur) filter (where event='bio_clic' and emplacement='broker') as broker,
               count(distinct visiteur) filter (where event='bio_clic' and emplacement='youtube') as youtube,
               count(distinct visiteur) filter (where event='bio_clic' and emplacement='candidature') as candidature
        from landing_events
        where event in ('bio_vue','bio_clic') and created_at >= greatest(d, now() - interval '30 days')
        group by 1) x), '[]'::jsonb)
  );
end $$;
revoke all on function public.dha_admin_bio(text, timestamptz) from public;
grant execute on function public.dha_admin_bio(text, timestamptz) to anon, authenticated;
