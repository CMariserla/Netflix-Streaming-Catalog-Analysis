!pip install -q duckdb
import duckdb, glob, os, kagglehub
from google.colab import files

new_dir = kagglehub.dataset_download("alanvourch/tmdb-movies-daily-updates")
new_csv = glob.glob(os.path.join(new_dir, "*.csv"))[0]

duckdb.sql(f"""
COPY (
  SELECT id, title, original_title, release_date, genres, original_language,
         production_countries, runtime, popularity, vote_average, vote_count
  FROM read_csv('{new_csv}', header=true, all_varchar=true, ignore_errors=true)
  WHERE TRY_CAST(release_date AS DATE) >= DATE '2010-01-01'
  QUALIFY ROW_NUMBER() OVER (PARTITION BY id ORDER BY TRY_CAST(popularity AS DOUBLE) DESC) = 1
) TO 'tmdb_movies_small.csv' (HEADER, DELIMITER ',')
""")

print(round(os.path.getsize("tmdb_movies_small.csv") / 1e6, 1), "MB")
print(duckdb.sql("SELECT COUNT(*) AS n FROM read_csv('tmdb_movies_small.csv')").fetchall())
files.download("tmdb_movies_small.csv")
