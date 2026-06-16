import mysql.connector

def fix_data():
    try:
        conn = mysql.connector.connect(
            host='localhost',
            user='root',
            password='',
            database='yayasan_db'
        )
        cursor = conn.cursor()
        
        # Tambah data nilai untuk Akbar
        cursor.execute("DELETE FROM nilai WHERE nis = '20241220099'")
        nilai_data = [
            ('20241220099', 'Tahfidz Al-Qur\'an', 85, 90, 88, 'Genap'),
            ('20241220099', 'Fisika', 78, 75, 80, 'Genap'),
            ('20241220099', 'Bahasa Arab', 92, 88, 95, 'Genap')
        ]
        cursor.executemany("INSERT INTO nilai (nis, mata_pelajaran, nilai_tugas, nilai_uts, nilai_uas, semester) VALUES (%s, %s, %s, %s, %s, %s)", nilai_data)
        
        # Pastikan kehadiran hari ini ada
        cursor.execute("DELETE FROM kehadiran WHERE nis = '20241220099' AND tanggal = CURDATE()")
        cursor.execute("INSERT INTO kehadiran (nis, status, waktu_absen, tanggal) VALUES ('20241220099', 'Hadir', '07:15:00', CURDATE())")
        
        # Pastikan data SPP ada
        cursor.execute("DELETE FROM tagihan_spp WHERE nis = '20241220099' AND bulan = 'Mei'")
        cursor.execute("INSERT INTO tagihan_spp (nis, bulan, status_bayar) VALUES ('20241220099', 'Mei', 'Lunas')")
        
        conn.commit()
        print("✅ Data Akbar (20241220099) berhasil dilengkapi & diperbarui.")
        cursor.close()
        conn.close()
    except Exception as e:
        print(f"❌ Error: {e}")

if __name__ == "__main__":
    fix_data()
