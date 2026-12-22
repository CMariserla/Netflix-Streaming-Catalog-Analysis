CREATE OR REPLACE TABLE netflix.tmdb_lookup AS
SELECT * EXCEPT (rn)
FROM (
  SELECT 'film' AS type, match_key, genres, original_language, popularity,
         ROW_NUMBER() OVER (PARTITION BY match_key ORDER BY popularity DESC) AS rn
  FROM (
    SELECT LOWER(REGEXP_REPLACE(title, r'[^\p{L}\p{N}]', '')) AS match_key,
           genres, original_language, popularity
    FROM netflix.tmdb_movies_small
    WHERE SAFE_CAST(release_date AS DATE) <= CURRENT_DATE()
  )
)
WHERE rn = 1 AND match_key != '';
