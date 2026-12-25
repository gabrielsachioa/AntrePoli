CREATE TYPE "user_role" AS ENUM (
  'PATIENT',
  'ADMIN'
);

CREATE TYPE "booking_status" AS ENUM (
  'BOOKED',
  'CHECKED_IN',
  'COMPLETED',
  'CANCELLED'
);

CREATE TABLE "users" (
  "id" uuid PRIMARY KEY NOT NULL DEFAULT (uuid_generate_v4()),
  "full_name" varchar NOT NULL,
  "email" varchar UNIQUE NOT NULL,
  "password_hash" text NOT NULL,
  "phone_number" varhar(20) UNIQUE NOT NULL,
  "date_of_birth" date NOT NULL,
  "nik" uuid UNIQUE NOT NULL,
  "role" user_role NOT NULL DEFAULT 'PATIENT',
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "poliklinik" (
  "id" serial PRIMARY KEY,
  "code" varchar(10) UNIQUE NOT NULL,
  "name" varchar(100) NOT NULL,
  "description" text,
  "is_active" boolean NOT NULL DEFAULT true
);

CREATE TABLE "doctors" (
  "id" serial PRIMARY KEY,
  "poli_id" int NOT NULL,
  "name" varchar(120) NOT NULL,
  "specialization" varchar(100),
  "is_active" boolean NOT NULL DEFAULT true
);

CREATE TABLE "doctor_schedules" (
  "id" serial PRIMARY KEY,
  "doctor_id" int NOT NULL,
  "day_of_week" smallint NOT NULL,
  "start_time" time NOT NULL,
  "end_time" time NOT NULL,
  "max_quota" int NOT NULL,
  "is_active" boolean NOT NULL DEFAULT true
);

CREATE TABLE "daily_quotas" (
  "id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "schedule_id" int NOT NULL,
  "visit_date" date NOT NULL,
  "max_quota" int NOT NULL,
  "booked_count" int NOT NULL DEFAULT 0,
  "last_queue_number" int NOT NULL DEFAULT 0,
  "updated_at" timestamptz NOT NULL DEFAULT (now())
);

CREATE TABLE "bookings" (
  "id" uuid PRIMARY KEY DEFAULT (gen_random_uuid()),
  "user_id" uuid NOT NULL,
  "poli_id" int NOT NULL,
  "doctor_id" int NOT NULL,
  "daily_quota_id" uuid NOT NULL,
  "visit_date" date NOT NULL,
  "queue_number" int NOT NULL,
  "queue_code" varchar(20) UNIQUE NOT NULL,
  "qr_token" uuid UNIQUE NOT NULL DEFAULT (gen_random_uuid()),
  "complaint" text,
  "status" booking_status NOT NULL DEFAULT 'BOOKED',
  "estimated_time" time,
  "device_fingerprint" varchar(255),
  "created_at" timestamptz NOT NULL DEFAULT (now()),
  "cancelled_at" timestamptz
);

CREATE UNIQUE INDEX ON "doctor_schedules" ("doctor_id", "day_of_week", "start_time");

CREATE UNIQUE INDEX ON "daily_quotas" ("schedule_id", "visit_date");

CREATE INDEX "idx_bookings_user_date" ON "bookings" ("user_id", "visit_date");

CREATE INDEX "idx_bookings_last_visit" ON "bookings" ("user_id", "created_at");

COMMENT ON COLUMN "poliklinik"."code" IS 'Contoh: UMU, GIG, ANA (untuk prefix nomor antrean)';

COMMENT ON COLUMN "poliklinik"."name" IS 'Contoh: Poli Umum, Poli Gigi';

COMMENT ON COLUMN "doctor_schedules"."day_of_week" IS '0=Minggu, 1=Senin, ..., 6=Sabtu';

COMMENT ON COLUMN "doctor_schedules"."max_quota" IS 'Batas maksimal kuota pasien per sesi';

COMMENT ON TABLE "daily_quotas" IS 'CHECK (booked_count <= max_quota) di PostgreSQL agar kuota tidak pernah jebol';

COMMENT ON COLUMN "daily_quotas"."max_quota" IS 'Snapshot dari doctor_schedules.max_quota';

COMMENT ON COLUMN "daily_quotas"."booked_count" IS 'Dicek & di-increment dalam transaksi + SELECT FOR UPDATE';

COMMENT ON TABLE "bookings" IS 'Tambahkan partial unique index di PostgreSQL: (user_id, poli_id, visit_date) WHERE status != CANCELLED';

COMMENT ON COLUMN "bookings"."user_id" IS 'Dipakai untuk validasi kepemilikan (anti-IDOR)';

COMMENT ON COLUMN "bookings"."queue_number" IS 'Urutan angka antrean pada sesi tersebut';

COMMENT ON COLUMN "bookings"."queue_code" IS 'Contoh: UMU-001 (ditampilkan di Kartu Tiket)';

COMMENT ON COLUMN "bookings"."qr_token" IS 'Token unik untuk QR Code check-in';

COMMENT ON COLUMN "bookings"."complaint" IS 'Keluhan singkat (opsional dari UI)';

COMMENT ON COLUMN "bookings"."estimated_time" IS 'Estimasi jam pelayanan di Kartu Tiket';

COMMENT ON COLUMN "bookings"."device_fingerprint" IS 'Opsional: hash perangkat untuk pembatasan anti-calo/bot';

ALTER TABLE "doctors" ADD FOREIGN KEY ("poli_id") REFERENCES "poliklinik" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "doctor_schedules" ADD FOREIGN KEY ("doctor_id") REFERENCES "doctors" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "daily_quotas" ADD FOREIGN KEY ("schedule_id") REFERENCES "doctor_schedules" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "bookings" ADD FOREIGN KEY ("user_id") REFERENCES "users" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "bookings" ADD FOREIGN KEY ("poli_id") REFERENCES "poliklinik" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "bookings" ADD FOREIGN KEY ("doctor_id") REFERENCES "doctors" ("id") DEFERRABLE INITIALLY IMMEDIATE;

ALTER TABLE "bookings" ADD FOREIGN KEY ("daily_quota_id") REFERENCES "daily_quotas" ("id") DEFERRABLE INITIALLY IMMEDIATE;
