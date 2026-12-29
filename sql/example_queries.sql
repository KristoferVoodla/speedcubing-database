-- Example queries after loading sample_data.sql.
-- IDs are 1-based when initialized in a fresh database.
SELECT * FROM f_osaleja_tulemused(1);             -- Competitor history
SELECT * FROM f_ala_parimad(1);                    -- Top five round results
SELECT * FROM f_ala_parimad_yksiktulemused(1);     -- Top five single attempts
SELECT * FROM f_vooru_edetabel(1);                 -- 3x3 final leaderboard
