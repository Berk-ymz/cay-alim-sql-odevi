# Yaş Çay Alım ve Müstahsil Takip Sistemi (SQL & SQLite)

Bu proje, yaş çay alım süreçlerini ve müstahsil kayıtlarını takip etmek için hazırlanmış 3 tablolu ilişkisel bir veritabanı tasarımıdır. Şema, örnek veriler ve 4 farklı `SELECT` sorgusu `cay_odev.sql` dosyasında yer alır; `calistir.py` ise Python'ın yerleşik `sqlite3` modülü ile `cay_veritabani.db` dosyasını oluşturup tüm sorguları terminalde başlıklarıyla birlikte yazdırır.

## Dosya Yapısı

- `cay_odev.sql`: Tablo tanımları (`CREATE TABLE`), örnek veriler (`INSERT`) ve 4 adet `SELECT` sorgusu.
- `calistir.py`: `cay_odev.sql` dosyasını okuyarak `cay_veritabani.db` dosyasını oluşturan ve sorgu sonuçlarını hizalı tablo halinde yazdıran Python betiği.
- `cay_veritabani.db`: `python calistir.py` çalıştırıldığında oluşturulan SQLite veritabanı dosyası.
- `README.md`: Tablo yapısı, SQL kodları ve sorgu sonuç tabloları.

## Tablo Yapısı

### İlişki Özeti

- `Mustahsiller` (1) ─── (N) `CayAlimlari` (`FOREIGN KEY (mustahsil_id)`)
- `AlimYerleri` (1) ─── (N) `CayAlimlari` (`FOREIGN KEY (alim_yeri_id)`)

### 1. `Mustahsiller`

| Sütun | Tip | Kısıtlar | Açıklama |
| --- | --- | --- | --- |
| `mustahsil_id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Müstahsil benzersiz kimliği |
| `ad_soyad` | `TEXT` | `NOT NULL` | Müstahsilin adı ve soyadı |
| `tc_kimlik` | `TEXT` | `NOT NULL UNIQUE CHECK (length(tc_kimlik) = 11)` | 11 haneli T.C. kimlik numarası |
| `telefon` | `TEXT` | `NOT NULL` | İletişim telefonu |
| `cuzdan_no` | `TEXT` | `NOT NULL UNIQUE` | Çay cüzdan numarası |
| `mahalle_koy` | `TEXT` | `NOT NULL` | Kayıtlı olduğu mahalle veya köy |

### 2. `AlimYerleri`

| Sütun | Tip | Kısıtlar | Açıklama |
| --- | --- | --- | --- |
| `alim_yeri_id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Alım yeri benzersiz kimliği |
| `ad` | `TEXT` | `NOT NULL` | Alım evi adı |
| `ilce` | `TEXT` | `NOT NULL` | Bulunduğu ilçe |
| `kapasite_kg` | `INTEGER` | `NOT NULL CHECK (kapasite_kg > 0)` | Günlük kapasite (kg) |
| `sorumlu_adi` | `TEXT` | `NOT NULL` | Alım yeri sorumlusu |

### 3. `CayAlimlari`

| Sütun | Tip | Kısıtlar | Açıklama |
| --- | --- | --- | --- |
| `alim_id` | `INTEGER` | `PRIMARY KEY AUTOINCREMENT` | Alım kaydı benzersiz kimliği |
| `mustahsil_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY -> Mustahsiller(mustahsil_id)` | Çayı teslim eden müstahsil |
| `alim_yeri_id` | `INTEGER` | `NOT NULL`, `FOREIGN KEY -> AlimYerleri(alim_yeri_id)` | Teslimatın yapıldığı alım yeri |
| `alim_tarihi` | `TEXT` | `NOT NULL` | Alım tarihi (`YYYY-AA-GG`) |
| `miktar_kg` | `REAL` | `NOT NULL CHECK (miktar_kg > 0)` | Teslim edilen yaş çay miktarı (kg) |
| `birim_fiyat` | `REAL` | `NOT NULL CHECK (birim_fiyat > 0)` | Kilogram başına alım fiyatı (TL) |
| `surgun_no` | `INTEGER` | `NOT NULL CHECK (surgun_no IN (1, 2, 3))` | Sürgün dönemi (1, 2 veya 3) |

## SQL Kodları

### Şema ve Örnek Veriler

```sql
PRAGMA foreign_keys = ON;

DROP TABLE IF EXISTS CayAlimlari;
DROP TABLE IF EXISTS AlimYerleri;
DROP TABLE IF EXISTS Mustahsiller;

CREATE TABLE Mustahsiller (
    mustahsil_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    ad_soyad       TEXT    NOT NULL,
    tc_kimlik      TEXT    NOT NULL UNIQUE CHECK (length(tc_kimlik) = 11),
    telefon        TEXT    NOT NULL,
    cuzdan_no      TEXT    NOT NULL UNIQUE,
    mahalle_koy    TEXT    NOT NULL
);

CREATE TABLE AlimYerleri (
    alim_yeri_id   INTEGER PRIMARY KEY AUTOINCREMENT,
    ad             TEXT    NOT NULL,
    ilce           TEXT    NOT NULL,
    kapasite_kg    INTEGER NOT NULL CHECK (kapasite_kg > 0),
    sorumlu_adi    TEXT    NOT NULL
);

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
```

