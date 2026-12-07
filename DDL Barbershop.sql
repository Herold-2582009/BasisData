CREATE DATABASE IF NOT EXISTS db_barbershop;
USE db_barbershop;

SET FOREIGN_KEY_CHECKS = 0;
DROP TABLE IF EXISTS riwayat_poin, ulasan, absensi_kapster, pembelian_produk,
  penjualan_produk, pembayaran, pengeluaran, booking, jadwal_kerja, member,
  produk, supplier, promo, karyawan, metode_pembayaran, kategori_produk,
  layanan, kategori_layanan, kapster, pelanggan;
SET FOREIGN_KEY_CHECKS = 1;

CREATE TABLE pelanggan (
  id_pelanggan INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  no_hp VARCHAR(15) NOT NULL UNIQUE,
  alamat VARCHAR(255) NULL,
  tgl_daftar DATE NOT NULL,
  CONSTRAINT chk_pelanggan_hp CHECK (no_hp REGEXP '^0[0-9]{9,14}$')
);

CREATE TABLE member (
  id_member INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_pelanggan INT UNSIGNED NOT NULL UNIQUE,
  tipe_member ENUM('Silver','Gold') NOT NULL,
  poin INT UNSIGNED NOT NULL DEFAULT 0,
  tgl_mulai DATE NOT NULL,
  tgl_berakhir DATE NOT NULL,
  CONSTRAINT fk_member_pelanggan FOREIGN KEY (id_pelanggan)
    REFERENCES pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_member_tanggal CHECK (tgl_berakhir >= tgl_mulai)
);

CREATE TABLE kapster (
  id_kapster INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  no_hp VARCHAR(15) NOT NULL,
  spesialisasi VARCHAR(100) NULL,
  tgl_masuk DATE NOT NULL,
  CONSTRAINT chk_kapster_hp CHECK (no_hp REGEXP '^0[0-9]{9,14}$')
);

