with source as (
    select * from {{ source('raw', 'telegram_messages') }}
)

select
    cast(message_id as integer) as message_id,
    cast(channel_name as varchar) as channel_name,
    cast(message_date as timestamp) as message_date,
    cast(message_text as varchar) as message_text,
    cast(has_media as boolean) as has_media,
    cast(image_path as varchar) as image_path,
    coalesce(cast(views as integer), 0) as views,
    coalesce(cast(forwards as integer), 0) as forwards,
    length(message_text) as message_length
from source
where message_id is not null
