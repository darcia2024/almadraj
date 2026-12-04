-- Lanjutan video Dars: Matan Abi Syuja' (pertemuan 17–25) dan Ithaf al-Murid (16–25 dan 27).
-- Pertemuan sebelumnya sudah ada dari 20260912000600_seed_dars_programs.sql.
-- Nomor mengikuti judul video di YouTube. Ithaf pertemuan 26 belum ada videonya.
-- Idempotent: video yang sudah ada (ID YouTube sama) dilewati, aman dijalankan ulang.
with videos(slug, video_id, sort_order) as (
  values
    ('kajian-fikih-matan-abi-syuja', 'p0Ns6kYqbb8', 17),
    ('kajian-fikih-matan-abi-syuja', 'DHTNY8Xokpw', 18),
    ('kajian-fikih-matan-abi-syuja', 'ZQm93dugUDY', 19),
    ('kajian-fikih-matan-abi-syuja', '3j1I7_B0PG4', 20),
    ('kajian-fikih-matan-abi-syuja', 'R1vL7uH7Kz4', 21),
    ('kajian-fikih-matan-abi-syuja', 'Kh-v56Md86A', 22),
    ('kajian-fikih-matan-abi-syuja', 'pkhGlUWHWqw', 23),
    ('kajian-fikih-matan-abi-syuja', 'Q0cPz2zyU2w', 24),
    ('kajian-fikih-matan-abi-syuja', '8uF_38DDiZ0', 25),
    ('kajian-aqidah-ithaf-al-murid', '8Q59xtldn9Y', 16),
    ('kajian-aqidah-ithaf-al-murid', 'Vltj1KEc3P8', 17),
    ('kajian-aqidah-ithaf-al-murid', 'MYQq1OfQJ1Q', 18),
    ('kajian-aqidah-ithaf-al-murid', 'POogw9ia5-o', 19),
    ('kajian-aqidah-ithaf-al-murid', 'YcW0lA97EyU', 20),
    ('kajian-aqidah-ithaf-al-murid', 'mN1wXQyjxg8', 21),
    ('kajian-aqidah-ithaf-al-murid', 'Knq7WTT5cl8', 22),
    ('kajian-aqidah-ithaf-al-murid', 'fqDJC8Kf8IQ', 23),
    ('kajian-aqidah-ithaf-al-murid', 'JiicJheyILc', 24),
    ('kajian-aqidah-ithaf-al-murid', '_89_b0gY1bE', 25),
    ('kajian-aqidah-ithaf-al-murid', 'IyxXsJiaFLM', 27)
), added as (
  insert into public.lessons (course_id, title, content_type, duration, content_url, sort_order, is_published)
  select c.id, 'Pertemuan ' || v.sort_order, 'video', '', 'https://youtu.be/' || v.video_id, v.sort_order, true
  from videos v
  join public.courses c on c.slug = v.slug
  where not exists (
    select 1 from public.lessons l
    where l.course_id = c.id and position(v.video_id in coalesce(l.content_url, '')) > 0
  )
  returning course_id
), summary as (
  select course_id, count(*) as total from added group by course_id
)
-- Satu notifikasi per kelas untuk peserta aktif, hanya bila ada video baru.
insert into public.notifications (user_id, type, title, body)
select e.user_id, 'new_recording', 'Video baru: ' || c.title,
  s.total || ' video pertemuan baru sudah bisa ditonton.'
from summary s
join public.courses c on c.id = s.course_id
join public.enrollments e on e.course_id = s.course_id and e.status = 'active';

-- Jumlah pertemuan Ithaf mengikuti video yang tersedia (Abi Syuja' sudah tertulis 25).
update public.courses
set duration = '26 pertemuan', updated_at = now()
where slug = 'kajian-aqidah-ithaf-al-murid' and duration = '24 pertemuan';

-- Cek: hasil yang diharapkan Abi Syuja' 25 video, Ithaf 26 video, tanpa nomor ganda.
select c.title, c.duration, count(*) as jumlah_video, count(distinct l.sort_order) as nomor_unik,
  string_agg(l.sort_order::text, ', ' order by l.sort_order) as nomor
from public.lessons l
join public.courses c on c.id = l.course_id
where c.slug in ('kajian-fikih-matan-abi-syuja', 'kajian-aqidah-ithaf-al-murid')
  and l.is_published and l.content_type = 'video'
group by c.title, c.duration;
