# Medical Data Warehouse Pipeline (Interim Submission)

This repository contains the interim deliverable for the Kara Solutions Data Product.

## 1. Task 1: Data Scraping and Collection
A scraper was created in `src/scraper.py` using Telethon. Since the production pipeline requires keys, there is a fallback mock function that safely populates the Data Lake into JSON files in partitioned directories: `data/raw/telegram_messages/YYYY-MM-DD/channel_name.json`.
Images are set to be downloaded under `data/raw/images/<channel_name>`.

### Data Lake Structure
The data lake is structured hierarchically by source (telegram_messages and images), date partitioned, to allow for scalable ELT processing.
```
data/
└── raw/
    ├── images/
    │   ├── CheMed/
    │   ├── Lobelia_Cosmetics/
    │   └── Tikvah_Pharma/
    └── telegram_messages/
        └── 2026-06-30/
            ├── CheMed.json
            ├── Lobelia_Cosmetics.json
            └── Tikvah_Pharma.json
```

## 2. Task 2: Data Modeling and Transformation
The DBT project `medical_warehouse` transforms this raw JSON data into a relational PostgreSQL structure containing Staging and Mart models.

### Star Schema Diagram
The dimension and fact tables are related as follows:

```mermaid
erDiagram
    fct_messages {
        int message_id PK
        string channel_key FK
        int date_key FK
        string message_text
        int message_length
        int view_count
        int forward_count
        boolean has_image_flag
    }
    dim_channels {
        string channel_key PK
        string channel_name
        string channel_type
        date first_post_date
        date last_post_date
        int total_posts
        int avg_views
    }
    dim_dates {
        int date_key PK
        date full_date
        int day_of_week
        string day_name
        boolean is_weekend
    }
    
    dim_channels ||--o{ fct_messages : "channel_key"
    dim_dates ||--o{ fct_messages : "date_key"
```

### Data Quality Issues & Resolution
- **Missing or Negative Views**: Implemented coalesce functions in staging (`stg_telegram_messages`) to handle null views by defaulting to 0. A custom data test (`assert_positive_views.sql`) enforces that views can never be negative.
- **Handling Free-Text & Null Messages**: Null check ensures no completely empty messages are recorded in staging, filtering out deleted posts.
- **Foreign Key Integrity**: Enforced via `relationships` tests defined in the `schema.yml`.

## How to execute interim deliverables
1. **Scrape**: `python src/scraper.py`
2. **Transform**: 
   `cd medical_warehouse && dbt deps`
   `dbt seed`
   `dbt run`
   `dbt test`
