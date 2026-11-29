-- Fails if any rate is outside 0 to 1, or doesn't match its own counts.
-- Catches a silent integer division (rate 0) and a divide-by-zero (inf) as well.
select packet_key, packet_size, seeds_germinated, germination_rate
from {{ ref('seed_germination_packets') }}
where germination_rate < 0
   or germination_rate > 1
   or abs(germination_rate * packet_size - seeds_germinated) > 0.001