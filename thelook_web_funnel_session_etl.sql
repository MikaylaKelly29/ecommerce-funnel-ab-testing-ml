-- ============================================================================
-- TheLook E-Commerce: Web Session Funnel, A/B Testing & Conversion Modeling ETL
-- Source: bigquery-public-data.thelook_ecommerce.events (2.43M+ raw clickstream rows)
-- Output: Clean 10% deterministic session sample (~68K sessions, <10 MB local CSV)
-- ============================================================================

WITH sampled_events AS (
  SELECT
    id,
    user_id,
    session_id,
    sequence_number,
    created_at,
    UPPER(TRIM(COALESCE(state, 'UNKNOWN'))) AS raw_state,
    TRIM(browser) AS browser,
    TRIM(traffic_source) AS traffic_source,
    uri,
    LOWER(TRIM(event_type)) AS event_type
  FROM `bigquery-public-data.thelook_ecommerce.events`
  -- Deterministic 10% session-level sample so local CSV export stays under 10 MB
  WHERE MOD(ABS(FARM_FINGERPRINT(session_id)), 10) = 0
),

session_rollup AS (
  SELECT
    session_id,
    DATE(MIN(created_at)) AS session_date,
    MAX(CASE WHEN user_id IS NOT NULL THEN 1 ELSE 0 END) AS is_logged_in,
    ANY_VALUE(traffic_source) AS traffic_source,
    ANY_VALUE(browser) AS browser,
    ANY_VALUE(raw_state) AS raw_state,
    -- Capture entry URI for Python URL-path parsing
    ARRAY_AGG(uri ORDER BY sequence_number ASC, created_at ASC LIMIT 1)[OFFSET(0)] AS entry_uri,
    COUNT(*) AS total_events,
    COUNT(DISTINCT event_type) AS distinct_event_types,
    MAX(sequence_number) AS max_sequence_num,
    TIMESTAMP_DIFF(MAX(created_at), MIN(created_at), SECOND) AS session_duration_sec,
    -- Funnel step flags
    MAX(CASE WHEN event_type = 'home' THEN 1 ELSE 0 END) AS hit_home,
    MAX(CASE WHEN event_type = 'department' THEN 1 ELSE 0 END) AS hit_department,
    MAX(CASE WHEN event_type = 'product' THEN 1 ELSE 0 END) AS hit_product,
    MAX(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS hit_cart,
    MAX(CASE WHEN event_type = 'purchase' THEN 1 ELSE 0 END) AS hit_purchase,
    MAX(CASE WHEN event_type = 'cancel' THEN 1 ELSE 0 END) AS hit_cancel,
    -- Timestamps for time-to-cart / time-to-purchase feature engineering
    MIN(CASE WHEN event_type = 'cart' THEN created_at END) AS first_cart_at,
    MIN(CASE WHEN event_type = 'purchase' THEN created_at END) AS first_purchase_at,
    -- Count repeated cart pings (messy clickstream signal)
    SUM(CASE WHEN event_type = 'cart' THEN 1 ELSE 0 END) AS cart_event_pings
  FROM sampled_events
  GROUP BY session_id
)

SELECT
  session_id,
  session_date,
  is_logged_in,
  traffic_source,
  browser,
  raw_state,
  entry_uri,
  total_events,
  distinct_event_types,
  max_sequence_num,
  session_duration_sec,
  hit_home,
  hit_department,
  hit_product,
  hit_cart,
  hit_purchase,
  hit_cancel,
  cart_event_pings,
  TIMESTAMP_DIFF(first_purchase_at, first_cart_at, SECOND) AS cart_to_purchase_sec
FROM session_rollup
ORDER BY session_date DESC, total_events DESC;