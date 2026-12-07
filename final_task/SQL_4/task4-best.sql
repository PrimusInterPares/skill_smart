WITH members_agg AS (
  SELECT
    expedition_id,
    ROUND(
      100.0 * COUNT(*) FILTER (WHERE survived = TRUE)
      / NULLIF(COUNT(*) FILTER (WHERE survived IS NOT NULL), 0),
      2
    ) AS survival_rate,
    json_agg(dwarf_id ORDER BY dwarf_id) AS member_ids
  FROM expedition_members
  GROUP BY expedition_id
),
artifacts_agg AS (
  SELECT
    expedition_id,
    COALESCE(SUM(value), 0) AS artifacts_value,
    json_agg(artifact_id ORDER BY artifact_id) AS artifact_ids
  FROM expedition_artifacts
  GROUP BY expedition_id
),
sites_agg AS (
  SELECT
    es.expedition_id,
    COUNT(*) AS discovered_sites,
    json_agg(es.site_id ORDER BY es.site_id) AS site_ids
  FROM (
    SELECT
      expedition_id,
      site_id,
      discovery_date,
      MIN(discovery_date) OVER (PARTITION BY site_id) AS first_ever_discovery
    FROM expedition_sites
  ) es
  JOIN expeditions e ON e.expedition_id = es.expedition_id
  WHERE es.discovery_date BETWEEN e.departure_date AND e.return_date
    AND es.discovery_date = es.first_ever_discovery
  GROUP BY es.expedition_id
),
creatures_agg AS (
  SELECT
    expedition_id,
    ROUND(
      100.0 * COUNT(*) FILTER (WHERE outcome IN ('victory', 'avoided', 'negotiated'))
      / NULLIF(COUNT(*), 0),
      2
    ) AS encounter_success_rate
  FROM expedition_creatures
  GROUP BY expedition_id
),
skill_before AS (
  SELECT DISTINCT ON (em.expedition_id, ds.dwarf_id, ds.skill_id)
    em.expedition_id,
    ds.dwarf_id,
    ds.skill_id,
    ds.level
  FROM expeditions e
  JOIN expedition_members em ON em.expedition_id = e.expedition_id
  JOIN dwarf_skills ds ON ds.dwarf_id = em.dwarf_id
  WHERE e.status = 'Completed'
    AND ds.date <= e.departure_date
  ORDER BY em.expedition_id, ds.dwarf_id, ds.skill_id, ds.date DESC
),
skill_after AS (
  SELECT DISTINCT ON (em.expedition_id, ds.dwarf_id, ds.skill_id)
    em.expedition_id,
    ds.dwarf_id,
    ds.skill_id,
    ds.level
  FROM expeditions e
  JOIN expedition_members em ON em.expedition_id = e.expedition_id
  JOIN dwarf_skills ds ON ds.dwarf_id = em.dwarf_id
  WHERE e.status = 'Completed'
    AND ds.date BETWEEN e.departure_date AND e.return_date
  ORDER BY em.expedition_id, ds.dwarf_id, ds.skill_id, ds.date DESC
),
skills_agg AS (
  SELECT
    sa.expedition_id,
    SUM(GREATEST(sa.level - COALESCE(sb.level, 0), 0)) AS skill_improvement
  FROM skill_after sa
  LEFT JOIN skill_before sb
    ON sb.expedition_id = sa.expedition_id
   AND sb.dwarf_id = sa.dwarf_id
   AND sb.skill_id = sa.skill_id
  GROUP BY sa.expedition_id
),
expedition_metrics AS (
  SELECT
    e.expedition_id,
    e.destination,
    e.status,
    m.survival_rate,
    COALESCE(a.artifacts_value, 0) AS artifacts_value,
    COALESCE(s.discovered_sites, 0) AS discovered_sites,
    c.encounter_success_rate,
    COALESCE(sk.skill_improvement, 0) AS skill_improvement,
    e.return_date - e.departure_date AS expedition_duration,
    json_build_object(
      'member_ids', COALESCE(m.member_ids, '[]'::json),
      'artifact_ids', COALESCE(a.artifact_ids, '[]'::json),
      'site_ids', COALESCE(s.site_ids, '[]'::json)
    ) AS related_entities
  FROM expeditions e
  LEFT JOIN members_agg m ON m.expedition_id = e.expedition_id
  LEFT JOIN artifacts_agg a ON a.expedition_id = e.expedition_id
  LEFT JOIN sites_agg s ON s.expedition_id = e.expedition_id
  LEFT JOIN creatures_agg c ON c.expedition_id = e.expedition_id
  LEFT JOIN skills_agg sk ON sk.expedition_id = e.expedition_id
  WHERE e.status = 'Completed'
),
scored_expeditions AS (
  SELECT
    expedition_id,
    destination,
    status,
    survival_rate,
    artifacts_value,
    discovered_sites,
    encounter_success_rate,
    skill_improvement,
    expedition_duration,
    ROUND((
      0.30 * (COALESCE(survival_rate, 0) / 100.0) +
      0.25 * COALESCE(artifacts_value::numeric / NULLIF(MAX(artifacts_value) OVER (), 0), 0) +
      0.20 * (COALESCE(encounter_success_rate, 0) / 100.0) +
      0.15 * COALESCE(skill_improvement::numeric / NULLIF(MAX(skill_improvement) OVER (), 0), 0) +
      0.10 * COALESCE(discovered_sites::numeric / NULLIF(MAX(discovered_sites) OVER (), 0), 0)
    ), 2) AS overall_success_score,
    related_entities
  FROM expedition_metrics
)

SELECT jsonb_pretty(
  COALESCE(
    jsonb_agg(
      to_jsonb(se)
      ORDER BY se.overall_success_score DESC, se.survival_rate DESC, se.expedition_id
    ),
    '[]'::jsonb
  )
) AS result
FROM scored_expeditions se
;
