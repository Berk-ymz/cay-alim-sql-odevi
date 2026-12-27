-- ============================================================================
-- Yaş Çay Alım ve Müstahsil Takip Sistemi
-- SQLite uyumlu şema, örnek veriler ve analiz sorguları
-- ============================================================================

PRAGMA foreign_keys = ON;

-- Önceki tabloları bağımlılık sırasına göre temizle
DROP TABLE IF EXISTS CayAlimlari;
DROP TABLE IF EXISTS AlimYerleri;
DROP TABLE IF EXISTS Mustahsiller;

-- ----------------------------------------------------------------------------
-- 1. TABLO: Mustahsiller (Çay üreticisi / müstahsil bilgileri)
-- ----------------------------------------------------------------------------
CREATE TABLE Mustahsiller (
    mustahsil_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    ad_soyad       TEXT    NOT NULL,
    tc_kimlik      TEXT    NOT NULL UNIQUE CHECK (length(tc_kimlik) = 11),
    telefon        TEXT    NOT NULL,
    cuzdan_no      TEXT    NOT NULL UNIQUE,
    mahalle_koy    TEXT    NOT NULL
);

-- ----------------------------------------------------------------------------
-- 2. TABLO: AlimYerleri (Yaş çay alım evleri / istasyonları)
-- ----------------------------------------------------------------------------
CREATE TABLE AlimYerleri (
    alim_yeri_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    ad             TEXT    NOT NULL,
    ilce           TEXT    NOT NULL,
    kapasite_kg    INTEGER NOT NULL CHECK (kapasite_kg > 0),
    sorumlu_adi    TEXT    NOT NULL
);

