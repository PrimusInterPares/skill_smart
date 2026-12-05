WITH outcome_data AS (
  SELECT
    COUNT(attack_id) FILTER (WHERE outcome = 'breached') AS breached_count,
    COUNT(attack_id) FILTER (WHERE outcome = 'repelled') AS defended_count,
    COUNT(attack_id) AS total_attacks_count
  FROM creature_attacks
),

last_sightings AS (
  SELECT DISTINCT ON (creature_id)
    creature_id,
    date AS last_sighting_date
  FROM creature_sightings
  ORDER BY creature_id ASC, date DESC
),

territory_proximities AS (
  SELECT
    ct.creature_id,
    MIN(ct.distance_to_fortress) AS territory_proximity
  FROM creature_territories AS ct
  GROUP BY ct.creature_id
),

active_threats AS (
  SELECT
    c.type AS creature_type,
    MAX(c.threat_level) AS threat_level,
    MAX(ls.last_sighting_date) AS last_sighting_date,
    MIN(tp.territory_proximity) AS territory_proximity,
    SUM(c.estimated_population) AS estimated_numbers,
    COALESCE(
      JSON_AGG(DISTINCT c.creature_id ORDER BY c.creature_id), '[]'::json
    ) AS creature_ids
  FROM creatures AS c
  LEFT JOIN last_sightings AS ls ON c.creature_id = ls.creature_id
  LEFT JOIN territory_proximities AS tp ON c.creature_id = tp.creature_id
  WHERE c.active = TRUE
  GROUP BY c.type
),

active_threats_json AS (
  SELECT
    COALESCE(JSON_AGG(JSONB_BUILD_OBJECT(
      'creature_type', creature_type,
      'threat_level', threat_level,
      'last_sighting_date', last_sighting_date,
      'territory_proximity', territory_proximity,
      'estimated_numbers', estimated_numbers,
      'creature_ids', creature_ids
    ) ORDER BY threat_level DESC), '[]'::json) AS json_data
  FROM active_threats
),

location_fostifications AS (
  SELECT
    zone_id,
    AVG(
      CASE fortification_level
        WHEN 'high' THEN 3
        WHEN 'medium' THEN 2
        WHEN 'low' THEN 1
      END
    ) AS fortification_level
  FROM locations
  GROUP BY zone_id
),

military_response_times AS (
  SELECT
    l.zone_id,
    AVG(ca.military_response_time_minutes) AS military_response_time,
    COUNT(*) FILTER (WHERE ca.outcome = 'breached') AS historical_breaches
  FROM creature_attacks AS ca
  INNER JOIN locations AS l ON ca.location_id = l.location_id
  GROUP BY l.zone_id
),

zone_structures AS (
  SELECT
    l.zone_id,
    JSON_AGG(DISTINCT ds.defense_structure_id ORDER BY ds.defense_structure_id) AS structure_ids,
    COUNT(DISTINCT ds.defense_structure_id) AS structures_count
  FROM locations AS l
  INNER JOIN defense_structures AS ds ON l.location_id = ds.location_id
  GROUP BY l.zone_id
),

zone_squads AS (
  SELECT
    zone_id,
    COUNT(DISTINCT squad_id) AS squads_count,
    COALESCE(
      JSON_AGG(DISTINCT squad_id ORDER BY squad_id),
      '[]'::json
    ) AS squad_ids
  FROM military_coverage_zones
  GROUP BY zone_id
),

vulnerability_analysis AS (
  SELECT
    z.zone_id,
    z.name AS zone_name,
    MIN(lf.fortification_level) AS fortification_level,
    AVG(mrt.military_response_time) AS military_response_time,
    MIN(mrt.historical_breaches) AS historical_breaches
  FROM zones AS z
  LEFT JOIN location_fostifications AS lf ON z.zone_id = lf.zone_id
  LEFT JOIN military_response_times AS mrt ON z.zone_id = mrt.zone_id
  GROUP BY z.zone_id, zone_name
),

vulnerability_scores AS (
  SELECT
    va.zone_id,
    ROUND((
      0.35 * COALESCE((va.historical_breaches / NULLIF(MAX(va.historical_breaches) OVER (), 0)), 0)
      + 0.30 * COALESCE((va.military_response_time / NULLIF(MAX(va.military_response_time) OVER (), 0)), 0)
      + 0.25 * (1 - (va.fortification_level / 3.0))
      + 0.10 * (1 - LEAST(COALESCE(zs.structures_count, 0) / 3.0, 1.0))
    ), 2) AS vulnerability_score
  FROM vulnerability_analysis AS va
  LEFT JOIN zone_structures AS zs ON va.zone_id = zs.zone_id
),

