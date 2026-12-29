-- Original PL/pgSQL reporting functions, with formatting restored from the PDF.

CREATE OR REPLACE FUNCTION f_osaleja_tulemused(a_osaleja_id integer)
RETURNS TABLE (
    turniir varchar,
    ala varchar,
    voor varchar,
    formaat varchar,
    tulemus numeric,
    staatus varchar
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT t."Nimetus", a."Nimetus", v."Tyyp", v."Formaat", o."Tulemus",
        o."Staatus"
    FROM "Osalused" o
    JOIN "Voorud" v ON o."Voor_id" = v."id"
    JOIN "Turniirid" t ON v."Turniir_id" = t."id"
    JOIN "Alad" a ON v."Ala_id" = a."id"
    WHERE o."Osaleja_id" = a_osaleja_id
    ORDER BY t."Alguskuupaev", a."Nimetus", v."Tyyp";
END;
$$;

CREATE OR REPLACE FUNCTION f_ala_parimad(a_ala_id integer)
RETURNS TABLE (
    osaleja text,
    turniir varchar,
    voor varchar,
    tulemus numeric,
    staatus varchar
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        os."Eesnimi" || ' ' || os."Perenimi" AS osaleja,
        t."Nimetus" AS turniir,
        v."Tyyp" AS voor,
        o."Tulemus",
        o."Staatus"
    FROM "Osalused" o
    JOIN "Osalejad" os ON o."Osaleja_id" = os."id"
    JOIN "Voorud" v ON o."Voor_id" = v."id"
    JOIN "Turniirid" t ON v."Turniir_id" = t."id"
    WHERE v."Ala_id" = a_ala_id
        AND o."Staatus" = 'OK'
    ORDER BY o."Tulemus" ASC
    LIMIT 5;
END;
$$;

CREATE OR REPLACE FUNCTION f_ala_parimad_yksiktulemused(a_ala_id integer)
RETURNS TABLE (
    osaleja text,
    turniir varchar,
    voor varchar,
    katse_nr smallint,
    yksiktulemus numeric,
    staatus varchar
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        os."Eesnimi" || ' ' || os."Perenimi" AS osaleja,
        t."Nimetus" AS turniir,
        v."Tyyp" AS voor,
        k."Katse_nr",
        k."Aeg" + COALESCE(k."Karistus", 0) AS yksiktulemus,
        k."Staatus"
    FROM "Katsed" k
    JOIN "Osalused" o ON k."Osalus_id" = o."id"
    JOIN "Osalejad" os ON o."Osaleja_id" = os."id"
    JOIN "Voorud" v ON o."Voor_id" = v."id"
    JOIN "Turniirid" t ON v."Turniir_id" = t."id"
    WHERE v."Ala_id" = a_ala_id
        AND k."Staatus" = 'OK'
    ORDER BY yksiktulemus ASC
    LIMIT 5;
END;
$$;

CREATE OR REPLACE FUNCTION f_vooru_edetabel(a_voor_id integer)
RETURNS TABLE (
    osaleja text,
    tulemus numeric,
    staatus varchar
)
LANGUAGE plpgsql
AS $$
BEGIN
    RETURN QUERY
    SELECT
        os."Eesnimi" || ' ' || os."Perenimi" AS osaleja, o."Tulemus", o."Staatus"
    FROM "Osalused" o
    JOIN "Osalejad" os ON o."Osaleja_id" = os."id"
    WHERE o."Voor_id" = a_voor_id
    ORDER BY o."Tulemus" ASC NULLS LAST;
END;
$$;