-- ----------------------------------------------------------------------------
-- 3. TABLO: CayAlimlari (Yaş çay alım kayıtları - ilişkisel tablo)
-- ----------------------------------------------------------------------------
CREATE TABLE CayAlimlari (
    alim_id        INTEGER PRIMARY KEY AUTOINCREMENT,
    mustahsil_id   INTEGER NOT NULL,
    alim_yeri_id   INTEGER NOT NULL,
    alim_tarihi    TEXT    NOT NULL,
    miktar_kg      REAL    NOT NULL CHECK (miktar_kg > 0),
    birim_fiyat    REAL    NOT NULL CHECK (birim_fiyat > 0),
    surgun_no      INTEGER NOT NULL CHECK (surgun_no IN (1, 2, 3)),
    FOREIGN KEY (mustahsil_id) REFERENCES Mustahsiller(mustahsil_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT,
    FOREIGN KEY (alim_yeri_id) REFERENCES AlimYerleri(alim_yeri_id)
        ON UPDATE CASCADE
        ON DELETE RESTRICT
);

-- ============================================================================
-- ÖRNEK VERİLER
-- ============================================================================

INSERT INTO Mustahsiller (ad_soyad, tc_kimlik, telefon, cuzdan_no, mahalle_koy) VALUES
    ('Ahmet Yılmaz',     '12345678901', '0532 100 1001', 'CZ-101', 'Ortapazar'),
    ('Fatma Demir',      '23456789012', '0533 200 2002', 'CZ-102', 'Çayeli Merkez'),
    ('Mehmet Kaya',      '34567890123', '0535 300 3003', 'CZ-103', 'Gündoğdu'),
    ('Ayşe Şahin',       '45678901234', '0536 400 4004', 'CZ-104', 'Ardeşen Yavuz'),
    ('Hasan Çelik',      '56789012345', '0537 500 5005', 'CZ-105', 'Pazar Hamidiye'),
    ('Zeynep Karadeniz', '67890123456', '0538 600 6006', 'CZ-106', 'Fındıklı Sümer');

INSERT INTO AlimYerleri (ad, ilce, kapasite_kg, sorumlu_adi) VALUES
    ('Merkez Alım Evi',  'Rize',    5000, 'Murat Öztürk'),
    ('Çayeli Alım Evi',  'Çayeli',  4000, 'Selin Aydın'),
    ('Pazar Alım Evi',   'Pazar',   3500, 'Kemal Arslan'),
    ('Ardeşen Alım Evi', 'Ardeşen', 3000, 'Elif Yıldız');

INSERT INTO CayAlimlari (mustahsil_id, alim_yeri_id, alim_tarihi, miktar_kg, birim_fiyat, surgun_no) VALUES
    (1, 1, '2026-05-12', 420.0, 25.00, 1),
    (2, 2, '2026-05-14', 650.0, 25.00, 1),
    (3, 1, '2026-05-15', 520.0, 25.00, 1),
    (4, 4, '2026-05-18', 300.0, 25.00, 1),
    (5, 3, '2026-05-20', 780.0, 25.00, 1),
    (1, 1, '2026-07-08', 600.0, 26.00, 2),
    (2, 2, '2026-07-10', 480.0, 26.00, 2),
    (6, 3, '2026-07-12', 550.0, 26.00, 2),
    (3, 4, '2026-09-05', 390.0, 24.00, 3),
    (5, 3, '2026-09-07', 450.0, 24.00, 3);

-- ============================================================================
-- SELECT SORGULARI
-- ============================================================================

-- SORGU 1: 3 tablolu INNER JOIN ile tüm çay alım detayları
SELECT
    ca.alim_id,
    m.ad_soyad AS mustahsil,
    ay.ad AS alim_yeri,
    ay.ilce,
    ca.alim_tarihi,
    ca.surgun_no,
    ca.miktar_kg,
    ca.birim_fiyat,
    ROUND(ca.miktar_kg * ca.birim_fiyat, 2) AS tutar_tl
FROM CayAlimlari ca
INNER JOIN Mustahsiller m ON ca.mustahsil_id = m.mustahsil_id
INNER JOIN AlimYerleri ay ON ca.alim_yeri_id = ay.alim_yeri_id
ORDER BY ca.alim_tarihi, ca.alim_id;

-- SORGU 2: GROUP BY ile müstahsil bazında toplam kg ve toplam kazanç
SELECT
    m.mustahsil_id,
    m.ad_soyad AS mustahsil,
    COUNT(ca.alim_id) AS teslimat_sayisi,
    ROUND(SUM(ca.miktar_kg), 2) AS toplam_kg,
    ROUND(SUM(ca.miktar_kg * ca.birim_fiyat), 2) AS toplam_kazanc_tl
FROM Mustahsiller m
INNER JOIN CayAlimlari ca ON m.mustahsil_id = ca.mustahsil_id
GROUP BY m.mustahsil_id, m.ad_soyad
ORDER BY toplam_kazanc_tl DESC;

-- SORGU 3: WHERE ile tek seferde 500 kg üzeri alımların filtrelenmesi
SELECT
    ca.alim_id,
    m.ad_soyad AS mustahsil,
    ay.ad AS alim_yeri,
    ca.alim_tarihi,
    ca.miktar_kg,
    ca.birim_fiyat,
    ROUND(ca.miktar_kg * ca.birim_fiyat, 2) AS tutar_tl
FROM CayAlimlari ca
INNER JOIN Mustahsiller m ON ca.mustahsil_id = m.mustahsil_id
INNER JOIN AlimYerleri ay ON ca.alim_yeri_id = ay.alim_yeri_id
WHERE ca.miktar_kg > 500
ORDER BY ca.miktar_kg DESC;

-- SORGU 4: Alım yeri bazında COUNT ve SUM ile özet rapor
SELECT
    ay.alim_yeri_id,
    ay.ad AS alim_yeri,
    ay.ilce,
    COUNT(ca.alim_id) AS alim_adedi,
    ROUND(SUM(ca.miktar_kg), 2) AS toplam_kg,
    ROUND(SUM(ca.miktar_kg * ca.birim_fiyat), 2) AS toplam_tutar_tl
FROM AlimYerleri ay
LEFT JOIN CayAlimlari ca ON ay.alim_yeri_id = ca.alim_yeri_id
GROUP BY ay.alim_yeri_id, ay.ad, ay.ilce
ORDER BY toplam_kg DESC;
