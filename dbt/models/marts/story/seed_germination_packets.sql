-- seed_germination_packets: Exhibit 2 story table. One row per simulated packet.
-- SYNTHETIC. Parquet on DuckDB for R; a table on other warehouses.

-- Config notes (kept out here because SQL comments can't go inside the braces):
--   materialized: on DuckDB, write a Parquet file that R reads directly;
--                 on Fabric/Snowflake (February), build an ordinary table. No forked SQL.
--   location:     relative to where dbt runs (the dbt\ folder), like the profile's db path.

{{ config(
    materialized = ('external' if target.type == 'duckdb' else 'table'),
    location = '../data/processed/seed_germination_packets.parquet'
) }}

select
     packet_key,
     packet_size,
     packet_id,
     seeds_germinated,
     germination_rate
from {{ ref('stg_sim__seed_germination') }}