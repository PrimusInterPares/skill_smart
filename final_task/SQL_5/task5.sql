WITH assigned_dwarves AS (
  SELECT
    wc.workshop_id,
    COUNT(DISTINCT wc.dwarf_id) AS num_craftsdwarves,
    json_agg(DISTINCT wc.dwarf_id ORDER BY wc.dwarf_id) AS dwarf_ids
  FROM workshop_craftsdwarves wc
  GROUP BY wc.workshop_id
),
produced_products AS (
  SELECT
    w.workshop_id,
    COALESCE(SUM(wp.quantity), 0) AS total_quantity,
    COALESCE(SUM(p.value * wp.quantity), 0) AS total_value,
    COUNT(DISTINCT wp.production_date) AS active_days,
    GREATEST(MAX(wp.production_date) - MIN(wp.production_date) + 1, 1) AS workshop_live_days,
    json_agg(DISTINCT p.product_id ORDER BY p.product_id) FILTER (WHERE p.product_id IS NOT NULL) AS product_ids
  FROM workshops w
  LEFT JOIN products p ON w.workshop_id = p.workshop_id
  LEFT JOIN workshop_products wp ON wp.workshop_id = p.workshop_id
    AND wp.product_id = p.product_id
  GROUP BY w.workshop_id
),
input_materials AS (
  SELECT
    wm.workshop_id,
    SUM(wm.quantity) AS total_quantity,
    json_agg(DISTINCT wm.material_id ORDER BY wm.material_id) AS material_ids
  FROM workshop_materials wm
  WHERE wm.is_input = TRUE
  GROUP BY wm.workshop_id
),
latest_dwarf_skills AS (
  SELECT DISTINCT ON (ds.dwarf_id, ds.skill_id)
    ds.dwarf_id,
    ds.skill_id,
    ds.level
  FROM dwarf_skills ds
  INNER JOIN skills s ON ds.skill_id = s.skill_id
  WHERE s.skill_type = 'profession'
  ORDER BY ds.dwarf_id, ds.skill_id, ds.date DESC
),
dwarf_avg_skill AS (
  SELECT
    lds.dwarf_id,
    AVG(lds.level) AS avg_skill
  FROM latest_dwarf_skills lds
  GROUP BY lds.dwarf_id
),
workshop_skills AS (
  SELECT
    wc.workshop_id,
    AVG(das.avg_skill) AS average_craftsdwarf_skill
  FROM (
    SELECT DISTINCT workshop_id, dwarf_id
    FROM workshop_craftsdwarves
  ) wc
  INNER JOIN dwarf_avg_skill das ON wc.dwarf_id = das.dwarf_id
  GROUP BY wc.workshop_id
),
workshop_skill_corr AS (
  SELECT
    p.workshop_id,
    ROUND(
      CORR(
        CASE p.quality
          WHEN 'poor' THEN 1
          WHEN 'standard' THEN 2
          WHEN 'good' THEN 3
          WHEN 'well-crafted' THEN 4
          WHEN 'superior' THEN 5
          WHEN 'masterwork' THEN 6
        END,
        das.avg_skill
      )::numeric,
      2
    ) AS skill_quality_correlation
  FROM products p
  INNER JOIN dwarf_avg_skill das ON p.created_by = das.dwarf_id
  GROUP BY p.workshop_id
),
projects as (
  SELECT
    p.workshop_id,
    json_agg(p.project_id ORDER BY p.project_id) AS project_ids
  FROM projects p
  GROUP BY p.workshop_id
),
workshop_efficiencies AS (
  SELECT
    w.workshop_id,
    w.name AS workshop_name,
    w.type AS workshop_type,
    COALESCE(ad.num_craftsdwarves, 0) AS num_craftsdwarves,
    pp.total_quantity AS total_quantity_produced,
    pp.total_value AS total_production_value,
    ROUND((pp.total_quantity::numeric / NULLIF(pp.active_days, 0)), 2) AS daily_production_rate,
    ROUND((pp.total_value::numeric / NULLIF(im.total_quantity, 0)), 2) AS value_per_material_unit,
    ROUND((100.0 * pp.active_days / NULLIF(pp.workshop_live_days, 0)), 2) AS workshop_utilization_percent,
    ROUND((pp.total_quantity::numeric / NULLIF(im.total_quantity, 0)), 2) AS material_conversion_ratio,
    ROUND(ws.average_craftsdwarf_skill, 2) AS average_craftsdwarf_skill,
    ROUND(wsc.skill_quality_correlation, 2) AS skill_quality_correlation,
    json_build_object(
      'craftsdwarf_ids', COALESCE(ad.dwarf_ids, '[]'::json),
      'product_ids', COALESCE(pp.product_ids, '[]'::json),
      'material_ids', COALESCE(im.material_ids, '[]'::json),
      'project_ids', COALESCE(p.project_ids, '[]'::json)
    ) AS related_entities
  FROM workshops w
  LEFT JOIN assigned_dwarves ad ON w.workshop_id = ad.workshop_id
  LEFT JOIN produced_products pp ON w.workshop_id = pp.workshop_id
  LEFT JOIN input_materials im ON w.workshop_id = im.workshop_id
  LEFT JOIN workshop_skills ws on w.workshop_id = ws.workshop_id
  LEFT JOIN workshop_skill_corr wsc ON w.workshop_id = wsc.workshop_id
  LEFT JOIN projects p ON w.workshop_id = p.workshop_id
)

SELECT jsonb_pretty(
  COALESCE(
    jsonb_agg(
      to_jsonb(we.*)
      ORDER BY we.workshop_id ASC
    ),
    '[]'::jsonb
  )
) AS result
FROM workshop_efficiencies we
;
