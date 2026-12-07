BEGIN;

DROP TABLE IF EXISTS SECURITY_RECOMMENDATIONS CASCADE;
DROP TABLE IF EXISTS MOON_PHASES CASCADE;
DROP TABLE IF EXISTS WEATHER_RECORDS CASCADE;
DROP TABLE IF EXISTS FORTRESS_EVENTS CASCADE;
DROP TABLE IF EXISTS EXPEDITION_REPORTS CASCADE;
DROP TABLE IF EXISTS EXPEDITION_ARTIFACTS CASCADE;
DROP TABLE IF EXISTS EXPEDITION_EQUIPMENT CASCADE;
DROP TABLE IF EXISTS EXPEDITION_CREATURES CASCADE;
DROP TABLE IF EXISTS EXPEDITION_SITES CASCADE;
DROP TABLE IF EXISTS EXPEDITION_MEMBERS CASCADE;
DROP TABLE IF EXISTS EXPEDITIONS CASCADE;
DROP TABLE IF EXISTS MILITARY_COVERAGE_ZONES CASCADE;
DROP TABLE IF EXISTS SQUAD_MOVEMENT CASCADE;
DROP TABLE IF EXISTS MILITARY_STATIONS CASCADE;
DROP TABLE IF EXISTS SQUAD_BATTLE_PARTICIPATION CASCADE;
DROP TABLE IF EXISTS SQUAD_EQUIPMENT CASCADE;
DROP TABLE IF EXISTS SQUAD_TRAINING CASCADE;
DROP TABLE IF EXISTS SQUAD_BATTLES CASCADE;
DROP TABLE IF EXISTS SQUAD_OPERATIONS CASCADE;
DROP TABLE IF EXISTS SQUAD_MEMBERS CASCADE;
DROP TABLE IF EXISTS MILITARY_SQUADS CASCADE;
DROP TABLE IF EXISTS CREATURE_TERRITORIES CASCADE;
DROP TABLE IF EXISTS ATTACK_DEFENSE_STRUCTURES CASCADE;
DROP TABLE IF EXISTS CREATURE_ATTACKS CASCADE;
DROP TABLE IF EXISTS CREATURE_SIGHTINGS CASCADE;
DROP TABLE IF EXISTS CREATURES CASCADE;
DROP TABLE IF EXISTS DEFENSE_STRUCTURES CASCADE;
DROP TABLE IF EXISTS DWARF_INTERESTS CASCADE;
DROP TABLE IF EXISTS TRADE_TRANSACTIONS CASCADE;
DROP TABLE IF EXISTS DIPLOMATIC_EVENTS CASCADE;
DROP TABLE IF EXISTS CARAVAN_GOODS CASCADE;
DROP TABLE IF EXISTS TRADERS CASCADE;
DROP TABLE IF EXISTS CARAVANS CASCADE;
DROP TABLE IF EXISTS STOCKPILE_CONTENTS CASCADE;
DROP TABLE IF EXISTS FORTRESS_RESOURCES CASCADE;
DROP TABLE IF EXISTS STOCKPILES CASCADE;
DROP TABLE IF EXISTS EXTRACTION_SITES CASCADE;
DROP TABLE IF EXISTS ORDERS CASCADE;
DROP TABLE IF EXISTS PROJECT_ZONES CASCADE;
DROP TABLE IF EXISTS PROJECT_MATERIALS CASCADE;
DROP TABLE IF EXISTS PROJECT_DEPENDENCIES CASCADE;
DROP TABLE IF EXISTS PROJECT_WORKERS CASCADE;
DROP TABLE IF EXISTS PROJECTS CASCADE;
DROP TABLE IF EXISTS WORKSHOP_PRODUCTS CASCADE;
DROP TABLE IF EXISTS PRODUCTS CASCADE;
DROP TABLE IF EXISTS WORKSHOP_MATERIALS CASCADE;
DROP TABLE IF EXISTS DWARF_ASSIGNMENTS CASCADE;
DROP TABLE IF EXISTS WORKSHOP_CRAFTSDWARVES CASCADE;
DROP TABLE IF EXISTS DWARF_EQUIPMENT CASCADE;
DROP TABLE IF EXISTS EQUIPMENT CASCADE;
DROP TABLE IF EXISTS WORKSHOPS CASCADE;
DROP TABLE IF EXISTS LOCATIONS CASCADE;
DROP TABLE IF EXISTS RESOURCES CASCADE;
DROP TABLE IF EXISTS DWARF_SKILLS CASCADE;
DROP TABLE IF EXISTS SKILLS CASCADE;
DROP TABLE IF EXISTS DWARVES CASCADE;
DROP TABLE IF EXISTS ZONES CASCADE;
DROP TABLE IF EXISTS FORTRESSES CASCADE;