CREATE TABLE kategori_layanan (
  id_kategori INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_kategori VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE layanan (
  id_layanan INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_kategori INT UNSIGNED NOT NULL,
  nama_layanan VARCHAR(120) NOT NULL UNIQUE,
  harga BIGINT UNSIGNED NOT NULL,
  durasi SMALLINT UNSIGNED NOT NULL,
  CONSTRAINT fk_layanan_kategori FOREIGN KEY (id_kategori)
    REFERENCES kategori_layanan(id_kategori) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_layanan_harga CHECK (harga > 0),
  CONSTRAINT chk_layanan_durasi CHECK (durasi BETWEEN 5 AND 240)
);

CREATE TABLE jadwal_kerja (
  id_jadwal INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_kapster INT UNSIGNED NOT NULL,
  hari ENUM('Senin','Selasa','Rabu','Kamis','Jumat','Sabtu','Minggu') NOT NULL,
  jam_mulai TIME NOT NULL,
  jam_selesai TIME NOT NULL,
  UNIQUE KEY uq_jadwal_kapster_hari (id_kapster,hari),
  CONSTRAINT fk_jadwal_kapster FOREIGN KEY (id_kapster)
    REFERENCES kapster(id_kapster) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_jadwal_jam CHECK (jam_selesai > jam_mulai)
);

CREATE TABLE booking (
  id_booking INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_pelanggan INT UNSIGNED NOT NULL,
  id_kapster INT UNSIGNED NOT NULL,
  id_layanan INT UNSIGNED NOT NULL,
  tgl_booking DATE NOT NULL,
  jam TIME NOT NULL,
  harga BIGINT UNSIGNED NOT NULL,
  status ENUM('Menunggu','Dikonfirmasi','Selesai','Dibatalkan') NOT NULL DEFAULT 'Menunggu',
  UNIQUE KEY uq_booking_kapster_waktu (id_kapster,tgl_booking,jam),
  CONSTRAINT fk_booking_pelanggan FOREIGN KEY (id_pelanggan)
    REFERENCES pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_booking_kapster FOREIGN KEY (id_kapster)
    REFERENCES kapster(id_kapster) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_booking_layanan FOREIGN KEY (id_layanan)
    REFERENCES layanan(id_layanan) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_booking_harga CHECK (harga > 0)
);

SELECT * FROM booking;

CREATE TABLE metode_pembayaran (
  id_metode INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_metode VARCHAR(50) NOT NULL UNIQUE
);

CREATE TABLE promo (
  id_promo INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_promo VARCHAR(100) NOT NULL,
  potongan BIGINT UNSIGNED NOT NULL,
  tgl_mulai DATE NOT NULL,
  tgl_selesai DATE NOT NULL,
  UNIQUE KEY uq_promo_nama_mulai (nama_promo,tgl_mulai),
  CONSTRAINT chk_promo_potongan CHECK (potongan > 0),
  CONSTRAINT chk_promo_tanggal CHECK (tgl_selesai >= tgl_mulai)
);

CREATE TABLE karyawan (
  id_karyawan INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama VARCHAR(100) NOT NULL,
  jabatan VARCHAR(50) NOT NULL,
  no_hp VARCHAR(15) NOT NULL,
  tgl_masuk DATE NOT NULL,
  CONSTRAINT chk_karyawan_hp CHECK (no_hp REGEXP '^0[0-9]{9,14}$')
);

CREATE TABLE pembayaran (
  id_pembayaran INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_booking INT UNSIGNED NULL UNIQUE,
  id_pelanggan INT UNSIGNED NULL,
  id_metode INT UNSIGNED NOT NULL,
  id_promo INT UNSIGNED NULL,
  id_karyawan INT UNSIGNED NOT NULL,
  tgl_bayar DATE NOT NULL,
  total_bayar BIGINT UNSIGNED NOT NULL DEFAULT 0,
  CONSTRAINT fk_pembayaran_booking FOREIGN KEY (id_booking)
    REFERENCES booking(id_booking) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pembayaran_pelanggan FOREIGN KEY (id_pelanggan)
    REFERENCES pelanggan(id_pelanggan) ON UPDATE CASCADE ON DELETE SET NULL,
  CONSTRAINT fk_pembayaran_metode FOREIGN KEY (id_metode)
    REFERENCES metode_pembayaran(id_metode) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pembayaran_promo FOREIGN KEY (id_promo)
    REFERENCES promo(id_promo) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pembayaran_karyawan FOREIGN KEY (id_karyawan)
    REFERENCES karyawan(id_karyawan) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_pembayaran_total CHECK (total_bayar >= 0)
);

CREATE TABLE kategori_produk (
  id_kategori_produk INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_kategori VARCHAR(100) NOT NULL UNIQUE
);

CREATE TABLE produk (
  id_produk INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_kategori_produk INT UNSIGNED NOT NULL,
  nama_produk VARCHAR(120) NOT NULL UNIQUE,
  harga BIGINT UNSIGNED NOT NULL,
  stok INT UNSIGNED NOT NULL DEFAULT 0,
  CONSTRAINT fk_produk_kategori FOREIGN KEY (id_kategori_produk)
    REFERENCES kategori_produk(id_kategori_produk) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_produk_harga CHECK (harga > 0)
);

CREATE TABLE penjualan_produk (
  id_penjualan INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_pembayaran INT UNSIGNED NOT NULL,
  id_produk INT UNSIGNED NOT NULL,
  jumlah INT UNSIGNED NOT NULL,
  subtotal BIGINT UNSIGNED NOT NULL DEFAULT 0,
  UNIQUE KEY uq_penjualan_pembayaran_produk (id_pembayaran,id_produk),
  CONSTRAINT fk_penjualan_pembayaran FOREIGN KEY (id_pembayaran)
    REFERENCES pembayaran(id_pembayaran) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_penjualan_produk FOREIGN KEY (id_produk)
    REFERENCES produk(id_produk) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_penjualan_jumlah CHECK (jumlah >= 1),
  CONSTRAINT chk_penjualan_subtotal CHECK (subtotal >= 0)
);

CREATE TABLE supplier (
  id_supplier INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  nama_supplier VARCHAR(120) NOT NULL UNIQUE,
  no_hp VARCHAR(15) NULL,
  alamat VARCHAR(255) NULL
);

CREATE TABLE pembelian_produk (
  id_pembelian INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_supplier INT UNSIGNED NOT NULL,
  id_produk INT UNSIGNED NOT NULL,
  jumlah INT UNSIGNED NOT NULL,
  harga_beli BIGINT UNSIGNED NOT NULL,
  tgl_pembelian DATE NOT NULL,
  CONSTRAINT fk_pembelian_supplier FOREIGN KEY (id_supplier)
    REFERENCES supplier(id_supplier) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pembelian_produk FOREIGN KEY (id_produk)
    REFERENCES produk(id_produk) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_pembelian_jumlah CHECK (jumlah >= 1),
  CONSTRAINT chk_pembelian_harga CHECK (harga_beli > 0)
);

CREATE TABLE absensi_kapster (
  id_absensi INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_kapster INT UNSIGNED NOT NULL,
  tanggal DATE NOT NULL,
  jam_masuk TIME NULL,
  jam_pulang TIME NULL,
  keterangan ENUM('Hadir','Izin','Sakit','Alpa') NOT NULL,
  UNIQUE KEY uq_absensi_kapster_tanggal (id_kapster,tanggal),
  CONSTRAINT fk_absensi_kapster FOREIGN KEY (id_kapster)
    REFERENCES kapster(id_kapster) ON UPDATE CASCADE ON DELETE RESTRICT
);

CREATE TABLE ulasan (
  id_ulasan INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_booking INT UNSIGNED NOT NULL UNIQUE,
  rating TINYINT UNSIGNED NOT NULL,
  komentar VARCHAR(255) NULL,
  CONSTRAINT fk_ulasan_booking FOREIGN KEY (id_booking)
    REFERENCES booking(id_booking) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT chk_ulasan_rating CHECK (rating BETWEEN 1 AND 5)
);

CREATE TABLE riwayat_poin (
  id_riwayat INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  id_member INT UNSIGNED NOT NULL,
  id_pembayaran INT UNSIGNED NOT NULL,
  jenis ENUM('Dapat','Pakai') NOT NULL,
  jumlah_poin INT UNSIGNED NOT NULL,
  tanggal DATE NOT NULL,
  CONSTRAINT fk_riwayat_member FOREIGN KEY (id_member)
    REFERENCES member(id_member) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_riwayat_pembayaran FOREIGN KEY (id_pembayaran)
    REFERENCES pembayaran(id_pembayaran) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT chk_riwayat_jumlah CHECK (jumlah_poin >= 1)
);

CREATE TABLE pengeluaran (
  id_pengeluaran INT UNSIGNED AUTO_INCREMENT PRIMARY KEY,
  tanggal DATE NOT NULL,
  keterangan VARCHAR(100) NOT NULL,
  jumlah BIGINT UNSIGNED NOT NULL,
  CONSTRAINT chk_pengeluaran_jumlah CHECK (jumlah > 0)
);