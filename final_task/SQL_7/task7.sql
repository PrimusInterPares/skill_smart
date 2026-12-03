WITH caravan_stats AS (
  SELECT
    c.caravan_id,
    c.civilization_type,
    c.arrival_date,
    COALESCE(SUM(cg.value * cg.quantity), 0) AS caravan_value,
    COALESCE(SUM(
      CASE cg.type
        WHEN 'EXPORT' THEN cg.value * cg.quantity
        WHEN 'IMPORT' THEN -cg.value * cg.quantity
        ELSE 0
      END
    ), 0) AS caravan_balance
  FROM caravans c
  LEFT JOIN caravan_goods cg ON cg.caravan_id = c.caravan_id
  GROUP BY c.caravan_id, c.civilization_type, c.arrival_date
),
civ_trade AS (
  SELECT
    cs.civilization_type,
    COUNT(cs.*) AS total_caravans,
    SUM(cs.caravan_value) AS total_trade_value,
    SUM(cs.caravan_balance) AS trade_balance,
    json_agg(cs.caravan_id ORDER BY cs.caravan_id) AS caravan_ids
  FROM caravan_stats cs
  GROUP BY cs.civilization_type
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
    COALESCE(json_agg(jsonb_build_object(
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
    ) ORDER BY ct.total_trade_value DESC), '[]'::json) AS data
  FROM civ_trade ct
  LEFT JOIN diplomatic_correlations dc ON ct.civilization_type = dc.civilization_type
),
resource_agg AS (
  SELECT
    r.type,
    COALESCE(
      json_agg(DISTINCT r.resource_id ORDER BY r.resource_id) FILTER (WHERE r.resource_id IS NOT NULL),
      '[]'::json
    ) AS resource_ids
  FROM resources r
  GROUP BY r.type
),
imported_resource_stats AS (
  SELECT
    cg.material_type,
    ROUND(SUM(cg.value * cg.quantity) / 1000.0, 1) AS dependency_score,
    SUM(cg.quantity) AS total_imported,
    COUNT(DISTINCT cg.name) AS import_diversity
  FROM caravan_goods cg
  WHERE cg.type = 'IMPORT'
  GROUP BY cg.material_type
),
import_json AS (
  SELECT
    COALESCE(json_agg(jsonb_build_object(
      'material_type', irs.material_type,
      'dependency_score', irs.dependency_score,
      'total_imported', irs.total_imported,
      'import_diversity', irs.import_diversity,
      'resource_ids', COALESCE(ra.resource_ids, '[]'::json)
    ) ORDER BY irs.dependency_score DESC), '[]'::json) AS data
  FROM imported_resource_stats irs
  LEFT JOIN resource_agg ra ON ra.type = irs.material_type
),
exported_resource_stats AS (
  SELECT
    cg.original_product_id AS product_id,
    SUM(cg.quantity) AS total_exported,
    AVG(cg.value) AS avg_sell_price
  FROM caravan_goods cg
  WHERE cg.type = 'EXPORT'
    AND cg.original_product_id IS NOT NULL
  GROUP BY cg.original_product_id
),
manufactured_stats AS (
  SELECT
    wp.product_id,
    SUM(wp.quantity) AS total_produced
  FROM workshop_products wp
  GROUP BY wp.product_id
),
expoted_stats AS (
  SELECT
    w.type AS workshop_type,
    p.type AS product_type,
    ROUND(100.0 * SUM(ers.total_exported) / NULLIF(SUM(ms.total_produced), 0), 1) AS export_ratio,
    ROUND(AVG(ers.avg_sell_price / NULLIF(p.value ,0))::numeric, 2) AS avg_markup,
    json_agg(DISTINCT w.workshop_id ORDER BY w.workshop_id) AS workshop_ids
  FROM exported_resource_stats ers
  INNER JOIN products p ON p.product_id = ers.product_id
  INNER JOIN manufactured_stats ms ON ms.product_id = p.product_id
  INNER JOIN workshops w on p.workshop_id = w.workshop_id
  GROUP BY w.type, p.type
),
export_json AS (
  SELECT
    COALESCE(json_agg(jsonb_build_object(
      'workshop_type', es.workshop_type,
      'product_type', es.product_type,
      'export_ratio', es.export_ratio,
      'avg_markup', es.avg_markup,
      'workshop_ids', COALESCE(es.workshop_ids, '[]'::json)
    ) ORDER BY es.workshop_type, es.product_type DESC), '[]'::json) AS data
  FROM expoted_stats es
),
timeline_stats AS (
  SELECT
    EXTRACT(YEAR FROM c.arrival_date)::int AS year,
    EXTRACT(QUARTER FROM c.arrival_date)::int AS quarter,
    COALESCE(SUM(cg.value * cg.quantity), 0) AS quarterly_value,
    COALESCE(SUM(
      CASE cg.type
        WHEN 'EXPORT' THEN cg.value * cg.quantity
        WHEN 'IMPORT' THEN -cg.value * cg.quantity
        ELSE 0
      END
    )) AS quarterly_balance,
    COUNT(DISTINCT cg.material_type) AS trade_diversity
  FROM caravans c
  LEFT JOIN caravan_goods cg ON cg.caravan_id = c.caravan_id
  GROUP BY year, quarter
),
timeline_json AS (
  SELECT
    COALESCE(json_agg(jsonb_build_object(
      'year', ts.year,
      'quarter', ts.quarter,
      'quarterly_value', ts.quarterly_value,
      'quarterly_balance', ts.quarterly_balance,
      'trade_diversity', ts.trade_diversity
    ) ORDER BY ts.year ASC, ts.quarter ASC), '[]'::json) AS data
  FROM timeline_stats ts
)

SELECT jsonb_pretty(
  jsonb_build_object(
    'total_trading_partners', (SELECT COUNT(DISTINCT civilization_type) FROM caravans),
    'all_time_trade_value', (SELECT SUM(total_trade_value) from civ_trade),
    'all_time_trade_balance', (SELECT SUM(trade_balance) FROM civ_trade),
    'civilization_data', jsonb_build_object('civilization_trade_data', (SELECT data FROM civ_json)),
    'critical_import_dependencies', jsonb_build_object('resource_dependency', (SELECT data FROM import_json)),
    'export_effectiveness', jsonb_build_object('export_effectiveness', (SELECT data FROM export_json)),
    'trade_timeline', jsonb_build_object('trade_growth', (SELECT data FROM timeline_json))
  )
) AS result;
