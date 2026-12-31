# Netflix Streaming Film Catalog Analysis (Q3+Q4 2025 and Q1+Q2 2026)

**Chandrahas Mariserla**

## In Summary
I combined Netflix’s engagement reports with TMDB genre data in BigQuery, cleaned type and formatting issues, and measured where viewing concentrates. I used an over-index ratio, share of views divided by share of titles, to find genres that outperform their weight, then built a Google Sheets scenario model with low, base and high cases to size the upside of adding titles. I documented the data issues and match rate so a reader knows how far to trust it.

## Recommendations Based on Analysis

**Situation:** Netflix’s two latest engagement reports cover 10,685 film titles and 26,798,000,000 views. Among these titles, for ‘2025H2’ (the second half of 2025, 8,721 titles) viewing is concentrated: 406 titles (about 4.7% of all titles) drive 50% of total viewership. For ‘2026H1’ (the first half of 2026, 9,174 titles), viewing is concentrated: 474 titles (about 5.2% of all titles) drive 50% of total viewership.

**Question: Which kinds of film titles should the content team add to grow viewing?**

**Solution:** Add fewer, higher-quality titles in genres that over-deliver, rather than many average ones, because a small set of hits carries the catalog. Adventure has an over-delivery index of 2.17 (about 6.7% of 2026H1 genre-matched views from about 3.1% of titles, across 242 Adventure titles) and is gaining share, indicating potential for growth. A modest slate of about 20 Adventure films could add roughly 0.8M to 42M net new views (base case about 7.7M) based on 2026H1 performance. That is about 0.006% to 0.324% of all 2026H1 film viewing (base case 0.059%) and about 0.1% to 5.1% of Adventure’s own viewing (base case 0.9%).

## Additional Findings
* **Content age and source:** In 2026H1, new originals (released in the last 12 months) were 2.3% of titles but 19.0% of views, about 8 times their weight and roughly 11 million views per title. Older originals were 18.4% of titles and 21.0% of views (about 1.6 million per title), and licensed titles were 79.2% of titles but 60.0% of views (about 1.1 million per title). Licensed titles are inferred from a blank release date.
* **Genre trend:** From 2025H2 to 2026H1, Adventure gained 2.43 points of share of film views (views up 47%, from 560M to 825M), followed by Drama (+1.87) and Action (+1.39). Fantasy (-2.53), Romance (-2.46) and Comedy (-1.57) lost the most share.

## Method
Utilized a model in Google Sheets pulling data from queries in BigQuery on the `netflix.engagement_enriched` table, created by merging Netflix’s publicly available engagement reports with a TMDB movies dataset, then cleaning and shaping the data. Titles were matched across the two datasets using normalized title keys (lowercase, punctuation and trailing years removed), keeping the most popular TMDB record per key. I used Claude to help write and optimize the SQL queries, and I checked the outputs myself, including title counts and the match rate. 

The queries cover:
* Viewing concentration
* Genres that over-deliver (the over-index ratio)
* Segmentation of content into new, older and licensed titles
* Genre growth between half-years

The scenario model estimates net new views as: `titles added x views per title (25th percentile, median and 75th percentile of Adventure films) x a new-title performance factor x (1 - cannibalization rate)`, divided by total 2026H1 film views.

## Caveats
The analysis covers films only. Titles with a matched TMDB genre account for about 95% of 2026H1 film views, so genre findings cover matched titles only; unmatched titles remain in the concentration analysis. Licensed titles are inferred from a missing release date in the engagement data. The new-title performance factor (70% to 100% of the typical Adventure title) and the cannibalization rate (30% to 70% of new views taken from other titles) are assumptions, not measured values. Lift estimates are scenarios, not forecasts, and rest on only two half-years of data.

## Scope
Film titles; recommendation based on 2026H1 data, with 2025H2 used for comparison.

<img width="991" height="368" alt="image" src="https://github.com/user-attachments/assets/f877f594-1cc6-4f94-a3ee-4ef02e383f49" />

*Google Sheets 'model', for reference*