CREATE TABLE FORTRESSES (
    fortress_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    location TEXT,
    founded_year INTEGER,
    depth INTEGER,
    population INTEGER
);

CREATE TABLE ZONES (
    zone_id INTEGER PRIMARY KEY,
    fortress_id INTEGER REFERENCES FORTRESSES(fortress_id) ON DELETE CASCADE,
    name TEXT NOT NULL,
    zone_type TEXT,
    description TEXT
);

CREATE TABLE DWARVES (
    dwarf_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    age INTEGER,
    profession TEXT,
    fortress_id INTEGER REFERENCES FORTRESSES(fortress_id) ON DELETE CASCADE
);

CREATE TABLE SKILLS (
    skill_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    category TEXT,
    description TEXT,
    skill_type TEXT
);

CREATE TABLE DWARF_SKILLS (
    dwarf_id INTEGER NOT NULL REFERENCES DWARVES(dwarf_id) ON DELETE CASCADE,
    skill_id INTEGER NOT NULL REFERENCES SKILLS(skill_id) ON DELETE CASCADE,
    level INTEGER,
    experience INTEGER,
    date DATE NOT NULL,
    PRIMARY KEY (dwarf_id, skill_id, date)
);

CREATE TABLE RESOURCES (
    resource_id INTEGER PRIMARY KEY,
    name TEXT NOT NULL,
    type TEXT,
    rarity TEXT,
    description TEXT
);

CREATE TABLE LOCATIONS (
    location_id INTEGER PRIMARY KEY,
    zone_id INTEGER REFERENCES ZONES(zone_id) ON DELETE CASCADE,
    name TEXT,
    zone_type TEXT,
    depth INTEGER,
    access_points TEXT,
    fortification_level TEXT,
    wall_integrity TEXT,
    trap_density TEXT,
    choke_points TEXT
);

CREATE TABLE WORKSHOPS (
    workshop_id INTEGER PRIMARY KEY,
    name TEXT,
    type TEXT,
    quality TEXT,
    fortress_id INTEGER REFERENCES FORTRESSES(fortress_id) ON DELETE CASCADE
);

CREATE TABLE EQUIPMENT (
    equipment_id INTEGER PRIMARY KEY,
    name TEXT,
    type TEXT,
    material_id INTEGER REFERENCES RESOURCES(resource_id) ON DELETE CASCADE,
    quality TEXT
);

CREATE TABLE DWARF_EQUIPMENT (
    dwarf_id INTEGER NOT NULL REFERENCES DWARVES(dwarf_id) ON DELETE CASCADE,
    equipment_id INTEGER NOT NULL REFERENCES EQUIPMENT(equipment_id) ON DELETE CASCADE,
    quality TEXT,
    equipped_date DATE NOT NULL,
    PRIMARY KEY (dwarf_id, equipment_id, equipped_date)
);

CREATE TABLE WORKSHOP_CRAFTSDWARVES (
    workshop_id INTEGER NOT NULL REFERENCES WORKSHOPS(workshop_id) ON DELETE CASCADE,
    dwarf_id INTEGER NOT NULL REFERENCES DWARVES(dwarf_id) ON DELETE CASCADE,
    assignment_date DATE NOT NULL,
    role TEXT,
    PRIMARY KEY (workshop_id, dwarf_id, assignment_date)
);

