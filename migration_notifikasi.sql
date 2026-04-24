-- =============================================================
-- JURNAL MENGAJAR - MIGRATION SCRIPT
-- Jalankan di: Supabase Dashboard > SQL Editor
-- =============================================================


-- 1. Tambahkan kolom catatan_admin ke tabel jurnal_harian
ALTER TABLE jurnal_harian
  ADD COLUMN IF NOT EXISTS catatan_admin text,
  ADD COLUMN IF NOT EXISTS validated_by  uuid REFERENCES profiles(id),
  ADD COLUMN IF NOT EXISTS validated_at  timestamptz,
  ADD COLUMN IF NOT EXISTS updated_at    timestamptz;


-- 2. Buat tabel notifikasi
CREATE TABLE IF NOT EXISTS notifikasi (
  id            uuid DEFAULT gen_random_uuid() PRIMARY KEY,
  guru_id       uuid REFERENCES profiles(id) ON DELETE CASCADE NOT NULL,
  judul         text NOT NULL,
  pesan         text NOT NULL,
  catatan_admin text,
  is_read       boolean DEFAULT false NOT NULL,
  created_at    timestamptz DEFAULT now() NOT NULL
);


-- 3. Aktifkan Row-Level Security (RLS)
ALTER TABLE notifikasi ENABLE ROW LEVEL SECURITY;


-- 4. Policy: Guru hanya bisa BACA notifikasi miliknya
DROP POLICY IF EXISTS "Guru baca notifikasi sendiri" ON notifikasi;
CREATE POLICY "Guru baca notifikasi sendiri"
  ON notifikasi FOR SELECT
  USING (auth.uid() = guru_id);


-- 5. Policy: Guru bisa UPDATE (mark as read)
DROP POLICY IF EXISTS "Guru update notifikasi sendiri" ON notifikasi;
CREATE POLICY "Guru update notifikasi sendiri"
  ON notifikasi FOR UPDATE
  USING (auth.uid() = guru_id)
  WITH CHECK (auth.uid() = guru_id);


-- 6. Policy: Semua authenticated user bisa INSERT (admin mengirim notif)
DROP POLICY IF EXISTS "Admin insert notifikasi" ON notifikasi;
CREATE POLICY "Admin insert notifikasi"
  ON notifikasi FOR INSERT
  WITH CHECK (true);


-- 7. Aktifkan Realtime pada tabel notifikasi
ALTER PUBLICATION supabase_realtime ADD TABLE notifikasi;
