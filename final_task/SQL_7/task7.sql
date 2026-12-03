WITH civ_trade AS (
  SELECT
    c.civilization_type,
    COUNT(DISTINCT c.caravan_id) AS total_caravans,
    COALESCE(SUM(cg.value * cg.quantity), 0) AS total_trade_value,
    COALESCE(SUM(
      CASE cg.type
        WHEN 'EXPORT' THEN cg.value * cg.quantity
        WHEN 'IMPORT' THEN -cg.value * cg.quantity
        ELSE 0
      END
    ), 0) AS trade_balance,
    json_agg(DISTINCT c.caravan_id ORDER BY c.caravan_id) AS caravan_ids
  FROM caravans c
  LEFT JOIN caravan_goods cg ON c.caravan_id = cg.caravan_id
  GROUP BY c.civilization_type
),
caravan_stats AS (
  SELECT
    c.caravan_id,
    c.civilization_type,
    SUM(cg.value * cg.quantity) AS caravan_balance
  FROM caravans c
  INNER JOIN caravan_goods cg ON cg.caravan_id = c.caravan_id
  GROUP BY c.caravan_id
),
rel_change AS (
  SELECT
    c.caravan_id,
    SUM(de.relationship_change) AS rel_change
  FROM caravans c
  INNER JOIN diplomatic_events de ON de.caravan_id = c.caravan_id
  GROUP BY c.caravan_id
),
diplomatic_correlations AS (
  SELECT
    cs.civilization_type,
    CORR(cs.caravan_balance, rc.rel_change) AS diplomatic_correlation
  FROM caravan_stats cs
  INNER JOIN rel_change rc ON rc.caravan_id = cs.caravan_id
  GROUP BY cs.civilization_type
),
civ_json AS (
  SELECT
    json_agg(jsonb_build_object(
      'civilization_type', ct.civilization_type,
      'total_caravans', ct.total_caravans,
      'total_trade_value', ct.total_trade_value,
      'trade_balance', ct.trade_balance,
      'diplomatic_correlation', ROUND(dc.diplomatic_correlation::numeric, 2),
      'trade_relationship', CASE
        WHEN ct.trade_balance > 0 THEN 'Favorable'
        WHEN ct.trade_balance < 0 THEN 'Unfavorable'
        ELSE 'Neutral'
      END,
      'caravan_ids', ct.caravan_ids
    )) AS data
  FROM civ_trade ct
  LEFT JOIN diplomatic_correlations dc on ct.civilization_type = dc.civilization_type
)

SELECT jsonb_pretty(
  jsonb_build_object(
    'total_trading_partners', (SELECT COUNT(DISTINCT civilization_type) FROM caravans),
    'all_time_trade_value', (SELECT SUM(total_trade_value) from civ_trade),
    'all_time_trade_balance', (SELECT SUM(trade_balance) FROM civ_trade),
    'civilization_data', jsonb_build_object('civilization_trade_data', (SELECT data FROM civ_json))/*,
    'critical_import_dependencies', jsonb_build_object('resource_dependency', (SELECT data FROM import_json)),
    'export_effectiveness', jsonb_build_object('export_effectiveness', (SELECT data FROM export_json)),
    'trade_timeline', jsonb_build_object('trade_growth', (SELECT data FROM timeline_json))*/
  )
) AS result;