CREATE TABLE DWARF_ASSIGNMENTS (
    assignment_id INTEGER PRIMARY KEY,
    dwarf_id INTEGER NOT NULL REFERENCES DWARVES(dwarf_id) ON DELETE CASCADE,
    assignment_type TEXT,
    start_date DATE,
    end_date DATE
);

CREATE TABLE WORKSHOP_MATERIALS (
    workshop_id INTEGER NOT NULL REFERENCES WORKSHOPS(workshop_id) ON DELETE CASCADE,
    material_id INTEGER NOT NULL REFERENCES RESOURCES(resource_id) ON DELETE CASCADE,
    is_input BOOLEAN NOT NULL DEFAULT TRUE,
    quantity INTEGER,
    PRIMARY KEY (workshop_id, material_id, is_input)
);

CREATE TABLE PRODUCTS (
    product_id INTEGER PRIMARY KEY,
    name TEXT,
    type TEXT,
    quality TEXT,
    material_id INTEGER REFERENCES RESOURCES(resource_id) ON DELETE CASCADE,
    value NUMERIC,
    created_by INTEGER REFERENCES DWARVES(dwarf_id) ON DELETE SET NULL,
    workshop_id INTEGER REFERENCES WORKSHOPS(workshop_id) ON DELETE CASCADE
);

CREATE TABLE WORKSHOP_PRODUCTS (
    workshop_id INTEGER NOT NULL REFERENCES WORKSHOPS(workshop_id) ON DELETE CASCADE,
    product_id INTEGER NOT NULL REFERENCES PRODUCTS(product_id) ON DELETE CASCADE,
    production_date DATE NOT NULL,
    quantity INTEGER,
    PRIMARY KEY (workshop_id, product_id, production_date)
);

CREATE TABLE PROJECTS (
    project_id INTEGER PRIMARY KEY,
    name TEXT,
    type TEXT,
    status TEXT,
    priority INTEGER,
    workshop_id INTEGER REFERENCES WORKSHOPS(workshop_id) ON DELETE CASCADE
);

CREATE TABLE PROJECT_WORKERS (
    project_id INTEGER NOT NULL REFERENCES PROJECTS(project_id) ON DELETE CASCADE,
    dwarf_id INTEGER NOT NULL REFERENCES DWARVES(dwarf_id) ON DELETE CASCADE,
    assignment_date DATE NOT NULL,
    role TEXT,
    PRIMARY KEY (project_id, dwarf_id, assignment_date)
);

CREATE TABLE PROJECT_DEPENDENCIES (
    project_id INTEGER NOT NULL REFERENCES PROJECTS(project_id) ON DELETE CASCADE,
    dependent_project_id INTEGER NOT NULL REFERENCES PROJECTS(project_id) ON DELETE CASCADE,
    dependency_type TEXT,
    PRIMARY KEY (project_id, dependent_project_id),
    CONSTRAINT chk_project_dependencies CHECK (project_id <> dependent_project_id)
);

CREATE TABLE PROJECT_MATERIALS (
    project_id INTEGER NOT NULL REFERENCES PROJECTS(project_id) ON DELETE CASCADE,
    material_id INTEGER NOT NULL REFERENCES RESOURCES(resource_id) ON DELETE CASCADE,
    quantity_required INTEGER,
    quantity_available INTEGER,
    PRIMARY KEY (project_id, material_id)
);

CREATE TABLE PROJECT_ZONES (
    project_id INTEGER NOT NULL REFERENCES PROJECTS(project_id) ON DELETE CASCADE,
    zone_id INTEGER NOT NULL REFERENCES ZONES(zone_id) ON DELETE CASCADE,
    area NUMERIC,
    purpose TEXT,
    PRIMARY KEY (project_id, zone_id)
);

CREATE TABLE ORDERS (
    order_id INTEGER PRIMARY KEY,
    project_id INTEGER REFERENCES PROJECTS(project_id) ON DELETE CASCADE,
    description TEXT,
    creation_date DATE,
    priority INTEGER,
    status TEXT
);

CREATE TABLE EXTRACTION_SITES (
    site_id INTEGER PRIMARY KEY,
    name TEXT,
    type TEXT,
    resource_id INTEGER REFERENCES RESOURCES(resource_id) ON DELETE CASCADE,
    depth INTEGER,
    accessibility TEXT
);

