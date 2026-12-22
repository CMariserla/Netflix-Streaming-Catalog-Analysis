CREATE OR REPLACE TABLE netflix.engagement_enriched AS
SELECT
  e.*,
  l.genres,
  TRIM(SPLIT(l.genres, ',')[SAFE_OFFSET(0)]) AS primary_genre,
  l.original_language,
  e.release_date IS NOT NULL AS is_original_proxy,
  l.match_key IS NOT NULL AS matched
FROM (
  SELECT *, LOWER(REGEXP_REPLACE(base_title, r'[^\p{L}\p{N}]', '')) AS match_key
  FROM netflix.engagement_typed
  WHERE type = 'film'
) e
LEFT JOIN netflix.tmdb_lookup l
  ON e.type = l.type AND e.match_key = l.match_key;
