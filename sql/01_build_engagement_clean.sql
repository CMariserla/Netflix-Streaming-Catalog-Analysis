CREATE OR REPLACE TABLE netflix.engagement_clean AS
SELECT '2026H1' AS period, 'tv' AS type, * FROM netflix.engagement_2026h1_tv
UNION ALL SELECT '2026H1', 'film', * FROM netflix.engagement_2026h1_film
UNION ALL SELECT '2025H2', 'tv', * FROM netflix.engagement_2025h2_tv
UNION ALL SELECT '2025H2', 'film', * FROM netflix.engagement_2025h2_film;
-- merge tbales into one (film, tv, both time periods)

SELECT period, type,
  COUNT(*) AS titles,
  SUM(SAFE_CAST(REPLACE(CAST(views AS STRING), ',', '') AS INT64)) AS total_views
FROM netflix.engagement_clean
GROUP BY period, type
ORDER BY period, type;
-- convert text to numbers (query required as BigQuery ingested the table as text)
