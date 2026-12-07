BEGIN;

DELETE FROM security_recommendations;
DELETE FROM moon_phases;
DELETE FROM weather_records;
DELETE FROM fortress_events;
DELETE FROM expedition_reports;
DELETE FROM expedition_artifacts;
DELETE FROM expedition_equipment;
DELETE FROM expedition_creatures;
DELETE FROM expedition_sites;
DELETE FROM expedition_members;
DELETE FROM expeditions;
DELETE FROM military_coverage_zones;
DELETE FROM squad_movement;
DELETE FROM military_stations;
DELETE FROM squad_battle_participation;
DELETE FROM squad_equipment;
DELETE FROM squad_training;
DELETE FROM squad_battles;
DELETE FROM squad_operations;
DELETE FROM squad_members;
DELETE FROM military_squads;
DELETE FROM creature_territories;
DELETE FROM attack_defense_structures;
DELETE FROM creature_attacks;
DELETE FROM creature_sightings;
DELETE FROM creatures;
DELETE FROM defense_structures;
DELETE FROM dwarf_interests;
DELETE FROM trade_transactions;
DELETE FROM diplomatic_events;
DELETE FROM caravan_goods;
DELETE FROM traders;
DELETE FROM caravans;
DELETE FROM stockpile_contents;
DELETE FROM fortress_resources;
DELETE FROM stockpiles;
DELETE FROM extraction_sites;
DELETE FROM orders;
DELETE FROM project_zones;
DELETE FROM project_materials;
DELETE FROM project_dependencies;
DELETE FROM project_workers;
DELETE FROM projects;
DELETE FROM workshop_products;
DELETE FROM products;
DELETE FROM workshop_materials;
DELETE FROM dwarf_assignments;
DELETE FROM workshop_craftsdwarves;
DELETE FROM dwarf_equipment;
DELETE FROM equipment;
DELETE FROM workshops;
DELETE FROM locations;
DELETE FROM resources;
DELETE FROM dwarf_skills;
DELETE FROM skills;
DELETE FROM dwarves;
DELETE FROM zones;
DELETE FROM fortresses;

-- ============================================================================
-- БАЗОВЫЕ ДАННЫЕ КРЕПОСТЕЙ (из исходного seeds.sql)
-- ============================================================================

INSERT INTO fortresses (
    fortress_id,
    name,
    location,
    founded_year,
    depth,
    population
) VALUES
(1, 'Ironhold', 'Northern Mountains', 1050, 220, 187),
(2, 'Silverdeep', 'Eastern Hills', 980, 150, 94),
(100, 'Expedition Hold', 'Western Reach', 1120, 90, 42);

INSERT INTO zones (
    zone_id,
    fortress_id,
    name,
    zone_type,
    description
) VALUES
(1, 1, 'Gate District', 'defensive', 'Entrance area'),
(2, 1, 'Mining District', 'industrial', 'Mining area'),
(3, 2, 'Trade Quarter', 'commercial', 'Trading area');

INSERT INTO dwarves (
    dwarf_id,
    name,
    age,
    profession,
    fortress_id
) VALUES
(1, 'Urist', 84, 'Miner', 1),
(2, 'Doren', 102, 'Mason', 1),
(3, 'Kogan', 61, 'Recruit', 1),
(4, 'Masha', 77, 'Scout', 2),
(5, 'Borin', 95, 'Trader', 2),
-- Участники тестовых экспедиций (fortress_id = 100)
(1001, 'Urist Pathfinder', 71, 'Scout', 100),
(1002, 'Doren Stoneeye', 88, 'Guard', 100),
(1003, 'Kogan Deepwalk', 64, 'Scout', 100),
(1004, 'Masha Ironlamp', 59, 'Guard', 100),
(1005, 'Borin Mapmaker', 93, 'Cartographer', 100),
(1006, 'Sigun Coalhand', 47, 'Porter', 100),
(1007, 'Tholtig Redaxe', 76, 'Guard', 100),
(1008, 'Ingiz Hammerfall', 82, 'Guard', 100),
(1009, 'Zulban Greybeard', 101, 'Scout', 100),
(1010, 'Rith Craftstone', 55, 'Appraiser', 100),
(1011, 'Oddom Silentstep', 68, 'Scout', 100),
(1012, 'Fath Brightlamp', 61, 'Appraiser', 100),
-- Дополнительные дварфы для проверки граничных случаев (без навыков до, без роста навыков и т.д.)
(1013, 'Gimli Newcomer', 42, 'Recruit', 100),
(1014, 'Balin Veteran', 115, 'Guard', 100);

