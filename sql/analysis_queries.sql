-- QUERY 1, Viewing Concentration
WITH t AS (
  SELECT title, SUM(views) AS v
  FROM netflix.engagement_enriched
  WHERE period = '2026H1'
  GROUP BY title
),
r AS (
  SELECT v,
    SUM(v) OVER (ORDER BY v DESC, title ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) / SUM(v) OVER () AS cum_share,
    v / SUM(v) OVER () AS own_share
  FROM t
)
SELECT COUNT(*) AS total_titles,
       COUNTIF(cum_share - own_share < 0.5) AS titles_for_half_of_views,
       ROUND(COUNTIF(cum_share - own_share < 0.5) / COUNT(*), 3) AS share_of_titles_for_half
FROM r;

-- QUERY 2, Over-Index Ratio
WITH g AS (
  SELECT type, primary_genre AS genre,
         COUNT(*) AS titles,
         SUM(views) AS views,
         APPROX_QUANTILES(views, 100) AS q
  FROM netflix.engagement_enriched
  WHERE period = '2026H1' AND matched AND primary_genre IS NOT NULL
  GROUP BY type, genre
),
s AS (
  SELECT *,
    ROUND((views / SUM(views) OVER (PARTITION BY type)) / (titles / SUM(titles) OVER (PARTITION BY type)), 2) AS over_index
  FROM g
)
SELECT type, genre, titles, views,
       ROUND(views / titles) AS avg_views_per_title,
       q[OFFSET(25)] AS p25_views, q[OFFSET(50)] AS median_views, q[OFFSET(75)] AS p75_views,
       over_index
FROM s
WHERE titles >= 30
ORDER BY type, over_index DESC;

-- QUERY 3, Segementation
SELECT
  CASE
    WHEN release_date IS NULL THEN '3 Licensed (no Netflix date)'
    WHEN release_date >= DATE '2025-07-01' THEN '1 New original (last 12 months)'
    ELSE '2 Older original'
  END AS segment,
  COUNT(*) AS titles,
  SUM(views) AS views,
  ROUND(COUNT(*) / SUM(COUNT(*)) OVER (), 3) AS title_share,
  ROUND(SUM(views) / SUM(SUM(views)) OVER (), 3) AS view_share
FROM netflix.engagement_enriched
WHERE period = '2026H1'
GROUP BY segment
ORDER BY segment;

-- QUERY 4, Genre Growth (points)
WITH g AS (
  SELECT type, primary_genre AS genre, period, SUM(views) AS views
  FROM netflix.engagement_enriched
  WHERE matched AND primary_genre IS NOT NULL
  GROUP BY type, genre, period
),
s AS (
  SELECT *,
    views / SUM(views) OVER (PARTITION BY type, period) AS share
  FROM g
),
l AS (
  SELECT *,
    LAG(views) OVER (PARTITION BY type, genre ORDER BY period) AS prev_views,
    LAG(share) OVER (PARTITION BY type, genre ORDER BY period) AS prev_share
  FROM s
)
SELECT type, genre, views, prev_views,
       ROUND(SAFE_DIVIDE(views - prev_views, prev_views), 3) AS growth,
       ROUND((share - prev_share) * 100, 2) AS share_change_pts
FROM l
WHERE period = '2026H1' AND prev_views IS NOT NULL
ORDER BY share_change_pts DESC;
