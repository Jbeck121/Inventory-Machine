# Inventory Machine ER Diagram (Option A: Home Organizer)

`qr_labels`: each label references either a location or an item, never both.

```mermaid
erDiagram
    locations |o--o{ locations : "contains"
    clusters |o--o{ items : "groups"
    locations |o--o{ items : "stores"
    items ||--o{ images : "is pictured in"
    tags ||--o{ item_tags : "is applied in"
    items ||--o{ item_tags : "is tagged by"
    items ||--o| confidence_components : "is scored by"
    items ||--o| embeddings_index : "is indexed by"
    items ||--o{ vision_model_outputs : "is analyzed in"
    items |o--o{ qr_labels : "is labeled by"
    locations |o--o{ qr_labels : "is labeled by"
    categories |o--o{ categories : "contains"
    categories ||--o{ item_categories : "classifies"
    items ||--o{ item_categories : "is classified by"
    household_members ||--o{ borrow_log : "borrows in"
    items ||--o{ borrow_log : "is loaned in"
    items ||--o{ maintenance_log : "is maintained in"
    items ||--o{ condition_log : "is assessed in"
    retailers |o--o{ purchase_records : "sells in"
    items ||--o{ purchase_records : "is purchased in"
    items ||--o{ item_value_estimates : "is valued by"
    items ||--o{ disposal_records : "is disposed in"
    insurance_policies ||--o{ item_insurance : "covers in"
    items ||--o{ item_insurance : "is covered by"
    locations |o--o{ reminders : "prompts"
    items |o--o{ reminders : "prompts"

    locations {
        INTEGER id PK
        TEXT name
        INTEGER parent_location_id FK "optional"
        TEXT created_at
    }

    clusters {
        INTEGER id PK
        TEXT label "optional"
        TEXT created_at
    }

    items {
        VARCHAR(36) id PK
        INTEGER location_id FK "optional"
        INTEGER cluster_id FK "optional"
        TEXT description
        REAL confidence_score
        TEXT confidence_flag
        TEXT date_processed
    }

    images {
        INTEGER id PK
        VARCHAR(36) item_id FK
        TEXT file_path
        TEXT original_filename
        INTEGER width_px "optional"
        INTEGER height_px "optional"
        TEXT date_taken "optional"
        REAL gps_lat "optional"
        REAL gps_lon "optional"
        TEXT created_at
    }

    tags {
        INTEGER id PK
        VARCHAR(255) name UK
    }

    item_tags {
        VARCHAR(36) item_id PK, FK
        INTEGER tag_id PK, FK
    }

    confidence_components {
        VARCHAR(36) item_id PK, FK
        REAL self_report
        REAL tag_coherence
        REAL self_report_weight
        REAL tag_coherence_weight
        TEXT computed_at
    }

    embeddings_index {
        VARCHAR(36) item_id PK, FK
        TEXT chroma_collection
        TEXT chroma_record_id
        TEXT model_name
        INTEGER dims
        TEXT created_at
    }

    vision_model_outputs {
        INTEGER id PK
        VARCHAR(36) item_id FK
        TEXT model_name
        INTEGER attempt_number
        TEXT raw_response
        TEXT created_at
    }

    qr_labels {
        INTEGER id PK
        INTEGER location_id FK "optional"
        VARCHAR(36) item_id FK "optional"
        TEXT label_text
        TEXT qr_url
        TEXT qr_image_path
        TEXT printed_at "optional"
    }

    processing_runs {
        INTEGER id PK
        TEXT input_dir
        TEXT config_snapshot
        INTEGER item_count
        TEXT started_at
        TEXT finished_at "optional"
    }

    categories {
        INTEGER id PK
        TEXT name
        INTEGER parent_category_id FK "optional"
    }

    item_categories {
        VARCHAR(36) item_id PK, FK
        INTEGER category_id PK, FK
    }

    household_members {
        INTEGER id PK
        TEXT name
        TEXT email "optional"
    }

    borrow_log {
        INTEGER id PK
        VARCHAR(36) item_id FK
        INTEGER household_member_id FK
        TEXT borrowed_at
        TEXT returned_at "optional"
    }

    maintenance_log {
        INTEGER id PK
        VARCHAR(36) item_id FK
        TEXT event_type
        TEXT event_date
        TEXT notes "optional"
    }

    condition_log {
        INTEGER id PK
        VARCHAR(36) item_id FK
        TEXT condition_rating
        TEXT noted_at
        TEXT notes "optional"
    }

    retailers {
        INTEGER id PK
        TEXT name
        TEXT website "optional"
    }

    purchase_records {
        INTEGER id PK
        VARCHAR(36) item_id FK
        INTEGER retailer_id FK "optional"
        TEXT purchase_date
        REAL price
        TEXT receipt_image_path "optional"
        TEXT warranty_expiration "optional"
    }

    item_value_estimates {
        INTEGER id PK
        VARCHAR(36) item_id FK
        REAL estimated_value
        TEXT currency
        TEXT estimated_at
        TEXT source
    }

    disposal_records {
        INTEGER id PK
        VARCHAR(36) item_id FK
        TEXT method
        TEXT disposed_at
        TEXT recipient "optional"
        TEXT notes "optional"
    }

    insurance_policies {
        INTEGER id PK
        TEXT provider
        VARCHAR(255) policy_number UK
        TEXT coverage_start
        TEXT coverage_end "optional"
    }

    item_insurance {
        VARCHAR(36) item_id PK, FK
        INTEGER policy_id PK, FK
    }

    reminders {
        INTEGER id PK
        VARCHAR(36) item_id FK "optional"
        INTEGER location_id FK "optional"
        TEXT reminder_type
        TEXT due_at
        TEXT completed_at "optional"
    }
```
