-- Page /live : les inscriptions au live du 2 janvier sont rangées à part (origine = 'live')
CREATE OR REPLACE FUNCTION public.dha_vsl_lead_add(p_prenom text, p_telephone text, p_email text, p_source text, p_canal text DEFAULT NULL::text, p_situation text DEFAULT NULL::text, p_origine text DEFAULT 'vsl'::text, p_sexe text DEFAULT NULL::text)
 RETURNS jsonb
 LANGUAGE plpgsql
 SECURITY DEFINER
 SET search_path TO 'public'
AS $function$
declare t text := left(regexp_replace(coalesce(p_telephone,''), '[^0-9+]', '', 'g'), 20);
        e text := lower(left(trim(coalesce(p_email,'')), 200));
        o text := case when p_origine in ('ebook','broker','live') then p_origine else 'vsl' end;
        sx text := case when p_sexe in ('Homme','Femme') then p_sexe else null end;
        v_id uuid;
begin
  if length(trim(coalesce(p_prenom,''))) < 1 or (length(t) < 8 and e !~ '^[^@\s]+@[^@\s]+\.[^@\s]+$') then
    return jsonb_build_object('erreur','champs');
  end if;
  select id into v_id from public.dha_vsl_leads where origine = o and ((t <> '' and telephone = t) or (e <> '' and email = e)) and created_at > now() - interval '1 day' order by created_at desc limit 1;
  if v_id is not null then return jsonb_build_object('ok', true, 'deja', true, 'id', v_id); end if;
  insert into public.dha_vsl_leads(prenom, telephone, email, source, canal, situation, origine, sexe)
  values (left(trim(p_prenom),60), nullif(t,''), nullif(e,''), left(coalesce(p_source,''),100), left(nullif(trim(coalesce(p_canal,'')),''),20), left(nullif(trim(coalesce(p_situation,'')),''),60), o, sx)
  returning id into v_id;
  return jsonb_build_object('ok', true, 'id', v_id);
end $function$;