INSERT INTO skills (
    skill_id,
    name,
    category,
    description,
    skill_type
) VALUES
(1, 'Mining', 'labor', 'Resource extraction', 'profession'),
(2, 'Smithing', 'craft', 'Metalworking', 'profession'),
(3, 'Leadership', 'command', 'Squad command', 'military'),
(101, 'Exploration', 'exploration', 'Surveying and pathfinding', 'profession'),
(102, 'Cartography', 'exploration', 'Map making and surveying', 'profession'),
(103, 'Fighter', 'military', 'Close combat training', 'military'),
(104, 'Appraisal', 'social', 'Valuing goods and artifacts', 'profession');

INSERT INTO resources (
    resource_id,
    name,
    type,
    rarity,
    description
) VALUES
(1, 'Iron', 'metal', 'common', 'Iron ore'),
(2, 'Granite', 'stone', 'common', 'Construction stone'),
(3, 'Mushroom', 'food', 'common', 'Edible fungus'),
(4, 'Timber', 'wood', 'common', 'Construction wood'),
(5, 'Copper', 'metal', 'common', 'Copper ore'),
(101, 'Mithral', 'metal', 'legendary', 'Deep vein metal'),
(102, 'Ancient Relic', 'artifact', 'rare', 'Pre-fall craftsmanship');

INSERT INTO locations (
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
) VALUES
(1, 1, 'Main Gate', 'defensive', 5, 'Gate tunnel', 'high', 'good', 'medium', 'high'),
(2, 2, 'Ore Shaft', 'industrial', 40, 'Shaft entrance', 'medium', 'average', 'low', 'medium'),
(3, 3, 'Market Square', 'commercial', 10, 'Open square', 'low', 'n/a', 'low', 'low');

INSERT INTO workshops (
    workshop_id,
    name,
    type,
    quality,
    fortress_id
) VALUES
(1, 'Masonry Workshop', 'masonry', 'superior', 1),
(2, 'Smelter', 'smelting', 'well-crafted', 1),
(3, 'Carpenter Workshop', 'carpentry', 'standard', 2);

INSERT INTO equipment (
    equipment_id,
    name,
    type,
    material_id,
    quality
) VALUES
(1, 'Iron Axe', 'weapon', 1, 'good'),
(2, 'Copper Pick', 'tool', 5, 'standard'),
(3, 'Wooden Shield', 'armor', 4, 'standard');

INSERT INTO dwarf_equipment (
    dwarf_id,
    equipment_id,
    quality,
    equipped_date
) VALUES
(1, 1, 'good', '2026-01-15'),
(2, 2, 'standard', '2026-01-20');

INSERT INTO workshop_craftsdwarves (
    workshop_id,
    dwarf_id,
    assignment_date,
    role
) VALUES
(1, 2, '2026-02-01', 'mason'),
(2, 1, '2026-02-02', 'smelter');

INSERT INTO dwarf_assignments (
    assignment_id,
    dwarf_id,
    assignment_type,
    start_date,
    end_date
) VALUES
(1, 1, 'mining', '2026-02-01', NULL),
(2, 2, 'construction', '2026-02-01', '2026-12-31');

INSERT INTO workshop_materials (
    workshop_id,
    material_id,
    is_input,
    quantity
) VALUES
(1, 2, TRUE, 100),
(2, 1, TRUE, 50),
(1, 1, FALSE, 20);

INSERT INTO products (
    product_id,
    name,
    type,
    quality,
    material_id,
    value,
    created_by,
    workshop_id
) VALUES
(1, 'Stone Block', 'construction', 'standard', 2, 10, 2, 1),
(2, 'Iron Bar', 'metal', 'good', 1, 25, 1, 2);

INSERT INTO workshop_products (
    workshop_id,
    product_id,
    production_date,
    quantity
) VALUES
(1, 1, '2026-02-10', 40),
(2, 2, '2026-02-11', 15);

INSERT INTO projects (
    project_id,
    name,
    type,
    status,
    priority,
    workshop_id
) VALUES
(1, 'Fortify Gate', 'construction', 'active', 1, 1),
(2, 'Expand Smelter', 'industry', 'planned', 2, 2);

INSERT INTO project_workers (
    project_id,
    dwarf_id,
    assignment_date,
    role
) VALUES
(1, 2, '2026-02-01', 'mason'),
(2, 1, '2026-02-05', 'laborer');

INSERT INTO project_dependencies (
    project_id,
    dependent_project_id,
    dependency_type
) VALUES
(2, 1, 'finish_to_start');

INSERT INTO project_materials (
    project_id,
    material_id,
    quantity_required,
    quantity_available
) VALUES
(1, 2, 200, 150),
(2, 1, 80, 50);

