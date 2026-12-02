WITH squad_members_agg AS (
  SELECT
    sm.squad_id,
    COUNT(DISTINCT sm.dwarf_id) FILTER (WHERE sm.exit_date IS NULL) AS current_members_count,
    COUNT(DISTINCT sm.dwarf_id) AS total_members_count,
    json_agg(DISTINCT sm.dwarf_id ORDER BY sm.dwarf_id) FILTER (WHERE sm.exit_date IS NULL) AS current_member_ids
  FROM squad_members sm
  GROUP BY sm.squad_id
),
squad_battles_agg AS (
  SELECT
    sb.squad_id,
    COUNT(sb.squad_id) AS total_battles,
    SUM(sb.casualties) AS total_casualties,
    SUM(sb.enemy_casualties) AS total_enemy_casualties,
    COUNT(sb.squad_id) FILTER (WHERE sb.outcome = 'victory') AS victories_count,
    json_agg(sb.report_id ORDER BY sb.report_id) AS report_ids
  FROM squad_battles sb
  GROUP BY sb.squad_id
),
squad_equipment_agg AS (
  SELECT
    se.squad_id,
    SUM(
      CASE e.quality
        WHEN 'poor' THEN 1
        WHEN 'standard' THEN 2
        WHEN 'good' THEN 3
        WHEN 'well-crafted' THEN 4
        WHEN 'superior' THEN 5
        WHEN 'masterwork' THEN 6
      END * se.quantity
    )::numeric / NULLIF(SUM(se.quantity), 0) AS avg_equipment_quality,
    json_agg(DISTINCT se.equipment_id ORDER BY se.equipment_id) AS equipment_ids
  FROM squad_equipment se
  INNER JOIN equipment e ON se.equipment_id = e.equipment_id
  GROUP BY se.squad_id
),
squad_training_agg AS (
  SELECT
    st.squad_id,
    COUNT(st.schedule_id) AS total_training_sessions,
    AVG(st.effectiveness) AS avg_training_effectiveness,
    SUM(st.effectiveness) AS overall_effectiveness_score,
    json_agg(st.schedule_id ORDER BY st.schedule_id) AS training_ids
  FROM squad_training st
  GROUP BY st.squad_id
),
battle_prev_training AS (
  SELECT DISTINCT ON (sb.report_id)
    sb.squad_id,
    sb.report_id,
    sb.outcome,
    st.effectiveness
  FROM squad_battles sb
  INNER JOIN squad_training st ON st.squad_id = sb.squad_id
  WHERE st.date < sb.date
  ORDER BY sb.report_id, st.date DESC
),
training_battle_corr_agg AS (
  SELECT
    bpt.squad_id,
    CORR(
      CASE bpt.outcome WHEN 'victory' THEN 1 ELSE 0 END,
      bpt.effectiveness
    ) AS training_battle_correlation
  FROM battle_prev_training bpt
  GROUP BY bpt.squad_id
),
combat_skill_first AS (
  SELECT DISTINCT ON (sm.squad_id, sm.dwarf_id, ds.skill_id)
    sm.squad_id,
    sm.dwarf_id,
    ds.skill_id,
    ds.level AS first_level
  FROM squad_members sm
  INNER JOIN dwarf_skills ds ON ds.dwarf_id = sm.dwarf_id
  INNER JOIN skills s ON s.skill_id = ds.skill_id
  WHERE s.skill_type = 'combat'
    AND ds.date >= sm.join_date
  ORDER BY sm.squad_id, sm.dwarf_id, ds.skill_id, ds.date ASC
),
combat_skill_last AS (
  SELECT DISTINCT ON (sm.squad_id, sm.dwarf_id, ds.skill_id)
    sm.squad_id,
    sm.dwarf_id,
    ds.skill_id,
    ds.level AS last_level
  FROM squad_members sm
  INNER JOIN dwarf_skills ds ON ds.dwarf_id = sm.dwarf_id
  INNER JOIN skills s ON s.skill_id = ds.skill_id
  WHERE s.skill_type = 'combat'
    AND (sm.exit_date IS NULL OR ds.date <= sm.exit_date)
  ORDER BY sm.squad_id, sm.dwarf_id, ds.skill_id, ds.date DESC
),
squad_skill_improvement_agg AS (
  SELECT
    csl.squad_id,
    AVG(GREATEST(csl.last_level - COALESCE(csf.first_level, 0), 0)) AS avg_combat_skill_improvement
  FROM combat_skill_last csl
  LEFT JOIN combat_skill_first csf
    ON csf.squad_id = csl.squad_id
   AND csf.dwarf_id = csl.dwarf_id
   AND csf.skill_id = csl.skill_id
  GROUP BY csl.squad_id
),
military_squads_efficiencies AS (
  SELECT
    ms.squad_id,
    ms.name AS squad_name,
    ms.formation_type,
    d.name AS leader_name,
    COALESCE(sba.total_battles, 0) AS total_battles,
    COALESCE(sba.victories_count, 0) AS victories,
    ROUND(100.0 * sba.victories_count / NULLIF(sba.total_battles, 0), 2) AS victory_percentage,
    ROUND(100.0 * sba.total_casualties / NULLIF(sma.total_members_count, 0), 2) AS casualty_rate,
    ROUND(sba.total_enemy_casualties::numeric / NULLIF(sba.total_casualties, 0), 2) AS casualty_exchange_ratio,
    COALESCE(sma.current_members_count, 0) AS current_members,
    COALESCE(sma.total_members_count, 0) AS total_members_ever,
    ROUND(100.0 * sma.current_members_count / NULLIF(sma.total_members_count, 0), 2) AS retention_rate,
    ROUND(sea.avg_equipment_quality, 2) AS avg_equipment_quality,
    COALESCE(sta.total_training_sessions, 0) AS total_training_sessions,
    ROUND(sta.avg_training_effectiveness, 2) AS avg_training_effectiveness,
    ROUND(tbca.training_battle_correlation::numeric, 2) AS training_battle_correlation,
    ROUND(ssia.avg_combat_skill_improvement::numeric, 2) AS avg_combat_skill_improvement,
    json_build_object(
      'member_ids', COALESCE(sma.current_member_ids, '[]'::json),
      'equipment_ids', COALESCE(sea.equipment_ids, '[]'::json),
      'battle_report_ids', COALESCE(sba.report_ids, '[]'::json),
      'training_ids', COALESCE(sta.training_ids, '[]'::json)
    ) AS related_entities
  FROM military_squads ms
  LEFT JOIN squad_members_agg sma ON sma.squad_id = ms.squad_id
  LEFT JOIN dwarves d ON d.dwarf_id = ms.leader_id
  LEFT JOIN squad_battles_agg sba ON sba.squad_id = ms.squad_id
  LEFT JOIN squad_equipment_agg sea ON sea.squad_id = ms.squad_id
  LEFT JOIN squad_training_agg sta ON sta.squad_id = ms.squad_id
  LEFT JOIN training_battle_corr_agg tbca ON tbca.squad_id = ms.squad_id
  LEFT JOIN squad_skill_improvement_agg ssia ON ssia.squad_id = ms.squad_id
),
scored_squads AS (
  SELECT
    squad_id,
    squad_name,
    formation_type,
    leader_name,
    total_battles,
    victories,
    victory_percentage,
    casualty_rate,
    casualty_exchange_ratio,
    current_members,
    total_members_ever,
    retention_rate,
    avg_equipment_quality,
    total_training_sessions,
    avg_training_effectiveness,
    training_battle_correlation,
    avg_combat_skill_improvement,
    ROUND((
      0.30 * (COALESCE(victory_percentage, 0) / 100.0) +
      0.20 * (COALESCE(retention_rate, 0) / 100.0) +
      0.15 * (COALESCE(avg_equipment_quality, 0) / 6.0) +
      0.15 * COALESCE(avg_training_effectiveness, 0) +
      0.20 * COALESCE(avg_combat_skill_improvement / NULLIF(MAX(avg_combat_skill_improvement) OVER (), 0), 0)
    )::numeric, 3) AS overall_effectiveness_score,
    related_entities
  FROM military_squads_efficiencies
)

SELECT jsonb_pretty(
  COALESCE(
    jsonb_agg(
      to_jsonb(ss.*)
      ORDER BY ss.overall_effectiveness_score DESC, ss.squad_id ASC
    ),
    '[]'::jsonb
  )
) AS result
FROM scored_squads ss
;
