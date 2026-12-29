-- Relational schema recovered from the original academic project report.

CREATE TABLE IF NOT EXISTS "Osalejad" (
    "id" serial NOT NULL UNIQUE,
    "Eesnimi" varchar(100) NOT NULL,
    "Perenimi" varchar(100) NOT NULL,
    "Isikukood" varchar(11) NOT NULL UNIQUE,
    "Sugu" varchar(1),
    PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Turniirid" (
    "id" serial NOT NULL UNIQUE,
    "Nimetus" varchar(150) NOT NULL,
    "Asukoht" varchar(200),
    "Alguskuupaev" date NOT NULL,
    "Loppkuupaev" date,
    PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Voorud" (
    "id" serial NOT NULL UNIQUE,
    "Tyyp" varchar(30) NOT NULL,
    "Ala_id" integer NOT NULL,
    "Formaat" varchar(3) NOT NULL,
    "Turniir_id" integer NOT NULL,
    PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Osalused" (
    "id" serial NOT NULL UNIQUE,
    "Osaleja_id" integer NOT NULL,
    "Tulemus" numeric(8,2),
    "Voor_id" integer NOT NULL,
    "Staatus" varchar(3),
    PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Alad" (
    "id" serial NOT NULL UNIQUE,
    "Nimetus" varchar(30) NOT NULL UNIQUE,
    PRIMARY KEY ("id")
);

CREATE TABLE IF NOT EXISTS "Katsed" (
    "id" serial NOT NULL UNIQUE,
    "Osalus_id" integer NOT NULL,
    "Aeg" numeric(8,2),
    "Staatus" varchar(3),
    "Katse_nr" smallint NOT NULL,
    "Karistus" numeric(4,2),
    PRIMARY KEY ("id")
);

ALTER TABLE "Voorud" ADD CONSTRAINT "Voorud_fk2" FOREIGN KEY
("Ala_id") REFERENCES "Alad"("id");

ALTER TABLE "Voorud" ADD CONSTRAINT "Voorud_fk4" FOREIGN KEY
("Turniir_id") REFERENCES "Turniirid"("id");

ALTER TABLE "Osalused" ADD CONSTRAINT "Osalused_fk1" FOREIGN KEY
("Osaleja_id") REFERENCES "Osalejad"("id");

ALTER TABLE "Osalused" ADD CONSTRAINT "Osalused_fk3" FOREIGN KEY
("Voor_id") REFERENCES "Voorud"("id");

ALTER TABLE "Katsed" ADD CONSTRAINT "Katsed_fk1" FOREIGN KEY
("Osalus_id") REFERENCES "Osalused"("id");

ALTER TABLE "Osalused" ADD CONSTRAINT
"Osalused_unique_osaleja_voor" UNIQUE ("Osaleja_id", "Voor_id");

ALTER TABLE "Voorud" ADD CONSTRAINT
"Voorud_unique_turniir_ala_tyyp" UNIQUE ("Turniir_id", "Ala_id",
"Tyyp");

ALTER TABLE "Katsed" ADD CONSTRAINT "Katsed_unique_osalus_katse"
UNIQUE ("Osalus_id", "Katse_nr");
