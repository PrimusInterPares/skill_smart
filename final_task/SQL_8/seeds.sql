-- ==========================================
-- Тестовые данные для Задачи 5*: Безопасность и угрозы крепости
-- ==========================================

-- 1. Зоны и локации крепости
INSERT INTO zones (zone_id, fortress_id, name, zone_type, description) VALUES
  (12, 1, 'Main Hall', 'interior', 'Central fortress hall'),
  (15, 1, 'Eastern Gate', 'entrance', 'Primary surface entrance'),
  (18, 1, 'Deep Caverns', 'subterranean', 'Lower cavern breach point')
ON CONFLICT (zone_id) DO NOTHING;

INSERT INTO
  locations (
    location_id,
    zone_id,
    name,
    zone_type,
    depth,
    access_points,
    fortification_level,
    wall_integrity,
    trap_density,
    choke_points
  )
VALUES
  (501, 12, 'Throne Room', 'hall', 120, '2', 'high', 'intact', 'low', '1'),
  (502, 15, 'Outer Gatehouse', 'gate', 10, '4', 'medium', 'damaged', 'high', '2'),
  (503, 15, 'Drawbridge Approach', 'corridor', 15, '2', 'medium', 'intact', 'medium', '1'),
  (504, 18, 'Magma Chasm Bridge', 'cavern', 210, '3', 'low', 'cracked', 'low', '3')
ON CONFLICT (location_id) DO NOTHING;

-- 2. Существа, наблюдения и территории
INSERT INTO creatures (creature_id, name, type, threat_level, active, estimated_population) VALUES
  (124, 'Bloodaxe Goblin Raider', 'Goblin', 3, TRUE, 20),
  (126, 'Nightstalker Goblin Scout', 'Goblin', 3, TRUE, 15),
  (158, 'Urist-Bane the Ash Beast', 'Forgotten Beast', 5, TRUE, 1),
  (160, 'Cave Troll Loner', 'Troll', 4, FALSE, 2)
ON CONFLICT (creature_id) DO NOTHING;

INSERT INTO creature_sightings (sighting_id, creature_id, location, date, witness_id) VALUES
  (701, 124, 'Eastern Ridge', '2025-05-10', 102),
  (702, 124, 'Eastern Gate', '2026-06-12', 104),
  (703, 126, 'Northern Woods', '2026-06-15', 106),
  (704, 158, 'Deep Caverns', '2026-05-28', 110)
ON CONFLICT (sighting_id) DO NOTHING;

INSERT INTO creature_territories (territory_id, creature_id, area, danger_level, distance_to_fortress) VALUES
  (801, 124, 150.0, 3, 1.2),
  (802, 126, 90.0, 2, 2.4),
  (803, 158, 40.0, 5, 3.5)
ON CONFLICT (territory_id) DO NOTHING;

-- 3. Защитные сооружения
INSERT INTO
  defense_structures (defense_structure_id, location_id, name, structure_type, condition, quality, built_date)
VALUES
  (182, 502, 'East Iron Drawbridge', 'Drawbridge', 'good', 'masterwork', '2024-03-01'),
  (183, 503, 'Spike Trap Gallery', 'Trap Corridor', 'good', 'superior', '2024-04-15'),
  (184, 503, 'Cage Trap Array', 'Trap Corridor', 'fair', 'well-crafted', '2024-05-10'),
  (185, 504, 'Magma Floodgate', 'Drawbridge', 'damaged', 'good', '2024-08-20')
ON CONFLICT (defense_structure_id) DO NOTHING;

-- 4. Нападения существ по годам (2024, 2025, 2026 для security_evolution) и использование укреплений
INSERT INTO
  creature_attacks (
    attack_id, creature_id, date, casualties, enemy_casualties, location_id, outcome, military_response_time_minutes
  )
VALUES
-- 2024: 2 отбиты, 1 прорыв -> 66.67%
  (9001, 124, '2024-04-10', 3, 10, 502, 'repelled', 35),
  (9002, 126, '2024-07-19', 5, 4, 504, 'breached', 65),
  (9003, 124, '2024-11-02', 1, 12, 503, 'repelled', 30),
  -- 2025: 3 отбиты, 1 прорыв -> 75.00% (+8.33)
  (9004, 124, '2025-02-14', 0, 14, 502, 'repelled', 25),
  (9005, 160, '2025-06-21', 4, 2, 504, 'breached', 60),
  (9006, 126, '2025-09-09', 1, 9, 503, 'repelled', 28),
  (9007, 124, '2025-12-18', 0, 11, 502, 'repelled', 22),
  -- 2026: 4 отбиты, 1 прорыв -> 80.00% (+5.00)
  (9008, 124, '2026-01-25', 0, 15, 502, 'repelled', 20),
  (9009, 158, '2026-03-14', 6, 1, 504, 'breached', 55),
  (9010, 126, '2026-04-30', 0, 8, 503, 'repelled', 18),
  (9011, 124, '2026-05-22', 1, 13, 502, 'repelled', 20),
  (9012, 126, '2026-06-18', 0, 10, 503, 'repelled', 15)
ON CONFLICT (attack_id) DO NOTHING;

INSERT INTO attack_defense_structures (attack_id, defense_structure_id, effectiveness, usage_notes) VALUES
  (9001, 182, 92.0, 'Raised bridge in time'),
  (9003, 183, 88.5, 'Spikes halted vanguard'),
  (9004, 182, 96.0, 'Full goblin squad trapped'),
  (9006, 184, 85.0, 'Captured 6 scouts'),
  (9007, 182, 95.5, 'Zero casualties defense'),
  (9008, 182, 97.0, 'Flawless bridge defense'),
  (9009, 185, 45.0, 'Floodgate jammed by beast'),
  (9010, 183, 91.0, 'Heavy trap damage'),
  (9012, 184, 89.0, 'Clean capture')
ON CONFLICT DO NOTHING;

-- 5. Зоны прикрытия военных отрядов
INSERT INTO military_coverage_zones (squad_id, zone_id, response_time_minutes, coverage_level) VALUES
  (401, 15, 25, 'primary'),
  (401, 18, 50, 'secondary'),
  (403, 12, 5, 'primary'),
  (403, 15, 20, 'primary')
ON CONFLICT DO NOTHING;
