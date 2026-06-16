CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nis VARCHAR(20) UNIQUE NOT NULL,
    nama_siswa VARCHAR(100) NOT NULL,
    password VARCHAR(255) NOT NULL,
    is_first_login TINYINT(1) DEFAULT 1
);

-- Memasukkan 1 data siswa awal untuk Anda gunakan menguji login di Flutter
INSERT INTO users (nis, nama_siswa, password, is_first_login) 
VALUES ('20241220068', 'Ahmad Zaidan', 'Zainul15082010', 1);

-- 1. Tabel Rapor & Nilai
CREATE TABLE IF NOT EXISTS nilai (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nis VARCHAR(20) NOT NULL,
    mata_pelajaran VARCHAR(100) NOT NULL,
    nilai_tugas INT NOT NULL,
    nilai_uts INT NOT NULL,
    nilai_uas INT NOT NULL,
    semester VARCHAR(10) NOT NULL
);

-- 2. Tabel Kalender Akademik
CREATE TABLE IF NOT EXISTS kalender (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nama_kegiatan VARCHAR(100) NOT NULL,
    tanggal_mulai DATE NOT NULL,
    tanggal_selesai DATE NOT NULL,
    keterangan TEXT
);

-- 3. Tabel Pengumuman
CREATE TABLE IF NOT EXISTS pengumuman (
    id INT AUTO_INCREMENT PRIMARY KEY,
    judul VARCHAR(150) NOT NULL,
    isi_pengumuman TEXT NOT NULL,
    tanggal_publikasi DATE NOT NULL,
    penerbit VARCHAR(50) NOT NULL
);

-- Masukkan Data Percobaan untuk Rapor (NIS disesuaikan)
INSERT INTO nilai (nis, mata_pelajaran, nilai_tugas, nilai_uts, nilai_uas, semester) VALUES
('20241220068', 'Tahfidz Al-Qur''an', 90, 88, 92, 'Ganjil'),
('20241220068', 'Matematika Terapan', 80, 75, 85, 'Ganjil'),
('20241220068', 'Bahasa Arab', 85, 80, 88, 'Ganjil');

-- Masukkan Data Percobaan untuk Kalender
INSERT INTO kalender (nama_kegiatan, tanggal_mulai, tanggal_selesai, keterangan) VALUES
('Ujian Akhir Semester (UAS)', '2026-06-08', '2026-06-13', 'Harap melunasi administrasi sebelum ujian.'),
('Libur Akhir Semester', '2026-06-15', '2026-06-27', 'Santri kembali ke pondok tanggal 28 Juni.');

-- Masukkan Data Percobaan untuk Pengumuman
INSERT INTO pengumuman (judul, isi_pengumuman, tanggal_publikasi, penerbit) VALUES
('Pemberitahuan Rapat Wali Murid', 'Undangan menghadiri evaluasi pembelajaran semester genap...', '2026-05-20', 'Tata Usaha'),
('Perubahan Jadwal Pendalaman Materi', 'Khusus untuk kelas 7A, praktikum komputer hari Rabu dialihkan...', '2026-05-18', 'Wali Kelas');

-- 4. Tabel Kehadiran
CREATE TABLE IF NOT EXISTS kehadiran (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nis VARCHAR(20) NOT NULL,
    status VARCHAR(20) NOT NULL, -- 'Hadir', 'Sakit', 'Izin', 'Alpa'
    waktu_absen TIME,
    tanggal DATE NOT NULL
);

-- 5. Tabel Tagihan SPP
CREATE TABLE IF NOT EXISTS tagihan_spp (
    id INT AUTO_INCREMENT PRIMARY KEY,
    nis VARCHAR(20) NOT NULL,
    bulan VARCHAR(20) NOT NULL,
    status_bayar VARCHAR(20) NOT NULL -- 'Lunas', 'Belum Bayar'
);

-- Masukkan akun baru untuk uji coba verifikasi manual (Ahmad Zaidan)
INSERT INTO users (nis, nama_siswa, password, is_first_login) VALUES ('20241220099', 'akbar', '123456', 1);

-- DATA UNTUK AKUN 1 (Habil Akbar)
INSERT INTO kehadiran (nis, status, waktu_absen, tanggal) VALUES ('20241220068', 'Hadir', '06:45:00', CURDATE());
INSERT INTO tagihan_spp (nis, bulan, status_bayar) VALUES ('20241220068', 'Mei', 'Lunas');

-- DATA UNTUK AKUN 2 (Ahmad Zaidan)
INSERT INTO kehadiran (nis, status, waktu_absen, tanggal) VALUES ('20241220099', 'Sakit', NULL, CURDATE());
INSERT INTO tagihan_spp (nis, bulan, status_bayar) VALUES ('20241220099', 'Mei', 'Belum Bayar');
