WITH outcome_data AS (
  SELECT
    COUNT(ca.attack_id) FILTER (WHERE ca.outcome = 'breached') AS breached_count,
    COUNT(ca.attack_id) FILTER (WHERE ca.outcome = 'repelled') AS defended_count,
    COUNT(ca.attack_id) AS total_attacks_count
  FROM creature_attacks ca
),
last_sightings AS (
  SELECT DISTINCT ON (cs.creature_id)
    cs.creature_id,
    cs.date AS last_sighting_date
  FROM creature_sightings cs
  ORDER BY cs.creature_id, cs.date DESC
),
territory_proximities AS (
  SELECT
    ct.creature_id,
    MIN(ct.distance_to_fortress) AS territory_proximity
  FROM creature_territories ct
  GROUP BY ct.creature_id
),
active_threats AS (
  SELECT
    c.type AS creature_type,
    MAX(c.threat_level) AS threat_level,
    MAX(ls.last_sighting_date) AS last_sighting_date,
    MIN(tp.territory_proximity) AS territory_proximity,
    SUM(c.estimated_population) AS estimated_numbers,
    COALESCE(json_agg(DISTINCT c.creature_id ORDER BY c.creature_id), '[]'::json) AS creature_ids
  FROM creatures c
  LEFT JOIN last_sightings ls ON ls.creature_id = c.creature_id
  LEFT JOIN territory_proximities tp ON tp.creature_id = c.creature_id
  WHERE c.active = TRUE
  GROUP BY c.type
),
active_threats_json AS (
  SELECT
    COALESCE(json_agg(jsonb_build_object(
      'creature_type', at.creature_type,
      'threat_level', at.threat_level,
      'last_sighting_date', at.last_sighting_date,
      'territory_proximity', at.territory_proximity,
      'estimated_numbers', at.estimated_numbers,
      'creature_ids', at.creature_ids
    ) ORDER BY at.threat_level DESC), '[]'::json) AS data
  FROM active_threats at
),
-- группируется по зоне крепости (l.zone, l.name)
/*vulnerability_analysis AS (

),
-- группируется по типу защитного сооружения (ds.structure_type)
defence_effectiveness AS (

),
-- группируется по военному отряду (ms.squad_id, ms.name)
military_readiness_assessment AS (

),
-- группируется по году нападения (EXTRACT(YEAR FROM ca.date))
security_evolution AS (

),*/
security_analysis_json AS (
  SELECT json_build_object(
    'threat_assessment', jsonb_build_object(
      'current_threat_level', (
        SELECT CASE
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
  ) AS data
)

SELECT jsonb_pretty(
  jsonb_build_object(
    'total_recorded_attacks', (SELECT COUNT(attack_id) FROM creature_attacks),
    'unique_attackers', (SELECT COUNT(DISTINCT creature_id) FROM creature_attacks),
    'overall_defense_success_rate', (SELECT ROUND(100.0 * defended_count / NULLIF(total_attacks_count, 0), 2) FROM outcome_data),
    'security_analysis', (SELECT data FROM security_analysis_json)
  )
) AS result;
