# Automated job postings pipeline - dbt + DUCKDB

![dbt pipeline diagram](img/dbt_pipeline.png)

A public dbt + DuckDB pipeline over 700K real job postings. Rebuilt and republished automatically on every push. 

- Models the data into tested, documented insights marts
- Publishes the doc sites and finished warehouse - open to anyone, no credentials
- Runs itself on GitHub Actions every Monday

> ** V1 of this pipeline** - everything is on DuckDB. V2 will be on Databricks. 

| What I Built | How I Implemented | Where to Look |
|---|---|---|
| **dbt pipeline** | sources → cleaned model → insight marts | `analytics/models/` |
| **Data tests** | `unique` / `not_null` on every mart grain | `schema.yml` |
| **Hosted dbt docs** | lineage, descriptions, column tests | [Live docs site](#) |
| **Public CI** | build + test + publish on every push | [Actions workflow](#) |
| **Environments** | local `dev` vs CI `prod` targets | `ci/profiles.yml` |
| **Published warehouse** | one `ATTACH`, queryable by anyone | [Query it](#) |

And the dbt features doing the work:

| dbt Feature | How I Used It |
|---|---|
| Declared sources (no hardcoded paths in SQL) | [`sources.yml`](#) + `source('raw', 'job_postings')` |
| Model dependencies | `ref()` everywhere downstream; dbt resolves order and parallelism |
| Materializations | project default `table`; staging override to `view` |
| Data tests | `unique` / `not_null` on mart grains in [`schema.yml`](#) |
| Environments | local `dev` vs CI `prod` targets ([`ci/profiles.yml`](#)) |

`dbt build` compiles SQL, materializes models, and fails the run if any test fails — same command locally and in CI.

## 🚀 Production

GitHub Actions runs the whole pipeline — no laptop required: [`.github/workflows/dbt_build.yml`](#)

| Trigger | What happens |
|---|---|
| Push to `main` | Full rebuild |
| Weekly (Monday) | Scheduled rebuild — pipeline stays fresh |
| Manual (`workflow_dispatch`) | Run button in the Actions UI |

On each run, Actions:

1. Installs deps with `uv`
2. Downloads raw parquet
3. Runs `dbt build` with the committed CI profile (prod)
4. Publishes `prod.duckdb` as a GitHub Release asset

The badge at the top of this README links to the latest runs.

## 🦆 Query the published warehouse

No clone required. [Install DuckDB](https://duckdb.org/docs/installation/) (`brew install duckdb`), then from a `duckdb` session:

```sql
INSTALL httpfs;
LOAD httpfs;

ATTACH 'raw/data/*.parquet' AS jobs;
USE jobs;
SHOW TABLES;

SELECT * FROM top_locations;
SELECT * FROM monthly_summary;
```

> The short link is just a convenience — the database itself lives at the release asset URL, which works in `ATTACH` directly (use this form in your own README):
>
> `https://github.com/mareim/dbt_Analytics_Engineering_Course/releases/download/warehouse/prod.duckdb`