CREATE TABLE STOCKPILES (
    stockpile_id INTEGER PRIMARY KEY,
    name TEXT,
    location_id INTEGER REFERENCES LOCATIONS(location_id) ON DELETE CASCADE,
    capacity INTEGER,
    status TEXT
);

CREATE TABLE FORTRESS_RESOURCES (
    fortress_id INTEGER NOT NULL REFERENCES FORTRESSES(fortress_id) ON DELETE CASCADE,
    resource_id INTEGER NOT NULL REFERENCES RESOURCES(resource_id) ON DELETE CASCADE,
    quantity INTEGER,
    discovery_date DATE,
    PRIMARY KEY (fortress_id, resource_id)
);

CREATE TABLE STOCKPILE_CONTENTS (
    stockpile_id INTEGER NOT NULL REFERENCES STOCKPILES(stockpile_id) ON DELETE CASCADE,
    resource_id INTEGER NOT NULL REFERENCES RESOURCES(resource_id) ON DELETE CASCADE,
    quantity INTEGER,
    quality TEXT,
    PRIMARY KEY (stockpile_id, resource_id)
);

CREATE TABLE CARAVANS (
    caravan_id INTEGER PRIMARY KEY,
    arrival_date DATE,
    departure_date DATE,
    civilization_type TEXT,
    fortress_id INTEGER REFERENCES FORTRESSES(fortress_id) ON DELETE CASCADE
);

CREATE TABLE TRADERS (
    trader_id INTEGER PRIMARY KEY,
    name TEXT,
    race TEXT,
    caravan_id INTEGER REFERENCES CARAVANS(caravan_id) ON DELETE CASCADE,
    specialty TEXT
);

CREATE TABLE CARAVAN_GOODS (
    goods_id INTEGER PRIMARY KEY,
    caravan_id INTEGER REFERENCES CARAVANS(caravan_id) ON DELETE CASCADE,
    name TEXT,
    type TEXT NOT NULL CHECK (type IN ('EXPORT', 'IMPORT')),
    quantity INTEGER,
    value NUMERIC,
    material_type TEXT,
    price_fluctuation NUMERIC,
    original_product_id INTEGER REFERENCES PRODUCTS(product_id) ON DELETE SET NULL
);

CREATE TABLE DIPLOMATIC_EVENTS (
    event_id INTEGER PRIMARY KEY,
    caravan_id INTEGER REFERENCES CARAVANS(caravan_id) ON DELETE CASCADE,
    type TEXT,
    outcome TEXT,
    date DATE,
    relationship_change INTEGER,
    civilization_type TEXT
);

CREATE TABLE TRADE_TRANSACTIONS (
    transaction_id INTEGER PRIMARY KEY,
    caravan_id INTEGER REFERENCES CARAVANS(caravan_id) ON DELETE CASCADE,
    date DATE,
    fortress_items TEXT,
    caravan_items TEXT,
    value NUMERIC,
    balance_direction TEXT
);

CREATE TABLE DWARF_INTERESTS (
    dwarf_id INTEGER NOT NULL REFERENCES DWARVES(dwarf_id) ON DELETE CASCADE,
    goods_type TEXT NOT NULL,
    interest_level INTEGER,
    PRIMARY KEY (dwarf_id, goods_type)
);

CREATE TABLE DEFENSE_STRUCTURES (
    defense_structure_id INTEGER PRIMARY KEY,
    location_id INTEGER REFERENCES LOCATIONS(location_id) ON DELETE CASCADE,
    name TEXT,
    structure_type TEXT,
    condition TEXT,
    quality TEXT,
    built_date DATE
);

CREATE TABLE CREATURES (
    creature_id INTEGER PRIMARY KEY,
    name TEXT,
    type TEXT,
    threat_level INTEGER,
    active BOOLEAN,
    estimated_population INTEGER
);