vulnerability_analysis_json AS (
  SELECT
    COALESCE(JSON_AGG(
      JSON_BUILD_OBJECT(
        'zone_id', va.zone_id,
        'zone_name', va.zone_name,
        'vulnerability_score', vs.vulnerability_score,
        'historical_breaches', COALESCE(ROUND(va.historical_breaches, 2), 0),
        'fortification_level', COALESCE(ROUND(va.fortification_level, 2), 0),
        'military_response_time', COALESCE(ROUND(va.military_response_time, 2), 0),
        'defense_coverage', JSON_BUILD_OBJECT(
          'structure_ids', COALESCE(zst.structure_ids, '[]'::json),
          'squad_ids', COALESCE(zsq.squad_ids, '[]'::json)
        )
      ) ORDER BY vs.vulnerability_score DESC
    ), '[]'::json) AS json_data
  FROM vulnerability_analysis AS va
  LEFT JOIN vulnerability_scores AS vs ON va.zone_id = vs.zone_id
  LEFT JOIN zone_structures AS zst ON va.zone_id = zst.zone_id
  LEFT JOIN zone_squads AS zsq ON va.zone_id = zsq.zone_id
),

defense_effectiveness AS (
  SELECT
    ds.structure_type,
    COALESCE(AVG(ads.effectiveness), 0) AS effectiveness_rate,
    COALESCE(AVG(ca.enemy_casualties), 0) AS avg_enemy_casualties,
    COALESCE(JSON_AGG(DISTINCT ds.defense_structure_id ORDER BY ds.defense_structure_id), '[]'::json) AS structure_ids
  FROM defense_structures AS ds
  LEFT JOIN attack_defense_structures AS ads ON ds.defense_structure_id = ads.defense_structure_id
  LEFT JOIN creature_attacks AS ca ON ads.attack_id = ca.attack_id
  GROUP BY ds.structure_type
),

defense_effectiveness_json AS (
  SELECT
    COALESCE(JSON_AGG(
      JSON_BUILD_OBJECT(
        'defense_type', de.structure_type,
        'effectiveness_rate', ROUND(de.effectiveness_rate, 2),
        'avg_enemy_casualties', ROUND(de.avg_enemy_casualties, 1),
        'structure_ids', de.structure_ids
      ) ORDER BY de.effectiveness_rate DESC
    ), '[]'::json) AS json_data
  FROM defense_effectiveness AS de
),

squad_active_members AS (
  SELECT
    ms.squad_id,
    ms.name AS squad_name,
    COUNT(DISTINCT sm.dwarf_id ORDER BY sm.dwarf_id) FILTER (WHERE sm.exit_date IS NULL) AS active_members_count
  FROM military_squads AS ms
  LEFT JOIN squad_members AS sm ON ms.squad_id = sm.squad_id
  GROUP BY ms.squad_id, ms.name
),

latest_combat_skills AS (
  SELECT DISTINCT ON (sm.squad_id, sm.dwarf_id, ds.skill_id)
    sm.squad_id,
    ds.level
  FROM squad_members AS sm
  INNER JOIN dwarf_skills AS ds ON sm.dwarf_id = ds.dwarf_id
  INNER JOIN skills AS s ON ds.skill_id = s.skill_id
  WHERE
    s.skill_type = 'combat'
    AND sm.exit_date IS NULL
  ORDER BY sm.squad_id ASC, sm.dwarf_id ASC, ds.skill_id ASC, ds.date DESC
),

squad_combat_skills AS (
  SELECT
    squad_id,
    AVG(level) AS avg_skill_level
  FROM latest_combat_skills
  GROUP BY squad_id
),

squad_combat_effectiveness AS (
  SELECT
    squad_id,
    COUNT(*) FILTER (WHERE outcome = 'victory')::numeric / NULLIF(COUNT(*), 0) AS squad_combat_eff
  FROM squad_battles
  GROUP BY squad_id
),

military_readiness AS (
  SELECT
    sam.squad_id,
    ROUND(
      0.25 * COALESCE(sam.active_members_count / NULLIF(MAX(sam.active_members_count) OVER (), 0), 0)
      + 0.40 * COALESCE(scs.avg_skill_level / NULLIF(MAX(scs.avg_skill_level) OVER (), 0), 0)
      + 0.35 * COALESCE(sce.squad_combat_eff / NULLIF(MAX(sce.squad_combat_eff) OVER (), 0), 0),
      2
    ) AS readiness_score
  FROM squad_active_members AS sam
  LEFT JOIN squad_combat_skills AS scs ON sam.squad_id = scs.squad_id
  LEFT JOIN squad_combat_effectiveness AS sce ON sam.squad_id = sce.squad_id
),

