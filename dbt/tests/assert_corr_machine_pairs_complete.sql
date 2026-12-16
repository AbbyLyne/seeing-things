-- dbt/tests/assert_corr_machine_pairs_complete.sql
-- Singular test: returns rows only when something is wrong (0 rows = PASS).
-- Each kind must hold every pair of 200 series exactly once: 200 choose 2 = 19,900.
-- Checks the count, duplicates, backwards pairs and impossible correlations in one go.

with per_kind as (
    select
        kind,
        count(*)                                        as n_pairs,
        count(distinct series_a * 1000 + series_b)      as n_distinct_pairs,  -- 1000 > 200, so each pair gets its own number
        sum(case when series_a >= series_b then 1 else 0 end) as n_backwards,
        sum(case when r < -1 or r > 1 then 1 else 0 end)       as n_impossible_r
    from {{ ref('stg_sim__corr_machine_pairs') }}
    group by kind
)

select *
from per_kind
where n_pairs != 19900
   or n_distinct_pairs != n_pairs
   or n_backwards > 0
   or n_impossible_r > 0