INSERT INTO project_zones (
    project_id,
    zone_id,
    area,
    purpose
) VALUES
(1, 1, 120, 'fortification'),
(2, 2, 80, 'industry');

INSERT INTO orders (
    order_id,
    project_id,
    description,
    creation_date,
    priority,
    status
) VALUES
(1, 1, 'Produce stone blocks', '2026-02-01', 1, 'open');

INSERT INTO extraction_sites (
    site_id,
    name,
    type,
    resource_id,
    depth,
    accessibility
) VALUES
(1, 'Iron Vein', 'vein', 1, 120, 'easy'),
(2, 'Granite Quarry', 'quarry', 2, 80, 'moderate'),
(101, 'Ruined Vault', 'ruins', 102, 140, 'hard'),
(102, 'Mithral Seam', 'vein', 101, 210, 'hard'),
(103, 'Collapsed Archive', 'ruins', 102, 160, 'moderate'),
(104, 'Echo Chamber', 'cavern', 101, 180, 'moderate'),
(105, 'Sunken Gallery', 'cavern', 102, 240, 'hard'),
(106, 'Old Gatehouse', 'ruins', 102, 60, 'easy'),
(107, 'Broken Throne Hall', 'ruins', 102, 90, 'moderate'),
(108, 'Deep Cistern', 'cavern', 101, 150, 'moderate'),
(109, 'Sealed Treasury', 'ruins', 102, 120, 'hard'),
(110, 'Icebound Crevice', 'cavern', 101, 70, 'hard'),
(111, 'Sunless Rift', 'cavern', 101, 300, 'hard'),
(112, 'Crystal Grotto', 'cavern', 101, 195, 'moderate');

INSERT INTO stockpiles (
    stockpile_id,
    name,
    location_id,
    capacity,
    status
) VALUES
(1, 'Main Stockpile', 1, 1000, 'active');

INSERT INTO fortress_resources (
    fortress_id,
    resource_id,
    quantity,
    discovery_date
) VALUES
(1, 1, 320, '2026-01-14'),
(1, 2, 940, '2026-02-03'),
(2, 4, 500, '2026-01-20');

INSERT INTO stockpile_contents (
    stockpile_id,
    resource_id,
    quantity,
    quality
) VALUES
(1, 2, 300, 'standard');

INSERT INTO caravans (
    caravan_id,
    arrival_date,
    departure_date,
    civilization_type,
    fortress_id
) VALUES
(1, '2026-03-01', '2026-03-05', 'mountain', 1),
(2, '2026-04-01', '2026-04-04', 'elven', 2);

INSERT INTO traders (
    trader_id,
    name,
    race,
    caravan_id,
    specialty
) VALUES
(1, 'Grim', 'dwarf', 1, 'metals'),
(2, 'Fael', 'elf', 2, 'timber');

INSERT INTO caravan_goods (
    goods_id,
    caravan_id,
    name,
    type,
    quantity,
    value,
    material_type,
    price_fluctuation,
    original_product_id
) VALUES
(1, 1, 'Iron Bars', 'EXPORT', 20, 50, 'metal', 0.05, 2),
(2, 2, 'Timber', 'IMPORT', 100, 5, 'wood', -0.02, NULL);

INSERT INTO diplomatic_events (
    event_id,
    caravan_id,
    type,
    outcome,
    date,
    relationship_change,
    civilization_type
) VALUES
(1, 1, 'trade_agreement', 'success', '2026-03-02', 5, 'mountain');

INSERT INTO trade_transactions (
    transaction_id,
    caravan_id,
    date,
    fortress_items,
    caravan_items,
    value,
    balance_direction
) VALUES
(1, 1, '2026-03-03', 'stone blocks', 'iron bars', 120, 'fortress');

INSERT INTO dwarf_interests (
    dwarf_id,
    goods_type,
    interest_level
) VALUES
(1, 'metals', 8),
(4, 'timber', 6);

INSERT INTO defense_structures (
    defense_structure_id,
    location_id,
    name,
    structure_type,
    condition,
    quality,
    built_date
) VALUES
(1, 1, 'Gate Wall', 'wall', 'good', 'superior', '2026-01-05');

INSERT INTO creatures (
    creature_id,
    name,
    type,
    threat_level,
    active,
    estimated_population
) VALUES
(1, 'Goblin', 'humanoid', 3, TRUE, 40),
(2, 'Cave Spider', 'beast', 2, TRUE, 25),
(101, 'Cave Troll', 'beast', 4, TRUE, 12),
(102, 'Goblin Warband', 'humanoid', 3, TRUE, 35),
(103, 'Forgotten Beast', 'aberration', 5, TRUE, 1);

