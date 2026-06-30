with messages as (
    select * from {{ ref('stg_telegram_messages') }}
)

select
    message_id,
    md5(channel_name) as channel_key,
    to_char(message_date, 'YYYYMMDD')::integer as date_key,
    message_text,
    message_length,
    views as view_count,
    forwards as forward_count,
    has_media as has_image_flag
from messages
