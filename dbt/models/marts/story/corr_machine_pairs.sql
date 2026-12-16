-- dbt/models/marts/story/corr_machine_pairs.sql
-- Story mart for Exhibit 3: every pair plus its t statistic, ready for R.
-- Same config() block as the other story marts: Parquet locally, a table in the cloud.
{{ config(
    materialized = ('external' if target.type == 'duckdb' else 'table'),
    location = '../data/processed/corr_machine_pairs.parquet'
) }}

select
    kind,
    series_a,
    series_b,
    n_years,
    r,
    abs(r) as abs_r,                               -- strength, ignoring direction
    -- t statistic: how far r is from 0, in units of its chance wobble.
    -- t = r * sqrt((n - 2) / (1 - r^2)). R turns t into a p-value (SQL has no t-distribution).
    -- The cast stops integer maths on any engine (the Week 4 trap).
    r * sqrt(
        cast(n_years - 2 as double precision) / (1 - power(r, 2))
    ) as t_stat
from {{ ref('stg_sim__corr_machine_pairs') }}