INSERT INTO creature_sightings (
    sighting_id,
    creature_id,
    location,
    date,
    witness_id
) VALUES
(1, 1, 'Dark Tunnel', '2026-02-15', 1),
(2, 2, 'Lower Mines', '2026-02-18', 2);

INSERT INTO creature_attacks (
    attack_id,
    creature_id,
    date,
    casualties,
    enemy_casualties,
    location_id,
    outcome,
    military_response_time_minutes
) VALUES
(1, 1, '2026-02-20', 1, 6, 1, 'repelled', 12),
(2, 2, '2026-02-25', 0, 2, 2, 'repelled', 8);

INSERT INTO attack_defense_structures (
    attack_id,
    defense_structure_id,
    effectiveness,
    usage_notes
) VALUES
(1, 1, 0.9, 'Gate wall held'),
(2, 1, 0.6, 'Traps used near gate');

INSERT INTO creature_territories (
    territory_id,
    creature_id,
    area,
    danger_level,
    distance_to_fortress
) VALUES
(1, 1, 15, 3, 2.5),
(2, 2, 8, 2, 1.2);

INSERT INTO military_squads (
    squad_id,
    name,
    formation_type,
    leader_id,
    fortress_id
) VALUES
(1, 'Axe Guard', 'axe', 1, 1),
(2, 'Hammer Patrol', 'hammer', 2, 1),
(3, 'Silver Watch', 'crossbow', 4, 2);

INSERT INTO squad_members (
    squad_id,
    dwarf_id,
    join_date,
    role,
    exit_date,
    exit_reason
) VALUES
(1, 1, '2026-01-05', 'captain', NULL, NULL),
(1, 3, '2026-01-10', 'recruit', NULL, NULL),
(2, 2, '2026-01-12', 'soldier', NULL, NULL);

INSERT INTO squad_operations (
    operation_id,
    squad_id,
    type,
    start_date,
    end_date,
    status
) VALUES
(1, 1, 'patrol', '2026-02-20', '2026-02-21', 'completed');

INSERT INTO squad_battles (
    report_id,
    squad_id,
    date,
    outcome,
    enemy_type,
    casualties,
    enemy_casualties
) VALUES
(1, 1, '2026-02-20', 'victory', 'goblin', 1, 6);

INSERT INTO squad_training (
    schedule_id,
    squad_id,
    type,
    frequency,
    location_id,
    effectiveness,
    duration_hours,
    date
) VALUES
(1, 1, 'axe', 'weekly', 1, 0.8, 4, '2026-02-10');

INSERT INTO squad_equipment (
    squad_id,
    equipment_id,
    quantity,
    issued_date
) VALUES
(1, 1, 10, '2026-01-06');

INSERT INTO squad_battle_participation (
    squad_id,
    attack_id,
    role,
    outcome
) VALUES
(1, 1, 'primary', 'success');

INSERT INTO military_stations (
    station_id,
    squad_id,
    location_id,
    name,
    status,
    established_date,
    disbanded_date
) VALUES
(1, 1, 1, 'Gate Barracks', 'active', '2026-01-05', NULL);

INSERT INTO squad_movement (
    movement_id,
    squad_id,
    zone_id,
    movement_date,
    start_time,
    end_time,
    duration_hours,
    notes
) VALUES
(1, 1, 1, '2026-02-20', '08:00', '12:00', 4, 'Gate patrol'),
(2, 2, 2, '2026-02-21', '13:00', '17:00', 4, 'Mine patrol');

INSERT INTO military_coverage_zones (
    squad_id,
    zone_id,
    response_time_minutes,
    coverage_level
) VALUES
(1, 1, 10, 'high'),
(2, 2, 15, 'medium');

-- ============================================================================
-- ЭКСПЕДИЦИИ: ЭТАЛОННЫЕ И ГРАНИЧНЫЕ КЕЙСЫ ДЛЯ ЗАДАЧИ 1*
-- ============================================================================
-- 1:   Базовая экспедиция из первой части сидов (унифицирован регистр status -> 'Completed')
-- 101: Эталон из примера (Ancient Ruins: survival=71.43, value=28500, sites=3, encounters=66.67, skill=+14, duration=44)
-- 102: Эталон из примера (Deep Caverns: survival=80.00, value=42000, sites=2, encounters=83.33, skill=+18, duration=38)
-- 103: Эталон из примера (Abandoned Fortress: survival=50.00, value=56000, sites=4, encounters=42.86, skill=+23, duration=62)
-- 104: Провальная экспедиция (низкая выживаемость 25%, 0 артефактов, 0 новых мест, 25% встреч, отрицательный/нулевой итог)
-- 105: "Пустая" завершённая экспедиция (100% выжили, артефакт с NULL ценой, 0 встреч с существами -> проверка деления на 0!)
-- 106: Активная экспедиция (не должна попадать в выборку Completed)
-- 107: Отменённая экспедиция (не должна попадать в выборку Completed)
-- 108: Спец-кейс для проверки сложных условий (неизвестный статус выживания NULL у части отряда, новичок без базового навыка, повторное посещение уже открытого места)

