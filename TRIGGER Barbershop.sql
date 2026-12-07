DELIMITER $$
 
CREATE TRIGGER trg_booking_bi
BEFORE INSERT ON booking FOR EACH ROW
BEGIN
  DECLARE v_harga BIGINT UNSIGNED;
  SELECT harga INTO v_harga FROM layanan WHERE id_layanan = NEW.id_layanan;
  SET NEW.harga = v_harga; -- harga master disalin saat booking (BR12)
END$$
 
CREATE TRIGGER trg_pembayaran_bi
BEFORE INSERT ON pembayaran FOR EACH ROW
BEGIN
  DECLARE v_status VARCHAR(20);
  DECLARE v_customer INT UNSIGNED;
  DECLARE v_potongan BIGINT UNSIGNED;
  DECLARE v_start DATE;
  DECLARE v_end DATE;
  IF NEW.id_booking IS NOT NULL THEN
    SELECT status,id_pelanggan INTO v_status,v_customer
      FROM booking WHERE id_booking = NEW.id_booking;
    IF v_status <> 'Selesai' THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Booking harus berstatus Selesai sebelum dibayar';
    END IF;
    IF NEW.id_pelanggan IS NOT NULL AND NEW.id_pelanggan <> v_customer THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Pelanggan pembayaran harus sama dengan pelanggan booking (BR17)';
    END IF;
    SET NEW.id_pelanggan = v_customer;
  ELSEIF NEW.id_pelanggan IS NULL THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Pembayaran tanpa booking harus mencantumkan pelanggan';
  END IF;
  IF NEW.id_promo IS NOT NULL THEN
    SELECT potongan,tgl_mulai,tgl_selesai INTO v_potongan,v_start,v_end
      FROM promo WHERE id_promo=NEW.id_promo;
    IF NEW.tgl_bayar NOT BETWEEN v_start AND v_end THEN
      SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Promo tidak berlaku pada tanggal pembayaran';
    END IF;
  END IF;
END$$
 
CREATE TRIGGER trg_pembayaran_ai
AFTER INSERT ON pembayaran FOR EACH ROW
BEGIN
  DECLARE v_member INT UNSIGNED;
  DECLARE v_points INT UNSIGNED;
  SELECT id_member INTO v_member FROM member
    WHERE id_pelanggan=NEW.id_pelanggan LIMIT 1;
  IF v_member IS NOT NULL AND NEW.total_bayar >= 10000 THEN
    SET v_points = FLOOR(NEW.total_bayar / 10000);
    INSERT INTO riwayat_poin(id_member,id_pembayaran,jenis,jumlah_poin,tanggal)
      VALUES(v_member,NEW.id_pembayaran,'Dapat',v_points,NEW.tgl_bayar);
  END IF;
END$$
 
CREATE TRIGGER trg_penjualan_bi
BEFORE INSERT ON penjualan_produk FOR EACH ROW
BEGIN
  DECLARE v_harga BIGINT UNSIGNED;
  DECLARE v_stok INT UNSIGNED;
  SELECT harga,stok INTO v_harga,v_stok FROM produk
    WHERE id_produk=NEW.id_produk FOR UPDATE;
  IF NEW.jumlah < 1 OR NEW.jumlah > v_stok THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Jumlah penjualan tidak valid atau melebihi stok';
  END IF;
  SET NEW.subtotal = v_harga * NEW.jumlah;
END$$
 
CREATE TRIGGER trg_penjualan_ai
AFTER INSERT ON penjualan_produk FOR EACH ROW
BEGIN
  UPDATE produk SET stok=stok-NEW.jumlah WHERE id_produk=NEW.id_produk;
END$$
 
CREATE TRIGGER trg_pembelian_ai
AFTER INSERT ON pembelian_produk FOR EACH ROW
BEGIN
  UPDATE produk SET stok=stok+NEW.jumlah WHERE id_produk=NEW.id_produk;
END$$
 
CREATE TRIGGER trg_riwayat_poin_bi
BEFORE INSERT ON riwayat_poin FOR EACH ROW
BEGIN
  DECLARE v_saldo INT UNSIGNED;
  SELECT poin INTO v_saldo FROM member WHERE id_member=NEW.id_member FOR UPDATE;
  IF NEW.jenis='Pakai' AND NEW.jumlah_poin > v_saldo THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Saldo poin tidak mencukupi';
  END IF;
END$$
 
CREATE TRIGGER trg_riwayat_poin_ai
AFTER INSERT ON riwayat_poin FOR EACH ROW
BEGIN
  IF NEW.jenis='Dapat' THEN
    UPDATE member SET poin=poin+NEW.jumlah_poin WHERE id_member=NEW.id_member;
  ELSE
    UPDATE member SET poin=poin-NEW.jumlah_poin WHERE id_member=NEW.id_member;
  END IF;
END$$
 
CREATE TRIGGER trg_ulasan_bi
BEFORE INSERT ON ulasan FOR EACH ROW
BEGIN
  DECLARE v_status VARCHAR(20);
  SELECT status INTO v_status FROM booking WHERE id_booking=NEW.id_booking;
  IF v_status <> 'Selesai' THEN
    SIGNAL SQLSTATE '45000' SET MESSAGE_TEXT='Ulasan hanya untuk booking yang selesai';
  END IF;
END$$
 
DELIMITER ;
 
SHOW TRIGGERS;