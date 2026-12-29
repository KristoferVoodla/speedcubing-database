-- Synthetic demo data, added for the portfolio. No real competitors or IDs.
-- Run once in a new database after schema.sql, procedures.sql and functions.sql.
BEGIN;

DO $$
DECLARE
    tournament_id integer;
    event_3x3 integer;
    event_6x6 integer;
    event_3x3_blind integer;
    round_ao5 integer;
    round_mo3 integer;
    round_bo3 integer;
    competitor_a integer;
    competitor_b integer;
    competitor_c integer;
    participation_a integer;
    participation_b integer;
    participation_c integer;
    participation_d integer;
BEGIN
    CALL sp_lisa_osaleja('Demo', 'A', 'DEMO0000001', 'M');
    CALL sp_lisa_osaleja('Demo', 'B', 'DEMO0000002', 'F');
    CALL sp_lisa_osaleja('Demo', 'C', 'DEMO0000003', 'M');

    SELECT "id" INTO competitor_a FROM "Osalejad" WHERE "Isikukood" = 'DEMO0000001';
    SELECT "id" INTO competitor_b FROM "Osalejad" WHERE "Isikukood" = 'DEMO0000002';
    SELECT "id" INTO competitor_c FROM "Osalejad" WHERE "Isikukood" = 'DEMO0000003';

    INSERT INTO "Turniirid" ("Nimetus", "Asukoht", "Alguskuupaev", "Loppkuupaev")
    VALUES ('Demo Open', 'Demo venue', '2026-01-10', '2026-01-10')
    RETURNING "id" INTO tournament_id;

    INSERT INTO "Alad" ("Nimetus") VALUES ('3x3') RETURNING "id" INTO event_3x3;
    INSERT INTO "Alad" ("Nimetus") VALUES ('6x6') RETURNING "id" INTO event_6x6;
    INSERT INTO "Alad" ("Nimetus") VALUES ('3x3 Blindfolded') RETURNING "id" INTO event_3x3_blind;

    INSERT INTO "Voorud" ("Tyyp", "Ala_id", "Formaat", "Turniir_id")
    VALUES ('Final', event_3x3, 'Ao5', tournament_id)
    RETURNING "id" INTO round_ao5;

    INSERT INTO "Voorud" ("Tyyp", "Ala_id", "Formaat", "Turniir_id")
    VALUES ('Final', event_6x6, 'Mo3', tournament_id)
    RETURNING "id" INTO round_mo3;

    INSERT INTO "Voorud" ("Tyyp", "Ala_id", "Formaat", "Turniir_id")
    VALUES ('Final', event_3x3_blind, 'Bo3', tournament_id)
    RETURNING "id" INTO round_bo3;

    INSERT INTO "Osalused" ("Osaleja_id", "Voor_id")
    VALUES (competitor_a, round_ao5) RETURNING "id" INTO participation_a;

    INSERT INTO "Osalused" ("Osaleja_id", "Voor_id")
    VALUES (competitor_b, round_ao5) RETURNING "id" INTO participation_b;

    INSERT INTO "Osalused" ("Osaleja_id", "Voor_id")
    VALUES (competitor_c, round_mo3) RETURNING "id" INTO participation_c;

    INSERT INTO "Osalused" ("Osaleja_id", "Voor_id")
    VALUES (competitor_a, round_bo3) RETURNING "id" INTO participation_d;

    -- Ao5: adjusted times 12.50, 12.20, 12.80, 12.10, 14.40.
    -- The middle three average to 12.50 seconds.
    CALL sp_lisa_katse(participation_a, 12.50, 'OK', 1, 0);
    CALL sp_lisa_katse(participation_a, 12.20, 'OK', 2, 0);
    CALL sp_lisa_katse(participation_a, 12.80, 'OK', 3, 0);
    CALL sp_lisa_katse(participation_a, 12.10, 'OK', 4, 0);
    CALL sp_lisa_katse(participation_a, 12.40, 'OK', 5, 2);

    -- Ao5: 10, 11, 12, 13, 14 -> 12.00.
    CALL sp_lisa_katse(participation_b, 10.00, 'OK', 1, 0);
    CALL sp_lisa_katse(participation_b, 11.00, 'OK', 2, 0);
    CALL sp_lisa_katse(participation_b, 12.00, 'OK', 3, 0);
    CALL sp_lisa_katse(participation_b, 13.00, 'OK', 4, 0);
    CALL sp_lisa_katse(participation_b, 14.00, 'OK', 5, 0);

    -- Mo3: 120, 126, 129 -> 125.00.
    CALL sp_lisa_katse(participation_c, 120.00, 'OK', 1, 0);
    CALL sp_lisa_katse(participation_c, 126.00, 'OK', 2, 0);
    CALL sp_lisa_katse(participation_c, 129.00, 'OK', 3, 0);

    -- Bo3: best valid attempt -> 55.00.
    CALL sp_lisa_katse(participation_d, 55.00, 'OK', 1, 0);
    CALL sp_lisa_katse(participation_d, 60.00, 'OK', 2, 0);
    CALL sp_lisa_katse(participation_d, NULL, 'DNF', 3, 0);

    -- Executable checks for the synthetic example; a failure rolls back the demo.
    IF (SELECT "Tulemus" FROM "Osalused" WHERE "id" = participation_a) IS DISTINCT FROM 12.50
        OR (SELECT "Tulemus" FROM "Osalused" WHERE "id" = participation_b) IS DISTINCT FROM 12.00
        OR (SELECT "Tulemus" FROM "Osalused" WHERE "id" = participation_c) IS DISTINCT FROM 125.00
        OR (SELECT "Tulemus" FROM "Osalused" WHERE "id" = participation_d) IS DISTINCT FROM 55.00 THEN
        RAISE EXCEPTION 'Unexpected demo results';
    END IF;
END;
$$;

COMMIT;