INSERT INTO expeditions (
    expedition_id,
    destination,
    departure_date,
    return_date,
    status
) VALUES
(1, 'Old Caves', '2026-03-10', '2026-03-15', 'Completed'),
(101, 'Ancient Ruins', '2026-04-01', '2026-05-15', 'Completed'),
(102, 'Deep Caverns', '2026-06-01', '2026-07-09', 'Completed'),
(103, 'Abandoned Fortress', '2026-01-05', '2026-03-08', 'Completed'),
(104, 'Frozen Pass', '2026-08-01', '2026-08-20', 'Completed'),
(105, 'Barren Tunnels', '2026-09-01', '2026-09-05', 'Completed'),
(106, 'Sunless Depths', '2026-11-01', NULL, 'Active'),
(107, 'Collapsed Gallery', '2025-12-01', '2025-12-02', 'Cancelled'),
(108, 'Crystal Depths', '2026-09-10', '2026-09-30', 'Completed');

INSERT INTO expedition_members (
    expedition_id,
    dwarf_id,
    role,
    survived
) VALUES
-- Экспедиция 1: 2 из 2 (100.00%)
(1, 1, 'scout', TRUE),
(1, 3, 'guard', TRUE),
-- Экспедиция 101: 5 из 7 (71.43%)
(101, 1001, 'leader', TRUE),
(101, 1002, 'guard', TRUE),
(101, 1003, 'scout', TRUE),
(101, 1004, 'guard', TRUE),
(101, 1005, 'cartographer', TRUE),
(101, 1006, 'porter', FALSE),
(101, 1007, 'guard', FALSE),
-- Экспедиция 102: 4 из 5 (80.00%)
(102, 1008, 'leader', TRUE),
(102, 1009, 'scout', TRUE),
(102, 1010, 'appraiser', TRUE),
(102, 1011, 'scout', TRUE),
(102, 1012, 'appraiser', FALSE),
-- Экспедиция 103: 3 из 6 (50.00%)
(103, 1001, 'leader', TRUE),
(103, 1003, 'scout', FALSE),
(103, 1005, 'cartographer', TRUE),
(103, 1007, 'guard', FALSE),
(103, 1009, 'scout', TRUE),
(103, 1011, 'scout', FALSE),
-- Экспедиция 104: 1 из 4 (25.00%)
(104, 1002, 'leader', TRUE),
(104, 1004, 'guard', FALSE),
(104, 1006, 'porter', FALSE),
(104, 1008, 'guard', FALSE),
-- Экспедиция 105: 2 из 2 (100.00%)
(105, 1010, 'leader', TRUE),
(105, 1012, 'appraiser', TRUE),
-- Экспедиция 106 (Active)
(106, 1001, 'leader', NULL),
(106, 1002, 'guard', NULL),
(106, 1003, 'scout', NULL),
-- Экспедиция 108: 2 выжили, 1 погиб, 1 пропал без вести (survived = NULL -> 2/3 = 66.67%)
(108, 1013, 'scout', TRUE),
(108, 1014, 'guard', TRUE),
(108, 1004, 'guard', FALSE),
(108, 1006, 'porter', NULL);

