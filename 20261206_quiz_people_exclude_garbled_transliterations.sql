-- Uzaktaki castapp projesine (uhgtwbszmezrfugfjboq) 2026-12-06'da uygulandi.
-- TMDB tr-TR, Japonca/Rusca/Farsca isimleri Turkce harflerle yaziya cevirir
-- (Kikuci, Isikava, Licnikov...). Orijinal adi Latin disi alfabede olup
-- gorunen adinda Turkce'ye ozgu harf bulunanlar quiz havuzundan elenir.
-- Etki: 8163 -> 7910 kisi (253 bozuk kayit elendi).
drop materialized view if exists public.quiz_people;

create materialized view public.quiz_people as
select id, name, gender, dept, profile_path, fame, poster_count,
       (ntile(4) over (order by fame desc, id))::smallint as tier
from (
  select p.id,
         p.name,
         p.gender,
         p.known_for_department as dept,
         p.profile_path,
         coalesce(sum(t.vote_count), 0::bigint) as fame,
         count(*)::integer as poster_count
  from public.people p
  join public.person_known_for k on k.person_id = p.id
  join public.titles t on t.id = k.title_id and t.media_type = k.media_type
  where p.profile_path is not null and p.profile_path <> ''
    and p.name !~ '[^\x00-\x024F]'
    and p.known_for_department = any (array['Acting','Directing'])
    and coalesce(p.adult, false) = false
    and not (coalesce(p.original_name, '') ~ '[^\x00-\x024F]' and p.name ~ '[çşğıİ]')
    and t.poster_path is not null and t.poster_path <> ''
    and coalesce(t.adult, false) = false
    and coalesce(t.softcore, false) = false
  group by p.id
  having count(*) >= 3
) v;

create unique index quiz_people_id_idx on public.quiz_people using btree (id);
create index quiz_people_tier_idx on public.quiz_people using btree (tier, dept, gender);

revoke all on public.quiz_people from anon, authenticated;
grant all on public.quiz_people to service_role;

-- NOT: Materialized view otomatik yenilenmez. people/titles/person_known_for
-- yeniden import edildikten sonra: refresh materialized view concurrently public.quiz_people;
