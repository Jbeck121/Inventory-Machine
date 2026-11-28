-- Inventory Machine demo queries.
-- Run: sqlite3 inventory.db < demo/queries.sql
-- Each query prints one report for the presentation.

.print '=== 1. Items per location (the QR label report) ==='
SELECT
    l.name                        AS location,
    COUNT(i.id)                   AS items
FROM locations l
LEFT JOIN items i ON i.location_id = l.id
GROUP BY l.id
ORDER BY items DESC, location;

.print ''
.print '=== 2. Items per cluster (the grouping report) ==='
SELECT
    COALESCE(c.label, '(no cluster)') AS cluster,
    COUNT(i.id)                       AS items
FROM clusters c
LEFT JOIN items i ON i.cluster_id = c.id
GROUP BY c.id
ORDER BY items DESC;

.print ''
.print '=== 3. Low-confidence items (the review queue) ==='
SELECT
    substr(i.description, 1, 60) AS description,
    ROUND(i.confidence_score, 3) AS score,
    i.confidence_flag            AS flag
FROM items i
WHERE i.confidence_flag = 'low'
ORDER BY i.confidence_score
LIMIT 10;

.print ''
.print '=== 4. Exact score range (shows why no item is flagged) ==='
SELECT
    COUNT(*)                     AS items,
    ROUND(MIN(confidence_score), 3) AS min_score,
    ROUND(MAX(confidence_score), 3) AS max_score,
    SUM(confidence_flag = 'low') AS low_count
FROM items;

.print ''
.print '=== 5. Top tags across the inventory ==='
SELECT
    t.name      AS tag,
    COUNT(*)    AS uses
FROM tags t
JOIN item_tags it ON it.tag_id = t.id
GROUP BY t.id
ORDER BY uses DESC, tag
LIMIT 10;

.print ''
.print '=== 6. Confidence inputs for one item (audit trail) ==='
SELECT
    substr(i.description, 1, 40) AS description,
    ROUND(cc.self_report, 3)       AS self_report,
    ROUND(cc.tag_coherence, 3)     AS tag_coherence,
    cc.self_report_weight          AS w_self,
    cc.tag_coherence_weight        AS w_tag,
    ROUND(cc.self_report * cc.self_report_weight
        + cc.tag_coherence * cc.tag_coherence_weight, 3) AS recomputed
FROM items i
JOIN confidence_components cc ON cc.item_id = i.id
ORDER BY i.confidence_score DESC
LIMIT 5;

.print ''
.print '=== 7. Every raw vision attempt (audit table) ==='
SELECT
    v.model_name      AS model,
    v.attempt_number  AS attempt,
    COUNT(*)          AS rows
FROM vision_model_outputs v
GROUP BY v.model_name, v.attempt_number
ORDER BY v.model_name, v.attempt_number;

.print ''
.print '=== 8. Pipeline runs and their config snapshots ==='
SELECT
    id,
    input_dir,
    item_count,
    started_at,
    finished_at
FROM processing_runs
ORDER BY id;