INSERT INTO expedition_sites (
    expedition_id,
    site_id,
    discovery_date,
    notes
) VALUES
-- Экспедиция 1: 2 новых места
(1, 1, '2026-03-11', 'Found iron vein'),
(1, 2, '2026-03-12', 'Quarry surveyed'),
-- Экспедиция 101: 3 новых места (101, 102, 103) + 1 открытое ДО старта экспедиции (104 от 2026-03-01)
(101, 101, '2026-04-10', 'Vault entrance cleared'),
(101, 102, '2026-04-22', 'Mithral seam mapped'),
(101, 103, '2026-05-05', 'Archive partially readable'),
(101, 104, '2026-03-01', 'Already known before departure'),
-- Экспедиция 102: 2 новых места (104 перенесена как новое открытие именно в 102, и 105)
(102, 104, '2026-06-12', 'Chamber surveyed'),
(102, 105, '2026-06-28', 'Flooded gallery reached'),
-- Экспедиция 103: 4 новых места (106, 107, 108, 109)
(103, 106, '2026-01-12', 'Gatehouse secured'),
(103, 107, '2026-01-28', 'Throne hall collapsed'),
(103, 108, '2026-02-10', 'Cistern drained'),
(103, 109, '2026-02-25', 'Treasury seal broken'),
-- Экспедиция 104: 1 новое место (110)
(104, 110, '2026-08-10', 'Crevice blocked by ice'),
-- Экспедиция 106 (Active)
(106, 111, '2026-11-12', 'Rift edge reached'),
-- Экспедиция 108: 1 новое место (112) + 1 повторное посещение (101, уже открыто в экспедиции 101)
(108, 112, '2026-09-18', 'Crystal Grotto discovered'),
(108, 101, '2026-09-22', 'Revisited Ruined Vault');

INSERT INTO expedition_creatures (
    expedition_id,
    creature_id,
    encounter_date,
    outcome
) VALUES
-- Экспедиция 1: 1 благоприятный (avoided), 1 неблагоприятный (fought -> заменим на defeat для однозначности) -> 50.00%
(1, 1, '2026-03-11', 'avoided'),
(1, 2, '2026-03-12', 'defeat'),
-- Экспедиция 101: 2 благоприятных (victory, avoided) из 3 (1 defeat) -> 66.67%
(101, 101, '2026-04-10', 'victory'),
(101, 102, '2026-04-20', 'avoided'),
(101, 103, '2026-05-01', 'defeat'),
-- Экспедиция 102: 5 благоприятных (victory, avoided, negotiated, victory, avoided) из 6 (1 defeat) -> 83.33%
(102, 101, '2026-06-05', 'victory'),
(102, 102, '2026-06-10', 'avoided'),
(102, 103, '2026-06-15', 'negotiated'),
(102, 101, '2026-06-20', 'victory'),
(102, 102, '2026-06-25', 'avoided'),
(102, 103, '2026-07-01', 'defeat'),
-- Экспедиция 103: 3 благоприятных (victory, avoided, negotiated) из 7 (defeat, fled, ambushed, defeat) -> 42.86%
(103, 101, '2026-01-10', 'victory'),
(103, 102, '2026-01-15', 'avoided'),
(103, 103, '2026-01-20', 'negotiated'),
(103, 101, '2026-01-25', 'defeat'),
(103, 102, '2026-02-01', 'fled'),
(103, 103, '2026-02-10', 'ambushed'),
(103, 101, '2026-02-20', 'defeat'),
-- Экспедиция 104: 1 благоприятный (avoided) из 4 (defeat, fled, ambushed) -> 25.00%
(104, 102, '2026-08-05', 'avoided'),
(104, 101, '2026-08-08', 'defeat'),
(104, 103, '2026-08-12', 'fled'),
(104, 101, '2026-08-15', 'ambushed'),
-- Экспедиция 105: 0 встреч (проверка NULLIF / отсутствия записей)
-- Экспедиция 106 (Active)
(106, 101, '2026-11-10', 'avoided'),
-- Экспедиция 108: 2 из 2 благоприятных (100.00%)
(108, 101, '2026-09-14', 'victory'),
(108, 102, '2026-09-25', 'negotiated');

INSERT INTO expedition_artifacts (
    artifact_id,
    expedition_id,
    discovery_date,
    value
) VALUES
-- Экспедиция 1: 500
(1, 1, '2026-03-13', 500),
-- Экспедиция 101: 28500 (3 артефакта)
(101, 101, '2026-04-12', 12000),
(102, 101, '2026-04-25', 9500),
(103, 101, '2026-05-06', 7000),
-- Экспедиция 102: 42000 (4 артефакта)
(104, 102, '2026-06-14', 10000),
(105, 102, '2026-06-20', 12000),
(106, 102, '2026-06-27', 9000),
(107, 102, '2026-07-03', 11000),
-- Экспедиция 103: 56000 (5 артефактов)
(108, 103, '2026-01-15', 12000),
(109, 103, '2026-01-30', 11000),
(110, 103, '2026-02-12', 10000),
(111, 103, '2026-02-20', 13000),
(112, 103, '2026-03-01', 10000),
-- Экспедиция 105: артефакт с неоценённой стоимостью (NULL -> 0)
(113, 105, '2026-09-03', NULL),
-- Экспедиция 108: 15000
(114, 108, '2026-09-19', 15000);

