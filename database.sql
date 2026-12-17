-- =====================================================================
-- DATABASE: Developer Team Performance Tracker (Responsi)
-- =====================================================================
-- Cara pakai:
--   1. pgAdmin > klik kanan Databases > Create > Database...
--      Nama: responsi-fix > Save
--   2. Klik kanan database responsi-fix > Query Tool
--   3. Buka file ini (ikon folder / Ctrl+O) > Execute (F5)
--      Jalankan SEKALI saja di database yang masih kosong.
--   4. Cek hasil dengan query di STEP 5 (paling bawah).
-- =====================================================================


-- ---------------------------------------------------------------------
-- STEP 1: Sequence (penghitung otomatis untuk ID)
-- ---------------------------------------------------------------------
-- nextval('proyek_seq') menghasilkan 1, 2, 3, ...
-- lalu diubah jadi PRJ001, PRJ002, ... di default kolom id.

create sequence proyek_seq start 1;
create sequence dev_seq start 1;


-- ---------------------------------------------------------------------
-- STEP 2: Tabel proyek dan developer
-- ---------------------------------------------------------------------
-- proyek    = data proyek beserta budget-nya
-- developer = data developer, terhubung ke proyek lewat id_proyek (FK)

create table proyek
(
    id_proyek   varchar(10) default 'PRJ' || lpad(nextval('proyek_seq')::text, 3, '0') primary key,
    nama_proyek varchar(50) not null,
    client      varchar(50) not null,
    budget      numeric(15, 2) not null check (budget >= 0)
);

create table developer
(
    id_dev         varchar(10) default 'DEV' || lpad(nextval('dev_seq')::text, 3, '0') primary key,
    nama_dev       varchar(50) not null,
    id_proyek      varchar(10) not null references proyek (id_proyek),   -- FK ke proyek
    status_kontrak varchar(20) not null check (status_kontrak in ('full time', 'freelance')),
    fitur_selesai  int not null check (fitur_selesai >= 0),
    jumlah_bug     int not null check (jumlah_bug >= 0)
);


-- ---------------------------------------------------------------------
-- STEP 3: Data awal (seed)
-- ---------------------------------------------------------------------
-- id tidak perlu diisi, otomatis dari sequence.
-- proyek harus diisi duluan karena developer butuh id_proyek yang sudah ada.

insert into proyek (nama_proyek, client, budget) values
    ('Web Company Profile', 'CV Sejahtera',        8000000),
    ('Sistem Parkir QR',    'Dinas Perhubungan',   15000000),
    ('IoT Agriculture App', 'Tani Maju Indonesia', 25000000),
    ('E-Commerce Startup',  'PT Maju Mundur',      100000000),
    ('AI Fraud Detection',  'Unicorn Fintech',     150000000);

insert into developer (nama_dev, id_proyek, status_kontrak, fitur_selesai, jumlah_bug) values
    ('Andi',  'PRJ001', 'full time', 5,  2),
    ('Budi',  'PRJ001', 'full time', 4,  1),
    ('Citra', 'PRJ002', 'full time', 6,  3),
    ('Dewi',  'PRJ002', 'freelance', 3,  0),
    ('Eka',   'PRJ003', 'full time', 8,  4),
    ('Fajar', 'PRJ003', 'full time', 7,  2),
    ('Gina',  'PRJ004', 'full time', 10, 5),
    ('Hadi',  'PRJ004', 'freelance', 4,  1),
    ('Intan', 'PRJ005', 'full time', 12, 6),
    ('Joko',  'PRJ005', 'full time', 11, 3);


-- ---------------------------------------------------------------------
-- STEP 4a: Function SELECT (dipanggil aplikasi untuk menampilkan data)
-- ---------------------------------------------------------------------
-- proyek_select : isi ComboBox proyek
-- dev_select    : isi grid (join developer + proyek)
-- Nama kolom hasil (_id_dev, _nama_dev, ...) dipakai di kode C#.

create or replace function proyek_select()
returns table (
    _id_proyek   varchar,
    _nama_proyek varchar,
    _budget      numeric
)
language plpgsql
as $$
begin
    return query
    select id_proyek, nama_proyek, budget
    from proyek
    order by id_proyek;
end;
$$;

create or replace function dev_select()
returns table (
    _id_dev         varchar,
    _nama_dev       varchar,
    _id_proyek      varchar,
    _nama_proyek    varchar,
    _budget         numeric,
    _status_kontrak varchar,
    _fitur_selesai  int,
    _jumlah_bug     int
)
language plpgsql
as $$
begin
    return query
    select d.id_dev, d.nama_dev, d.id_proyek, p.nama_proyek, p.budget,
           d.status_kontrak, d.fitur_selesai, d.jumlah_bug
    from developer d
    inner join proyek p on d.id_proyek = p.id_proyek
    order by d.id_dev;
end;
$$;


-- ---------------------------------------------------------------------
-- STEP 4b: Function INSERT, UPDATE, DELETE
-- ---------------------------------------------------------------------
-- Semua mengembalikan 1 kalau berhasil, 0 kalau tidak ada baris yang kena.
-- (found = true kalau perintah sebelumnya mengubah minimal 1 baris)

create or replace function dev_insert(
    _nama_dev       varchar,
    _id_proyek      varchar,
    _status_kontrak varchar,
    _fitur_selesai  int,
    _jumlah_bug     int
)
returns int
language plpgsql
as $$
begin
    insert into developer (nama_dev, id_proyek, status_kontrak, fitur_selesai, jumlah_bug)
    values (_nama_dev, _id_proyek, _status_kontrak, _fitur_selesai, _jumlah_bug);

    if found then
        return 1;
    else
        return 0;
    end if;
end;
$$;

create or replace function dev_update(
    _id_dev         varchar,
    _nama_dev       varchar,
    _id_proyek      varchar,
    _status_kontrak varchar,
    _fitur_selesai  int,
    _jumlah_bug     int
)
returns int
language plpgsql
as $$
begin
    update developer set
        nama_dev       = _nama_dev,
        id_proyek      = _id_proyek,
        status_kontrak = _status_kontrak,
        fitur_selesai  = _fitur_selesai,
        jumlah_bug     = _jumlah_bug
    where id_dev = _id_dev;

    if found then
        return 1;
    else
        return 0;
    end if;
end;
$$;

create or replace function dev_delete(
    _id_dev varchar
)
returns int
language plpgsql
as $$
begin
    delete from developer where id_dev = _id_dev;

    if found then
        return 1;
    else
        return 0;
    end if;
end;
$$;


-- ---------------------------------------------------------------------
-- STEP 5: Cek hasil
-- ---------------------------------------------------------------------
-- Harus keluar 5 proyek dan 10 developer.
-- (Untuk tes insert/update/delete, pakai aplikasinya saja.)

select * from proyek_select();
select * from dev_select();
