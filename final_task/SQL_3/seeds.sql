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

INSERT INTO fortresses (
    fortress_id,
    name,
    location,
    founded_year,
    depth,
    population
) VALUES
(1, 'Ironhold', 'Northern Mountains', 1050, 220, 187),
(2, 'Silverdeep', 'Eastern Hills', 980, 150, 94);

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
(5, 'Borin', 95, 'Trader', 2);

INSERT INTO skills (
    skill_id,
    name,
    category,
    description,
    skill_type
) VALUES
(1, 'Mining', 'labor', 'Resource extraction', 'profession'),
(2, 'Smithing', 'craft', 'Metalworking', 'profession'),
(3, 'Leadership', 'command', 'Squad command', 'military');

INSERT INTO dwarf_skills (
    dwarf_id,
    skill_id,
    level,
    experience,
    date
) VALUES
(1, 1, 8, 1200, '2026-01-10'),
(2, 2, 6, 800, '2026-01-12'),
(4, 3, 5, 600, '2026-02-01');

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
(5, 'Copper', 'metal', 'common', 'Copper ore');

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
(2, 'Granite Quarry', 'quarry', 2, 80, 'moderate');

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
(2, 'Cave Spider', 'beast', 2, TRUE, 25);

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

INSERT INTO expeditions (
    expedition_id,
    destination,
    departure_date,
    return_date,
    status
) VALUES
(1, 'Old Caves', '2026-03-10', '2026-03-15', 'completed'),
(2, 'Surface Pass', '2026-04-05', NULL, 'planned');

INSERT INTO expedition_members (
    expedition_id,
    dwarf_id,
    role,
    survived
) VALUES
(1, 1, 'scout', TRUE),
(1, 3, 'guard', TRUE),
(2, 4, 'leader', NULL);

INSERT INTO expedition_sites (
    expedition_id,
    site_id,
    discovery_date,
    notes
) VALUES
(1, 1, '2026-03-11', 'Found iron vein'),
(1, 2, '2026-03-12', 'Quarry surveyed');

INSERT INTO expedition_creatures (
    expedition_id,
    creature_id,
    encounter_date,
    outcome
) VALUES
(1, 1, '2026-03-11', 'avoided'),
(1, 2, '2026-03-12', 'fought');

INSERT INTO expedition_equipment (
    expedition_id,
    equipment_id,
    quantity,
    return_condition
) VALUES
(1, 2, 5, 'good'),
(1, 3, 3, 'damaged');

INSERT INTO expedition_artifacts (
    artifact_id,
    expedition_id,
    discovery_date,
    value
) VALUES
(1, 1, '2026-03-13', 500);

INSERT INTO expedition_reports (
    report_id,
    expedition_id,
    author_id,
    title,
    content,
    creation_date
) VALUES
(1, 1, 1, 'Old Caves Survey', 'Caves contain iron and goblin traces.', '2026-03-16');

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