INSERT INTO expedition_equipment (
    expedition_id,
    equipment_id,
    quantity,
    return_condition
) VALUES
(1, 2, 5, 'good'),
(1, 3, 3, 'damaged');

INSERT INTO expedition_reports (
    report_id,
    expedition_id,
    author_id,
    title,
    content,
    creation_date
) VALUES
(1, 1, 1, 'Old Caves Survey', 'Caves contain iron and goblin traces.', '2026-03-16'),
(101, 101, 1001, 'Ancient Ruins Report', 'Vault cleared, mithral vein mapped.', '2026-05-16');

-- ============================================================================
-- НАВЫКИ ДВАРФОВ: СИНХРОНИЗИРОВАННЫЕ С ДАТАМИ ВОЗВРАЩЕНИЯ ИЗ ЭКСПЕДИЦИЙ
-- ============================================================================
-- Даты фиксируются в день возвращения (return_date) или внутри периода экспедиции,
-- чтобы сравнение "до (<= departure_date)" и "после (<= return_date)" работало без костылей.

INSERT INTO dwarf_skills (
    dwarf_id,
    skill_id,
    level,
    experience,
    date
) VALUES
-- Базовые навыки дварфов крепостей 1 и 2
(1, 1, 8, 1200, '2026-01-10'),
(1, 1, 9, 1450, '2026-03-15'), -- +1 за экспедицию 1 (возврат 2026-03-15)
(2, 2, 6, 800, '2026-01-12'),
(3, 3, 1, 100, '2026-03-09'),
(3, 3, 3, 300, '2026-03-15'), -- +2 за экспедицию 1 (итого по экспедиции 1 = +3)
(4, 3, 5, 600, '2026-02-01'),

-- Экспедиция 103 (2026-01-05 .. 2026-03-08) -> Итоговый прирост = +23
-- 1001: Exploration 3->7 (+4)
(1001, 101, 3, 300, '2026-01-04'),
(1001, 101, 7, 700, '2026-03-08'),
-- 1003: Exploration 2->6 (+4), Cartography 1->2 (+1)
(1003, 101, 2, 200, '2026-01-04'),
(1003, 101, 6, 600, '2026-03-08'),
(1003, 102, 1, 100, '2026-01-04'),
(1003, 102, 2, 200, '2026-03-08'),
-- 1005: Exploration 2->6 (+4), Cartography 1->4 (+3)
(1005, 101, 2, 200, '2026-01-04'),
(1005, 101, 6, 600, '2026-03-08'),
(1005, 102, 1, 100, '2026-01-04'),
(1005, 102, 4, 400, '2026-03-08'),
-- 1007: Exploration 1->3 (+2), Fighter 1->2 (+1)
(1007, 101, 1, 100, '2026-01-04'),
(1007, 101, 3, 300, '2026-03-08'),
(1007, 103, 1, 100, '2026-01-04'),
(1007, 103, 2, 200, '2026-03-08'),
-- 1009: Exploration 3->5 (+2)
(1009, 101, 3, 300, '2026-01-04'),
(1009, 101, 5, 500, '2026-03-08'),
-- 1011: Exploration 2->4 (+2)
(1011, 101, 2, 200, '2026-01-04'),
(1011, 101, 4, 400, '2026-03-08'),

-- Экспедиция 101 (2026-04-01 .. 2026-05-15) -> Итоговый прирост = +14
-- 1001: Exploration 7->9 (+2)
(1001, 101, 9, 900, '2026-05-15'),
-- 1002: Exploration 4->5 (+1), Fighter 5->6 (+1)
(1002, 101, 4, 400, '2026-03-31'),
(1002, 101, 5, 500, '2026-05-15'),
(1002, 103, 5, 500, '2026-03-31'),
(1002, 103, 6, 600, '2026-05-15'),
-- 1003: Exploration 6->7 (+1), Cartography 2->3 (+1), Fighter 2->3 (+1)
(1003, 101, 7, 700, '2026-05-15'),
(1003, 102, 3, 300, '2026-05-15'),
(1003, 103, 2, 200, '2026-04-01'),
(1003, 103, 3, 300, '2026-05-15'),
-- 1004: Exploration 3->4 (+1), Fighter 4->4 (0)
(1004, 101, 3, 300, '2026-03-31'),
(1004, 101, 4, 400, '2026-05-15'),
(1004, 103, 4, 400, '2026-03-31'),
-- 1005: Exploration 6->7 (+1), Cartography 4->6 (+2)
(1005, 101, 7, 700, '2026-05-15'),
(1005, 102, 6, 600, '2026-05-15'),
-- 1006: Exploration 2->3 (+1), Appraisal 0->1 (+1)
(1006, 101, 2, 200, '2026-03-31'),
(1006, 101, 3, 300, '2026-05-15'),
(1006, 104, 1, 100, '2026-05-15'),
-- 1007: Exploration 3->4 (+1)
(1007, 101, 4, 400, '2026-05-15'),