CREATE TABLE CREATURE_SIGHTINGS (
    sighting_id INTEGER PRIMARY KEY,
    creature_id INTEGER REFERENCES CREATURES(creature_id) ON DELETE CASCADE,
    location TEXT,
    date DATE,
    witness_id INTEGER REFERENCES DWARVES(dwarf_id) ON DELETE SET NULL
);

CREATE TABLE CREATURE_ATTACKS (
    attack_id INTEGER PRIMARY KEY,
    creature_id INTEGER REFERENCES CREATURES(creature_id) ON DELETE CASCADE,
    date DATE,
    casualties INTEGER,
    enemy_casualties INTEGER,
    location_id INTEGER REFERENCES LOCATIONS(location_id) ON DELETE SET NULL,
    outcome TEXT,
    military_response_time_minutes INTEGER
);

CREATE TABLE ATTACK_DEFENSE_STRUCTURES (
    attack_id INTEGER NOT NULL REFERENCES CREATURE_ATTACKS(attack_id) ON DELETE CASCADE,
    defense_structure_id INTEGER NOT NULL REFERENCES DEFENSE_STRUCTURES(defense_structure_id) ON DELETE CASCADE,
    effectiveness NUMERIC,
    usage_notes TEXT,
    PRIMARY KEY (attack_id, defense_structure_id)
);

CREATE TABLE CREATURE_TERRITORIES (
    territory_id INTEGER PRIMARY KEY,
    creature_id INTEGER REFERENCES CREATURES(creature_id) ON DELETE CASCADE,
    area NUMERIC,
    danger_level INTEGER,
    distance_to_fortress NUMERIC
);

CREATE TABLE MILITARY_SQUADS (
    squad_id INTEGER PRIMARY KEY,
    name TEXT,
    formation_type TEXT,
    leader_id INTEGER REFERENCES DWARVES(dwarf_id) ON DELETE SET NULL,
    fortress_id INTEGER REFERENCES FORTRESSES(fortress_id) ON DELETE CASCADE
);

CREATE TABLE SQUAD_MEMBERS (
    squad_id INTEGER NOT NULL REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    dwarf_id INTEGER NOT NULL REFERENCES DWARVES(dwarf_id) ON DELETE CASCADE,
    join_date DATE NOT NULL,
    role TEXT,
    exit_date DATE,
    exit_reason TEXT,
    PRIMARY KEY (squad_id, dwarf_id, join_date)
);

CREATE TABLE SQUAD_OPERATIONS (
    operation_id INTEGER PRIMARY KEY,
    squad_id INTEGER REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    type TEXT,
    start_date DATE,
    end_date DATE,
    status TEXT
);

CREATE TABLE SQUAD_BATTLES (
    report_id INTEGER PRIMARY KEY,
    squad_id INTEGER REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    date DATE,
    outcome TEXT,
    enemy_type TEXT,
    casualties INTEGER,
    enemy_casualties INTEGER
);

CREATE TABLE SQUAD_TRAINING (
    schedule_id INTEGER PRIMARY KEY,
    squad_id INTEGER REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    type TEXT,
    frequency TEXT,
    location_id INTEGER REFERENCES LOCATIONS(location_id) ON DELETE SET NULL,
    effectiveness NUMERIC,
    duration_hours INTEGER,
    date DATE
);

CREATE TABLE SQUAD_EQUIPMENT (
    squad_id INTEGER NOT NULL REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    equipment_id INTEGER NOT NULL REFERENCES EQUIPMENT(equipment_id) ON DELETE CASCADE,
    quantity INTEGER,
    issued_date DATE NOT NULL,
    PRIMARY KEY (squad_id, equipment_id, issued_date)
);

CREATE TABLE SQUAD_BATTLE_PARTICIPATION (
    squad_id INTEGER NOT NULL REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    attack_id INTEGER NOT NULL REFERENCES CREATURE_ATTACKS(attack_id) ON DELETE CASCADE,
    role TEXT,
    outcome TEXT,
    PRIMARY KEY (squad_id, attack_id)
);

CREATE TABLE MILITARY_STATIONS (
    station_id INTEGER PRIMARY KEY,
    squad_id INTEGER REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    location_id INTEGER REFERENCES LOCATIONS(location_id) ON DELETE SET NULL,
    name TEXT,
    status TEXT,
    established_date DATE,
    disbanded_date DATE
);

