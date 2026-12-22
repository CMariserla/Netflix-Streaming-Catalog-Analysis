CREATE OR REPLACE TABLE netflix.tmdb_lookup AS
WITH m AS (
  SELECT 'film' AS type,
         LOWER(REGEXP_REPLACE(title, r'[^\p{L}\p{N}]', '')) AS match_key,
         genres, original_language, popularity
  FROM netflix.tmdb_movies_small
  WHERE SAFE_CAST(release_date AS DATE) <= CURRENT_DATE()
),
t AS (
  SELECT 'tv' AS type,
         LOWER(REGEXP_REPLACE(name, r'[^\p{L}\p{N}]', '')) AS match_key,
         genres, original_language, popularity
  FROM netflix.tmdb_tv_small
  WHERE SAFE_CAST(first_air_date AS DATE) <= CURRENT_DATE()
)
SELECT * EXCEPT (rn)
FROM (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY type, match_key ORDER BY popularity DESC) AS rn
  FROM (SELECT * FROM m UNION ALL SELECT * FROM t)
)
WHERE rn = 1 AND match_key != '';
