-- Déjà appliqué sur Supabase le 25/12/2026 (migration live_inscription_complete).
-- Ajoute nom + objectifs à dha_vsl_leads et la fonction dha_live_inscription, appelée par /live.
alter table public.dha_vsl_leads add column if not exists nom text, add column if not exists objectifs text;