-- Экспедиция 102 (2026-06-01 .. 2026-07-09) -> Итоговый прирост = +18
-- 1008: Exploration 5->8 (+3), Fighter 8->8 (0)
(1008, 101, 5, 500, '2026-05-31'),
(1008, 101, 8, 800, '2026-07-09'),
(1008, 103, 8, 800, '2026-05-31'),
-- 1009: Exploration 5->9 (+4), Cartography 3->5 (+2)
(1009, 101, 9, 900, '2026-07-09'),
(1009, 102, 3, 300, '2026-05-31'),
(1009, 102, 5, 500, '2026-07-09'),
-- 1010: Exploration 3->5 (+2), Appraisal 6->8 (+2)
(1010, 101, 3, 300, '2026-05-31'),
(1010, 101, 5, 500, '2026-07-09'),
(1010, 104, 6, 600, '2026-05-31'),
(1010, 104, 8, 800, '2026-07-09'),
-- 1011: Exploration 4->6 (+2), Cartography 2->3 (+1)
(1011, 101, 6, 600, '2026-07-09'),
(1011, 102, 2, 200, '2026-05-31'),
(1011, 102, 3, 300, '2026-07-09'),
-- 1012: Exploration 4->5 (+1), Appraisal 5->6 (+1)
(1012, 101, 4, 400, '2026-05-31'),
(1012, 101, 5, 500, '2026-07-09'),
(1012, 104, 5, 500, '2026-05-31'),
(1012, 104, 6, 600, '2026-07-09'),

-- Экспедиция 104 (2026-08-01 .. 2026-08-20) -> Итоговый прирост = +3
-- 1002: Exploration 5->6 (+1), Fighter 6->7 (+1)
(1002, 101, 6, 600, '2026-08-20'),
(1002, 103, 7, 700, '2026-08-20'),
-- 1004: Exploration 4->5 (+1)
(1004, 101, 5, 500, '2026-08-20'),

-- Экспедиция 105 (2026-09-01 .. 2026-09-05) -> Итоговый прирост = 0 (навыки не выросли)
(1010, 101, 5, 500, '2026-09-05'),
(1012, 101, 5, 500, '2026-09-05'),

-- Экспедиция 108 (2026-09-10 .. 2026-09-30) -> Итоговый прирост = +5
-- 1013 (новичок без записи до старта: 0 -> 3 по Exploration = +3)
(1013, 101, 3, 300, '2026-09-30'),
-- 1014 (ветеран: Fighter 9 -> 11 = +2)
(1014, 103, 9, 900, '2026-09-01'),
(1014, 103, 11, 1100, '2026-09-30'),

-- Активная экспедиция 106 (старт 2026-11-01)
(1001, 101, 10, 1000, '2026-11-15');

-- ============================================================================
-- ОСТАЛЬНЫЕ СОБЫТИЯ И ЗАПИСИ КРЕПОСТЕЙ (из исходного seeds.sql)
-- ============================================================================

INSERT INTO fortress_events (
    event_id,
    fortress_id,
    event_type,
    event_date,
    severity,
    description
) VALUES
(1, 1, 'creature_attack', '2026-02-20', 'medium', 'Goblin attack at main gate'),
(2, 2, 'caravan_arrival', '2026-04-01', 'low', 'Elven caravan arrived');

INSERT INTO weather_records (
    weather_record_id,
    record_date,
    weather_type,
    temperature,
    precipitation,
    wind_speed,
    notes
) VALUES
(1, '2026-11-26', 'snow', -2, 5, 12, 'Cold day'),
(2, '2026-11-27', 'overcast', 1, 0, 7, 'Calm');

INSERT INTO moon_phases (
    moon_phase_id,
    phase_date,
    phase_name,
    description
) VALUES
(1, '2026-11-26', 'first_quarter', 'Waxing moon'),
(2, '2026-11-27', 'waxing_gibbous', 'Approaching full moon');

INSERT INTO security_recommendations (
    recommendation_id,
    fortress_id,
    title,
    description,
    priority,
    status,
    creation_date
) VALUES
(1, 1, 'Reinforce main gate', 'Add more traps near gate', 1, 'open', '2026-02-21'),
(2, 2, 'Patrol trade road', 'Increase patrols before caravan arrival', 2, 'open', '2026-03-25');

COMMIT;