## Sorgular ve Sonuç Tabloları

### Sorgu 1: 3 Tablolu `INNER JOIN` ile Tüm Çay Alım Detayları

```sql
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
```

| alim_id | mustahsil | alim_yeri | ilce | alim_tarihi | surgun_no | miktar_kg | birim_fiyat | tutar_tl |
| ---: | --- | --- | --- | --- | ---: | ---: | ---: | ---: |
| 1 | Ahmet Yılmaz | Merkez Alım Evi | Rize | 2026-05-12 | 1 | 420.0 | 25.0 | 10500.0 |
| 2 | Fatma Demir | Çayeli Alım Evi | Çayeli | 2026-05-14 | 1 | 650.0 | 25.0 | 16250.0 |
| 3 | Mehmet Kaya | Merkez Alım Evi | Rize | 2026-05-15 | 1 | 520.0 | 25.0 | 13000.0 |
| 4 | Ayşe Şahin | Ardeşen Alım Evi | Ardeşen | 2026-05-18 | 1 | 300.0 | 25.0 | 7500.0 |
| 5 | Hasan Çelik | Pazar Alım Evi | Pazar | 2026-05-20 | 1 | 780.0 | 25.0 | 19500.0 |
| 6 | Ahmet Yılmaz | Merkez Alım Evi | Rize | 2026-07-08 | 2 | 600.0 | 26.0 | 15600.0 |
| 7 | Fatma Demir | Çayeli Alım Evi | Çayeli | 2026-07-10 | 2 | 480.0 | 26.0 | 12480.0 |
| 8 | Zeynep Karadeniz | Pazar Alım Evi | Pazar | 2026-07-12 | 2 | 550.0 | 26.0 | 14300.0 |
| 9 | Mehmet Kaya | Ardeşen Alım Evi | Ardeşen | 2026-09-05 | 3 | 390.0 | 24.0 | 9360.0 |
| 10 | Hasan Çelik | Pazar Alım Evi | Pazar | 2026-09-07 | 3 | 450.0 | 24.0 | 10800.0 |

### Sorgu 2: `GROUP BY` ile Müstahsil Bazında Toplam kg ve Kazanç

```sql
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
```

| mustahsil_id | mustahsil | teslimat_sayisi | toplam_kg | toplam_kazanc_tl |
| ---: | --- | ---: | ---: | ---: |
| 5 | Hasan Çelik | 2 | 1230.0 | 30300.0 |
| 2 | Fatma Demir | 2 | 1130.0 | 28730.0 |
| 1 | Ahmet Yılmaz | 2 | 1020.0 | 26100.0 |
| 3 | Mehmet Kaya | 2 | 910.0 | 22360.0 |
| 6 | Zeynep Karadeniz | 1 | 550.0 | 14300.0 |
| 4 | Ayşe Şahin | 1 | 300.0 | 7500.0 |

### Sorgu 3: `WHERE` ile 500 kg Üzeri Alımların Filtrelenmesi

```sql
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
```

| alim_id | mustahsil | alim_yeri | alim_tarihi | miktar_kg | birim_fiyat | tutar_tl |
| ---: | --- | --- | --- | ---: | ---: | ---: |
| 5 | Hasan Çelik | Pazar Alım Evi | 2026-05-20 | 780.0 | 25.0 | 19500.0 |
| 2 | Fatma Demir | Çayeli Alım Evi | 2026-05-14 | 650.0 | 25.0 | 16250.0 |
| 6 | Ahmet Yılmaz | Merkez Alım Evi | 2026-07-08 | 600.0 | 26.0 | 15600.0 |
| 8 | Zeynep Karadeniz | Pazar Alım Evi | 2026-07-12 | 550.0 | 26.0 | 14300.0 |
| 3 | Mehmet Kaya | Merkez Alım Evi | 2026-05-15 | 520.0 | 25.0 | 13000.0 |

### Sorgu 4: Alım Yeri Bazında `COUNT` ve `SUM` Özeti

```sql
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
```

| alim_yeri_id | alim_yeri | ilce | alim_adedi | toplam_kg | toplam_tutar_tl |
| ---: | --- | --- | ---: | ---: | ---: |
| 3 | Pazar Alım Evi | Pazar | 3 | 1780.0 | 44600.0 |
| 1 | Merkez Alım Evi | Rize | 3 | 1540.0 | 39100.0 |
| 2 | Çayeli Alım Evi | Çayeli | 2 | 1130.0 | 28730.0 |
| 4 | Ardeşen Alım Evi | Ardeşen | 2 | 690.0 | 16860.0 |

## Çalıştırma

```bash
python calistir.py
```

Bu komut `cay_veritabani.db` dosyasını oluşturur ve yukarıdaki 4 sorgunun sonuç tablolarını başlıklarıyla birlikte terminalde yazdırır.
