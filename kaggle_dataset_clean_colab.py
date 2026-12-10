#python code ran in colab to minimize/limit data from TMDB datset to help load into BigQuery. ran as separate sells after each break.
!pip install -q kagglehub
import kagglehub, glob, os

movies_dir = kagglehub.dataset_download("asaniczka/tmdb-movies-dataset-2023-930k-movies")
tv_dir = kagglehub.dataset_download("asaniczka/full-tmdb-tv-shows-dataset-2023-150k-shows")

movies_csv = glob.glob(os.path.join(movies_dir, "*.csv"))[0]
tv_csv = glob.glob(os.path.join(tv_dir, "*.csv"))[0]
print(movies_csv, tv_csv)

######

import pandas as pd
print(pd.read_csv(movies_csv, nrows=0).columns.tolist())
print(pd.read_csv(tv_csv, nrows=0).columns.tolist())

######

def trim(path, wanted, date_col, out_name):
    cols = [c for c in wanted if c in pd.read_csv(path, nrows=0).columns]
    df = pd.read_csv(path, usecols=cols, low_memory=False)
    df[date_col] = pd.to_datetime(df[date_col], errors="coerce")
    df = df[df[date_col] >= "2010-01-01"].drop_duplicates(subset="id")
    df.to_csv(out_name, index=False)
    print(out_name, len(df), "rows,", round(os.path.getsize(out_name) / 1e6, 1), "MB")

trim(movies_csv,
     ["id", "title", "original_title", "release_date", "genres", "original_language",
      "production_countries", "runtime", "popularity", "vote_average", "vote_count"],
     "release_date", "tmdb_movies_small.csv")

trim(tv_csv,
     ["id", "name", "original_name", "first_air_date", "genres", "original_language",
      "origin_country", "number_of_seasons", "networks", "popularity", "vote_average", "vote_count"],
     "first_air_date", "tmdb_tv_small.csv")

######

from google.colab import files
files.download("tmdb_movies_small.csv")
files.download("tmdb_tv_small.csv")