CREATE TABLE SQUAD_MOVEMENT (
    movement_id INTEGER PRIMARY KEY,
    squad_id INTEGER NOT NULL REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    zone_id INTEGER NOT NULL REFERENCES ZONES(zone_id) ON DELETE CASCADE,
    movement_date DATE NOT NULL,
    start_time TEXT,
    end_time TEXT,
    duration_hours INTEGER,
    notes TEXT
);

CREATE TABLE MILITARY_COVERAGE_ZONES (
    squad_id INTEGER NOT NULL REFERENCES MILITARY_SQUADS(squad_id) ON DELETE CASCADE,
    zone_id INTEGER NOT NULL REFERENCES ZONES(zone_id) ON DELETE CASCADE,
    response_time_minutes INTEGER,
    coverage_level TEXT,
    PRIMARY KEY (squad_id, zone_id)
);

CREATE TABLE EXPEDITIONS (
    expedition_id INTEGER PRIMARY KEY,
    destination TEXT,
    departure_date DATE,
    return_date DATE,
    status TEXT
);

CREATE TABLE EXPEDITION_MEMBERS (
    expedition_id INTEGER NOT NULL REFERENCES EXPEDITIONS(expedition_id) ON DELETE CASCADE,
    dwarf_id INTEGER NOT NULL REFERENCES DWARVES(dwarf_id) ON DELETE CASCADE,
    role TEXT,
    survived BOOLEAN,
    PRIMARY KEY (expedition_id, dwarf_id)
);

CREATE TABLE EXPEDITION_SITES (
    expedition_id INTEGER NOT NULL REFERENCES EXPEDITIONS(expedition_id) ON DELETE CASCADE,
    site_id INTEGER NOT NULL REFERENCES EXTRACTION_SITES(site_id) ON DELETE CASCADE,
    discovery_date DATE,
    notes TEXT,
    PRIMARY KEY (expedition_id, site_id)
);

CREATE TABLE EXPEDITION_CREATURES (
    expedition_id INTEGER NOT NULL REFERENCES EXPEDITIONS(expedition_id) ON DELETE CASCADE,
    creature_id INTEGER NOT NULL REFERENCES CREATURES(creature_id) ON DELETE CASCADE,
    encounter_date DATE NOT NULL,
    outcome TEXT,
    PRIMARY KEY (expedition_id, creature_id, encounter_date)
);

CREATE TABLE EXPEDITION_EQUIPMENT (
    expedition_id INTEGER NOT NULL REFERENCES EXPEDITIONS(expedition_id) ON DELETE CASCADE,
    equipment_id INTEGER NOT NULL REFERENCES EQUIPMENT(equipment_id) ON DELETE CASCADE,
    quantity INTEGER,
    return_condition TEXT,
    PRIMARY KEY (expedition_id, equipment_id)
);

CREATE TABLE EXPEDITION_ARTIFACTS (
    artifact_id INTEGER PRIMARY KEY,
    expedition_id INTEGER REFERENCES EXPEDITIONS(expedition_id) ON DELETE CASCADE,
    discovery_date DATE,
    value NUMERIC
);

CREATE TABLE EXPEDITION_REPORTS (
    report_id INTEGER PRIMARY KEY,
    expedition_id INTEGER REFERENCES EXPEDITIONS(expedition_id) ON DELETE CASCADE,
    author_id INTEGER REFERENCES DWARVES(dwarf_id) ON DELETE SET NULL,
    title TEXT,
    content TEXT,
    creation_date DATE
);

CREATE TABLE FORTRESS_EVENTS (
    event_id INTEGER PRIMARY KEY,
    fortress_id INTEGER REFERENCES FORTRESSES(fortress_id) ON DELETE CASCADE,
    event_type TEXT,
    event_date DATE,
    severity TEXT,
    description TEXT
);

