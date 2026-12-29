-- Original PL/pgSQL procedures, with formatting restored from the PDF.

CREATE OR REPLACE PROCEDURE sp_lisa_osaleja(
    a_eesnimi varchar,
    a_perenimi varchar,
    a_isikukood varchar,
    a_sugu varchar
)
LANGUAGE plpgsql
AS $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM "Osalejad"
        WHERE "Isikukood" = a_isikukood
    ) THEN
        RAISE NOTICE 'Sellise isikukoodiga osaleja on juba olemas!';
    ELSE
        INSERT INTO "Osalejad" ("Eesnimi", "Perenimi", "Isikukood",
        "Sugu")
        VALUES (a_eesnimi, a_perenimi, a_isikukood, a_sugu);

        RAISE NOTICE 'Tabelisse lisati uus osaleja: % %', a_eesnimi,
a_perenimi;
    END IF;
END;
$$;

CREATE OR REPLACE PROCEDURE sp_lisa_katse(a_osalus_id integer, a_aeg numeric,
a_staatus varchar, a_katse_nr integer, a_karistus numeric)
LANGUAGE plpgsql
AS $$
DECLARE
    formaat varchar;
    katsete_arv integer;
    dnf_arv integer;
    vajalik_arv integer;
    tulemus numeric(8,2);
BEGIN
    IF NOT EXISTS (
        SELECT 1
        FROM "Osalused"
        WHERE "id" = a_osalus_id
    ) THEN
        RAISE EXCEPTION 'Sellist osalust ei ole olemas!';
    END IF;
    IF a_staatus IN ('DNS', 'DSQ') THEN
        INSERT INTO "Katsed" ("Osalus_id", "Aeg", "Staatus", "Katse_nr",
        "Karistus")
        VALUES (a_osalus_id, NULL, a_staatus, a_katse_nr, 0);
        UPDATE "Osalused"
        SET "Tulemus" = NULL, "Staatus" = a_staatus
        WHERE "id" = a_osalus_id;
        RAISE NOTICE 'Osalus märgiti staatusega %.', a_staatus;
        RETURN;
    END IF;
    INSERT INTO "Katsed" ("Osalus_id", "Aeg", "Staatus", "Katse_nr", "Karistus")
    VALUES (a_osalus_id, a_aeg, a_staatus, a_katse_nr, COALESCE(a_karistus, 0));
    SELECT v."Formaat"
    INTO formaat
    FROM "Osalused" o
    JOIN "Voorud" v ON o."Voor_id" = v."id"
    WHERE o."id" = a_osalus_id;
    vajalik_arv :=
        CASE
            WHEN formaat = 'Ao5' THEN 5
            WHEN formaat = 'Mo3' THEN 3
            WHEN formaat = 'Bo3' THEN 3
            ELSE NULL
        END;
    SELECT COUNT(*)
    INTO katsete_arv
    FROM "Katsed"
    WHERE "Osalus_id" = a_osalus_id;
    IF katsete_arv < vajalik_arv THEN
        UPDATE "Osalused"
        SET "Tulemus" = NULL
        WHERE "id" = a_osalus_id;
        RAISE NOTICE 'Katse lisatud.';
        RETURN;
    END IF;
    SELECT COUNT(*)
    INTO dnf_arv
    FROM "Katsed"
    WHERE "Osalus_id" = a_osalus_id
    AND "Staatus" = 'DNF';
    IF formaat = 'Ao5' THEN
        IF dnf_arv >= 2 THEN
            UPDATE "Osalused"
            SET "Tulemus" = NULL,
                "Staatus" = 'DNF'
            WHERE "id" = a_osalus_id;
        ELSE
            SELECT ROUND(AVG(loplik_aeg), 2)
            INTO tulemus
            FROM (
                SELECT "Aeg" + COALESCE("Karistus", 0) AS loplik_aeg
                FROM "Katsed"
                WHERE "Osalus_id" = a_osalus_id
                    AND "Staatus" = 'OK'
                ORDER BY loplik_aeg
                OFFSET 1
                LIMIT 3
            ) ajad;
            UPDATE "Osalused"
            SET "Tulemus" = tulemus, "Staatus" = 'OK'
            WHERE "id" = a_osalus_id;
        END IF;
    ELSIF formaat = 'Mo3' THEN
        IF dnf_arv > 0 THEN
            UPDATE "Osalused"
            SET "Tulemus" = NULL, "Staatus" = 'DNF'
            WHERE "id" = a_osalus_id;
        ELSE
            SELECT ROUND(AVG("Aeg" + COALESCE("Karistus", 0)), 2)
            INTO tulemus
            FROM "Katsed"
            WHERE "Osalus_id" = a_osalus_id AND "Staatus" = 'OK';
            UPDATE "Osalused"
            SET "Tulemus" = tulemus, "Staatus" = 'OK'
            WHERE "id" = a_osalus_id;
        END IF;
    ELSIF formaat = 'Bo3' THEN
        SELECT MIN("Aeg" + COALESCE("Karistus", 0))
        INTO tulemus
        FROM "Katsed"
        WHERE "Osalus_id" = a_osalus_id AND "Staatus" = 'OK';
        IF tulemus IS NULL THEN
            UPDATE "Osalused"
            SET "Tulemus" = NULL, "Staatus" = 'DNF'
            WHERE "id" = a_osalus_id;
        ELSE
            UPDATE "Osalused"
            SET "Tulemus" = tulemus, "Staatus" = 'OK'
            WHERE "id" = a_osalus_id;
        END IF;
    END IF;
    RAISE NOTICE 'Katse lisatud ning lõpptulemus arvutatud.';
END;
$$;
