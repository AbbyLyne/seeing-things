-- dbt/models/staging/sim/stg_sim__corr_machine_pairs.sql
-- One row per pair of chance-only series. SYNTHETIC.
-- Staging = tidy and type the raw file; no maths yet.
-- r uses double precision, NOT dbt.type_float(): on DuckDB that becomes a 32-bit
-- FLOAT (about 7 digits). double precision is 64-bit on DuckDB, Snowflake and Fabric.

select
    cast(kind as {{ dbt.type_string() }})   as kind,       -- 'white_noise' or 'random_walk'
    cast(series_a as {{ dbt.type_int() }})  as series_a,   -- always the smaller number of the pair
    cast(series_b as {{ dbt.type_int() }})  as series_b,
    cast(n_years as {{ dbt.type_int() }})   as n_years,    -- points behind each r (30)
    cast(r as double precision)             as r           -- Pearson correlation, -1 to 1
from {{ source('sim', 'corr_machine_pairs') }}