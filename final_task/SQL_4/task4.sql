WITH expedition_metrics AS (
  SELECT
    e.expedition_id,
    e.destination,
    e.status,
    (
      SELECT ROUND(
        100.0 * COUNT(em.*) FILTER (WHERE em.survived = TRUE)
        / NULLIF(
          COUNT(em.*) FILTER (WHERE em.survived IS NOT NULL),
          0
        ),
        2
      )
      FROM expedition_members em
      WHERE em.expedition_id = e.expedition_id
    ) AS survival_rate,
    (
      SELECT SUM(COALESCE(ea.value, 0))
      FROM expedition_artifacts ea
      WHERE ea.expedition_id = e.expedition_id
    ) AS artifacts_value,
    (
      SELECT COUNT(es.*)
      FROM expedition_sites es
      WHERE es.expedition_id = e.expedition_id
        AND es.discovery_date BETWEEN e.departure_date AND e.return_date
        AND NOT EXISTS (
          SELECT 1
          FROM expedition_sites es2
          WHERE es2.expedition_id != e.expedition_id
            AND es2.site_id = es.site_id
            AND es2.discovery_date < es.discovery_date
        )
    ) AS discovered_sites,
    (
      SELECT ROUND(
        100.0 * COUNT(ec.*) FILTER (WHERE ec.outcome IN ('victory', 'avoided', 'negotiated'))
        / NULLIF(COUNT(ec.*), 0),
        2
      )
      FROM expedition_creatures ec
      WHERE ec.expedition_id = e.expedition_id
    ) AS encounter_success_rate,
    COALESCE(si.skill_improvement, 0) AS skill_improvement,
    e.return_date - e.departure_date AS expedition_duration,
    json_build_object(
      'member_ids', COALESCE((
        SELECT json_agg(em.dwarf_id ORDER BY em.dwarf_id)
        FROM expedition_members em
        WHERE e.expedition_id = em.expedition_id
      ), '[]'::json),
      'artifact_ids', COALESCE((
        SELECT json_agg(ea.artifact_id ORDER BY ea.artifact_id)
        FROM expedition_artifacts ea
        WHERE e.expedition_id = ea.expedition_id
      ), '[]'::json),
      'site_ids', COALESCE((
        SELECT json_agg(es.site_id ORDER BY es.site_id)
        FROM expedition_sites es
        WHERE es.expedition_id = e.expedition_id
          AND es.discovery_date BETWEEN e.departure_date AND e.return_date
          AND NOT EXISTS (
            SELECT 1
            FROM expedition_sites es2
            WHERE es2.expedition_id != e.expedition_id
              AND es2.site_id = es.site_id
              AND es2.discovery_date < es.discovery_date
          )
      ), '[]'::json)
    ) AS related_entities
  FROM expeditions e
  LEFT JOIN LATERAL (
    SELECT SUM(COALESCE(skill_after.level - COALESCE(skill_before.level, 0), 0)) AS skill_improvement
    FROM expedition_members em
    CROSS JOIN LATERAL (
      SELECT DISTINCT ds.skill_id
      FROM dwarf_skills ds
      WHERE ds.dwarf_id = em.dwarf_id
    ) AS skills
    LEFT JOIN LATERAL (
      SELECT ds.level
      FROM dwarf_skills ds
      WHERE ds.dwarf_id = em.dwarf_id
        AND ds.skill_id = skills.skill_id
        AND ds.date <= e.departure_date
      ORDER BY ds.date DESC
      LIMIT 1
    ) AS skill_before ON TRUE
    LEFT JOIN LATERAL (
      SELECT ds.level
      FROM dwarf_skills ds
      WHERE ds.dwarf_id = em.dwarf_id
        AND ds.skill_id = skills.skill_id
        AND ds.date >= e.departure_date
        AND ds.date <= e.return_date
      ORDER BY ds.date DESC
      LIMIT 1
    ) AS skill_after ON TRUE
    WHERE em.expedition_id = e.expedition_id
      AND skill_after.level IS NOT NULL
  ) AS si ON TRUE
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
      ORDER BY se.overall_success_score DESC, se.survival_rate DESC
    ),
    '[]'::jsonb
  )
) AS expeditions_report
FROM scored_expeditions se
;