squad_coverage AS (
  SELECT
    squad_id,
    COALESCE(JSON_AGG(JSON_BUILD_OBJECT(
      'zone_id', zone_id,
      'response_time', response_time_minutes
    ) ORDER BY zone_id), '[]'::json) AS response_coverage
  FROM military_coverage_zones
  GROUP BY squad_id
),

military_readiness_assessment_json AS (
  SELECT
    COALESCE(JSON_AGG(
      JSON_BUILD_OBJECT(
        'squad_id', sam.squad_id,
        'squad_name', sam.squad_name,
        'readiness_score', mr.readiness_score,
        'active_members', sam.active_members_count,
        'avg_combat_skill', ROUND(COALESCE(scs.avg_skill_level, 0), 2),
        'combat_effectiveness', ROUND(COALESCE(sce.squad_combat_eff, 0), 2),
        'response_coverage', COALESCE(sc.response_coverage, '[]'::json)
      ) ORDER BY mr.readiness_score DESC
    ), '[]'::json) AS json_data
  FROM squad_active_members AS sam
  LEFT JOIN military_readiness AS mr ON sam.squad_id = mr.squad_id
  LEFT JOIN squad_coverage AS sc ON sam.squad_id = sc.squad_id
  LEFT JOIN squad_combat_skills AS scs ON sam.squad_id = scs.squad_id
  LEFT JOIN squad_combat_effectiveness AS sce ON sam.squad_id = sce.squad_id
),

yearly_security AS (
  SELECT
    EXTRACT(YEAR FROM ca.date)::int AS attack_year,
    (
      100.0 * COUNT(ca.attack_id) FILTER (WHERE ca.outcome = 'repelled')
      / NULLIF(COUNT(ca.attack_id), 0)
    ) AS defence_success_rate,
    COUNT(ca.attack_id) AS total_attacks_count,
    SUM(ca.casualties) AS casualties
  FROM creature_attacks AS ca
  GROUP BY EXTRACT(YEAR FROM ca.date)
),

year_over_year_improvements AS (
  SELECT
    attack_year,
    ROUND(
      defence_success_rate - LAG(defence_success_rate) OVER (ORDER BY attack_year ASC),
      2
    ) AS year_over_year_improvement
  FROM yearly_security
),

security_evolution_json AS (
  SELECT
    COALESCE(JSON_AGG(
      JSON_BUILD_OBJECT(
        'year', ys.attack_year,
        'defense_success_rate', ROUND(ys.defence_success_rate, 2),
        'total_attacks', ys.total_attacks_count,
        'casualties', ys.casualties,
        'year_over_year_improvement', yoyi.year_over_year_improvement
      ) ORDER BY ys.attack_year ASC
    ), '[]'::json) AS json_data
  FROM yearly_security AS ys
  LEFT JOIN year_over_year_improvements AS yoyi ON ys.attack_year = yoyi.attack_year
),

security_analysis_json AS (
  SELECT JSON_BUILD_OBJECT(
    'threat_assessment', JSONB_BUILD_OBJECT(
      'current_threat_level', (
        SELECT
          CASE
            WHEN threat_level >= 5 THEN 'Critical'
            WHEN threat_level = 4 THEN 'High'
            WHEN threat_level = 3 THEN 'Moderate'
            ELSE 'Low'
          END
        FROM active_threats
        ORDER BY threat_level DESC
        LIMIT 1
      ),
      'active_threats', (SELECT json_data FROM active_threats_json)
    ),
    'vulnerability_analysis', (SELECT json_data FROM vulnerability_analysis_json),
    'defense_effectiveness', (SELECT json_data FROM defense_effectiveness_json),
    'military_readiness_assessment', (SELECT json_data FROM military_readiness_assessment_json),
    'security_evolution', (SELECT json_data FROM security_evolution_json)
  ) AS json_data
)

SELECT JSONB_PRETTY(
  JSONB_BUILD_OBJECT(
    'total_recorded_attacks', (SELECT COUNT(attack_id) FROM creature_attacks),
    'unique_attackers', (SELECT COUNT(DISTINCT creature_id) FROM creature_attacks),
    'overall_defense_success_rate',
    (
      SELECT ROUND(100.0 * defended_count / NULLIF(total_attacks_count, 0), 2)
      FROM outcome_data
    ),
    'security_analysis', (SELECT json_data FROM security_analysis_json)
  )
) AS result;
