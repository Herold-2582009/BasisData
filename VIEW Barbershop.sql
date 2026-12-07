CREATE OR REPLACE VIEW daftar_booking_hari_ini AS
SELECT
    b.id_booking,
    b.tgl_booking,
    b.jam,
    p.nama AS pelanggan,
    k.nama AS kapster,
    l.nama_layanan,
    b.harga,
    b.status
FROM booking b
JOIN pelanggan p ON p.id_pelanggan = b.id_pelanggan
JOIN kapster k ON k.id_kapster = b.id_kapster
JOIN layanan l ON l.id_layanan = b.id_layanan
WHERE b.tgl_booking = CURDATE();


CREATE OR REPLACE VIEW katalog_layanan_dan_produk AS
SELECT
    'Layanan' AS jenis,
    nama_layanan AS nama,
    harga,
    CAST(NULL AS SIGNED) AS stok
FROM layanan

UNION ALL

SELECT
    'Produk',
    nama_produk,
    harga,
    stok
FROM produk;


CREATE OR REPLACE VIEW rekap_pendapatan AS
SELECT
    mp.nama_metode,
    COUNT(*) AS jumlah_pembayaran,
    SUM(pb.total_bayar) AS total_rupiah
FROM pembayaran pb
JOIN metode_pembayaran mp ON mp.id_metode = pb.id_metode
GROUP BY mp.id_metode, mp.nama_metode;


CREATE OR REPLACE VIEW stok_produk_menipis AS
SELECT
    id_produk,
    nama_produk,
    stok
FROM produk
WHERE stok < 5;


CREATE OR REPLACE VIEW laba_operasional_bulanan AS
SELECT
    periode,
    pendapatan,
    pengeluaran,
    pendapatan - pengeluaran AS laba_operasional
FROM (
    SELECT
        DATE_FORMAT(tgl_bayar, '%Y-%m') AS periode,
        SUM(total_bayar) AS pendapatan
    FROM pembayaran
    GROUP BY DATE_FORMAT(tgl_bayar, '%Y-%m')
) p
LEFT JOIN (
    SELECT
        DATE_FORMAT(tanggal, '%Y-%m') AS periode,
        SUM(jumlah) AS pengeluaran
    FROM pengeluaran
    GROUP BY DATE_FORMAT(tanggal, '%Y-%m')
) e USING (periode);

CREATE OR REPLACE VIEW jadwal_dan_booking_saya AS
SELECT
    k.id_kapster,
    k.nama AS nama_kapster,
    b.id_booking,
    b.tgl_booking,
    b.jam,
    p.nama AS nama_pelanggan,
    l.nama_layanan,
    l.durasi,
    b.status
FROM booking b
JOIN kapster k ON b.id_kapster = k.id_kapster
JOIN pelanggan p ON b.id_pelanggan = p.id_pelanggan
JOIN layanan l ON b.id_layanan = l.id_layanan;

CREATE OR REPLACE VIEW riwayat_dan_poin_saya AS
SELECT
    p.nama AS nama_pelanggan,
    b.id_booking,
    b.tgl_booking,
    l.nama_layanan,
    py.total_bayar,
    m.poin AS saldo_poin,
    r.jumlah_poin,
    u.rating,
    u.komentar
FROM pelanggan p
LEFT JOIN booking b ON p.id_pelanggan = b.id_pelanggan
LEFT JOIN layanan l ON b.id_layanan = l.id_layanan
LEFT JOIN pembayaran py ON b.id_booking = py.id_booking
LEFT JOIN member m ON p.id_pelanggan = m.id_pelanggan
LEFT JOIN riwayat_poin r ON m.id_member = r.id_member
LEFT JOIN ulasan u ON b.id_booking = u.id_booking;

select * from daftar_booking_hari _ini;
select * from jadwal_dan_booking_saya;
select * from katalog_layanan_dan_produk;