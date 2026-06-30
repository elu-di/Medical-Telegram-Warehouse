-- assert_positive_views.sql
-- Ensure view counts are non-negative
select
    message_id,
    views
from {{ ref('stg_telegram_messages') }}
where views < 0