CREATE TABLE WEATHER_RECORDS (
    weather_record_id INTEGER PRIMARY KEY,
    record_date DATE NOT NULL UNIQUE,
    weather_type TEXT,
    temperature NUMERIC,
    precipitation NUMERIC,
    wind_speed NUMERIC,
    notes TEXT
);

CREATE TABLE MOON_PHASES (
    moon_phase_id INTEGER PRIMARY KEY,
    phase_date DATE NOT NULL UNIQUE,
    phase_name TEXT NOT NULL,
    description TEXT
);

CREATE TABLE SECURITY_RECOMMENDATIONS (
    recommendation_id INTEGER PRIMARY KEY,
    fortress_id INTEGER REFERENCES FORTRESSES(fortress_id) ON DELETE CASCADE,
    title TEXT,
    description TEXT,
    priority INTEGER,
    status TEXT,
    creation_date DATE
);

INSERT INTO FORTRESSES (
    fortress_id,
    name,
    location,
    founded_year,
    depth,
    population
) VALUES (
    1,
    'Ironhold',
    'Northern Mountains',
    1050,
    220,
    187
);

INSERT INTO DWARVES (
    dwarf_id,
    name,
    age,
    profession,
    fortress_id
) VALUES
(1, 'Urist', 84, 'Miner', 1),
(2, 'Doren', 102, 'Mason', 1),
(3, 'Kogan', 61, 'Recruit', 1);

INSERT INTO RESOURCES (
    resource_id,
    name,
    type,
    rarity,
    description
) VALUES
(1, 'Iron', 'metal', 'common', 'Iron ore'),
(2, 'Granite', 'stone', 'common', 'Construction stone'),
(3, 'Cave mushroom', 'food', 'common', 'Edible fungus');

INSERT INTO FORTRESS_RESOURCES (
    fortress_id,
    resource_id,
    quantity,
    discovery_date
) VALUES
(1, 1, 320, '2026-01-14'),
(1, 2, 940, '2026-02-03'),
(1, 3, 160, '2026-03-08');

INSERT INTO WORKSHOPS (
    workshop_id,
    name,
    type,
    quality,
    fortress_id
) VALUES
(1, 'Masonry Workshop', 'masonry', 'superior', 1),
(2, 'Smelter', 'smelting', 'well-crafted', 1);

INSERT INTO MILITARY_SQUADS (
    squad_id,
    name,
    formation_type,
    leader_id,
    fortress_id
) VALUES
(1, 'Axe Guard', 'axe', NULL, 1),
(2, 'Hammer Patrol', 'hammer', NULL, 1);

SELECT
    f.fortress_id,
    f.name,
    f.location,
    f.founded_year,
    f.depth,
    f.population,
    COALESCE(d.dwarf_ids, ARRAY[]::INTEGER[]) AS dwarf_ids,
    COALESCE(r.resource_ids, ARRAY[]::INTEGER[]) AS resource_ids,
    COALESCE(w.workshop_ids, ARRAY[]::INTEGER[]) AS workshop_ids,
    COALESCE(s.squad_ids, ARRAY[]::INTEGER[]) AS squad_ids
FROM FORTRESSES f
LEFT JOIN (
    SELECT
        fortress_id,
        array_agg(dwarf_id ORDER BY dwarf_id) AS dwarf_ids
    FROM DWARVES
    GROUP BY fortress_id
) d ON d.fortress_id = f.fortress_id
LEFT JOIN (
    SELECT
        fortress_id,
        array_agg(resource_id ORDER BY resource_id) AS resource_ids
    FROM FORTRESS_RESOURCES
    GROUP BY fortress_id
) r ON r.fortress_id = f.fortress_id
LEFT JOIN (
    SELECT
        fortress_id,
        array_agg(workshop_id ORDER BY workshop_id) AS workshop_ids
    FROM WORKSHOPS
    GROUP BY fortress_id
) w ON w.fortress_id = f.fortress_id
LEFT JOIN (
    SELECT
        fortress_id,
        array_agg(squad_id ORDER BY squad_id) AS squad_ids
    FROM MILITARY_SQUADS
    GROUP BY fortress_id
) s ON s.fortress_id = f.fortress_id
WHERE f.fortress_id = 1;

COMMIT;
