import csv
from io import StringIO
from flask import Flask, request, jsonify, render_template_string, redirect
from flask_cors import CORS
import mysql.connector

app = Flask(__name__)

# Konfigurasi CORS
CORS(app) 

def get_db_connection():
    return mysql.connector.connect(
        host='localhost',
        user='root',
        password='', 
        database='yayasan_db'
    )

# 1. Endpoint Mengambil Kalender Akademik (Publik)
@app.route('/kalender', methods=['GET'])
def get_kalender():
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM kalender ORDER BY tanggal_mulai ASC")
        daftar_agenda = cursor.fetchall()
        cursor.close()
        conn.close()
        return jsonify({"status": "success", "data": daftar_agenda}), 200
    except Exception as e:
        print("Database Error:", e)
        return jsonify({"status": "error", "message": "Terjadi kesalahan server"}), 500

# 2. Endpoint Mengambil Pengumuman Terbaru (Publik)
@app.route('/pengumuman', methods=['GET'])
def get_pengumuman():
    try:
        conn = get_db_connection()
        cursor = conn.cursor(dictionary=True)
        cursor.execute("SELECT * FROM pengumuman ORDER BY tanggal_publikasi DESC")
        daftar_pengumuman = cursor.fetchall()
        cursor.close()
        conn.close()
        return jsonify({"status": "success", "data": daftar_pengumuman}), 200
    except Exception as e:
        print("Database Error:", e)
        return jsonify({"status": "error", "message": "Terjadi kesalahan server"}), 500

# ==================== PORTAL ADMIN (MANAJEMEN KONTEN) ====================

@app.route('/admin', methods=['GET'])
def admin_dashboard():
    msg = request.args.get('msg', '')
    html_form = """
    <html>
        <head>
            <title>Portal Admin Yayasan</title>
            <style>
                body { font-family: 'Segoe UI', Tahoma, Geneva, Verdana, sans-serif; background-color: #f4f7f6; padding: 20px; }
                .container { max-width: 800px; margin: auto; background: white; padding: 30px; border-radius: 12px; box-shadow: 0 10px 20px rgba(0,0,0,0.05); }
                h1 { color: #1B5E20; text-align: center; margin-bottom: 5px; }
                .subtitle { text-align: center; color: #666; margin-bottom: 30px; }
                .alert { background-color: #d4edda; color: #155724; padding: 15px; border-radius: 8px; margin-bottom: 20px; text-align: center; display: """ + ("block" if msg else "none") + """; }
                .section { margin-top: 30px; padding: 25px; border: 1px solid #eaeaea; border-radius: 10px; background-color: #fafafa; }
                .section h2 { margin-top: 0; color: #333; font-size: 18px; border-bottom: 2px solid #1B5E20; padding-bottom: 10px; display: inline-block; }
                label { font-weight: bold; font-size: 14px; color: #444; display: block; margin-top: 15px; }
                input { width: 100%; padding: 10px; margin-top: 8px; border: 1px solid #ccc; border-radius: 6px; box-sizing: border-box; font-family: inherit; }
                textarea { width: 100%; padding: 10px; margin-top: 8px; border: 1px solid #ccc; border-radius: 6px; box-sizing: border-box; font-family: inherit; }
                button { padding: 12px 20px; background-color: #1B5E20; color: white; border: none; border-radius: 6px; cursor: pointer; width: 100%; font-size: 16px; font-weight: bold; margin-top: 20px; transition: 0.3s; }
                button:hover { background-color: #144d18; }
            </style>
        </head>
        <body>
            <div class="container">
                <h1>Portal Manajemen Yayasan</h1>
                <p class="subtitle">Sistem Input Informasi Publik</p>
                
                <div class="alert">✅ """ + msg + """</div>

                <div class="section">
                    <h2>1. Tambah Agenda Kalender</h2>
                    <form action="/admin/kalender" method="POST">
                        <label>Nama Kegiatan:</label>
                        <input type="text" name="nama_kegiatan" placeholder="Contoh: Libur Idul Adha" required>
                        <label>Tanggal Mulai:</label>
                        <input type="date" name="tanggal_mulai" required>
                        <label>Tanggal Selesai:</label>
                        <input type="date" name="tanggal_selesai" required>
                        <label>Keterangan:</label>
                        <textarea name="keterangan" rows="3" placeholder="Informasi tambahan..."></textarea>
                        <button type="submit">Tambahkan Agenda</button>
                    </form>
                </div>

                <div class="section">
                    <h2>2. Terbitkan Pengumuman</h2>
                    <form action="/admin/pengumuman" method="POST">
                        <label>Judul Pengumuman:</label>
                        <input type="text" name="judul" required>
                        <label>Isi Pengumuman:</label>
                        <textarea name="isi_pengumuman" rows="4" required></textarea>
                        <label>Penerbit:</label>
                        <input type="text" name="penerbit" value="Tata Usaha" required>
                        <label>Tanggal Publikasi:</label>
                        <input type="date" name="tanggal" required>
                        <button type="submit">Terbitkan Pengumuman</button>
                    </form>
                </div>
            </div>
        </body>
    </html>
    """
    return render_template_string(html_form)

# Endpoint Pemroses Kalender
@app.route('/admin/kalender', methods=['POST'])
def process_kalender():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        query = "INSERT INTO kalender (nama_kegiatan, tanggal_mulai, tanggal_selesai, keterangan) VALUES (%s, %s, %s, %s)"
        cursor.execute(query, (
            request.form.get('nama_kegiatan'), request.form.get('tanggal_mulai'),
            request.form.get('tanggal_selesai'), request.form.get('keterangan')
        ))
        conn.commit()
        cursor.close()
        conn.close()
        return redirect('/admin?msg=Agenda+kalender+berhasil+ditambahkan')
    except Exception as e:
        print("Error:", e)
        return redirect('/admin?msg=Gagal+menambah+kalender')

# Endpoint Pemroses Pengumuman
@app.route('/admin/pengumuman', methods=['POST'])
def process_pengumuman():
    try:
        conn = get_db_connection()
        cursor = conn.cursor()
        query = "INSERT INTO pengumuman (judul, isi_pengumuman, tanggal_publikasi, penerbit) VALUES (%s, %s, %s, %s)"
        cursor.execute(query, (
            request.form.get('judul'), request.form.get('isi_pengumuman'),
            request.form.get('tanggal'), request.form.get('penerbit')
        ))
        conn.commit()
        cursor.close()
        conn.close()
        return redirect('/admin?msg=Pengumuman+berhasil+diterbitkan')
    except Exception as e:
        print("Error:", e)
        return redirect('/admin?msg=Gagal+menerbitkan+pengumuman')

if __name__ == '__main__':
    app.run(debug=True, host='0.0.0.0', port=5000)
