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

-- группируется по зоне крепости (l.zone, l.name)
vulnerability_analysis AS (
  
),

-- группируется по типу защитного сооружения (ds.structure_type)
/*defence_effectiveness AS (

),

-- группируется по военному отряду (ms.squad_id, ms.name)
military_readiness_assessment AS (

),

-- группируется по году нападения (EXTRACT(YEAR FROM ca.date))
security_evolution AS (

),*/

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
      'active_threats', (SELECT data FROM active_threats_json)
    )/*,
    'vulnerability_analysis', ,
    'defence_effectiveness', ,
    'military_readiness_assessment', ,
    'security_evolution', */
  ) AS json_data
)

SELECT JSONB_PRETTY(
  JSONB_BUILD_OBJECT(
    'total_recorded_attacks', (SELECT COUNT(attack_id) FROM creature_attacks),
    'unique_attackers',
    (SELECT COUNT(DISTINCT creature_id) FROM creature_attacks),
    'overall_defense_success_rate',
    (
      SELECT ROUND(100.0 * defended_count / NULLIF(total_attacks_count, 0), 2)
      FROM outcome_data
    ),
    'security_analysis', (SELECT json_data FROM security_analysis_json)
  )
) AS result;
