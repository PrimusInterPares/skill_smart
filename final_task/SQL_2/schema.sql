DROP TABLE IF EXISTS Relationships CASCADE;
DROP TABLE IF EXISTS Items CASCADE;
DROP TABLE IF EXISTS Tasks CASCADE;
DROP TABLE IF EXISTS Dwarves CASCADE;
DROP TABLE IF EXISTS Squads CASCADE;

CREATE TABLE Squads (
    squad_id  INT PRIMARY KEY,
    name      VARCHAR(100),
    leader_id INT              -- FK добавим ниже: цикл Squads <-> Dwarves
);

CREATE TABLE Dwarves (
    dwarf_id   INT PRIMARY KEY,
    name       VARCHAR(100),
    age        INT,
    profession VARCHAR(100),
    squad_id   INT REFERENCES Squads(squad_id)   -- NULL = не в отряде
);

CREATE TABLE Tasks (
    task_id     INT PRIMARY KEY,
    description TEXT,
    assigned_to INT REFERENCES Dwarves(dwarf_id), -- NULL = не назначена
    status      VARCHAR(50)
);

CREATE TABLE Items (
    item_id  INT PRIMARY KEY,
    name     VARCHAR(100),
    type     VARCHAR(50),
    owner_id INT REFERENCES Dwarves(dwarf_id)     -- NULL = ничей
);

CREATE TABLE Relationships (
    dwarf_id     INT REFERENCES Dwarves(dwarf_id),
    related_to   INT REFERENCES Dwarves(dwarf_id),
    relationship VARCHAR(50),
    PRIMARY KEY (dwarf_id, related_to),
    CHECK (dwarf_id <> related_to)
);

-- Отряды: с лидером; без лидера, но с бойцами; пустой; лидер не состоит в отряде
INSERT INTO Squads (squad_id, name, leader_id) VALUES
(1, 'Guardians',   1),
(2, 'Iron Beards', NULL),
(3, 'Empty Squad', NULL),
(4, 'Night Watch', 9);   -- край: лидер (Bifur) состоит в другом отряде

INSERT INTO Dwarves (dwarf_id, name, age, profession, squad_id) VALUES
(1,  'Thorin', 180, 'Warrior',    1),    -- лидер Guardians, 2 оружия, 3 статуса задач
(2,  'Gimli',  150, 'Warrior',    1),    -- край: ровно 150 → НЕ попадает в задание 2
(3,  'Dwalin', 151, 'Warrior',    1),    -- край: 151 → попадает; предметов нет
(4,  'Balin',  200, 'Blacksmith', 2),    -- возраст подходит, профессия — нет
(5,  'Ori',    155, 'Miner',      1),    -- Guardians, но не Warrior
(6,  'Nori',   140, 'Warrior',    2),    -- младше 150
(7,  'Durin',  160, 'Warrior',    NULL), -- подходит под 2, но без отряда → не в 5
(8,  'Gloin',  170, 'Blacksmith', 1),
(9,  'Bifur',  190, 'Warrior',    2),
(10, 'Bofur',  165, 'Miner',      NULL); -- край: нет задач, предметов и связей (LEFT JOIN)

ALTER TABLE Squads
    ADD CONSTRAINT fk_squads_leader
    FOREIGN KEY (leader_id) REFERENCES Dwarves(dwarf_id);

INSERT INTO Tasks (task_id, description, assigned_to, status) VALUES
(1,  'Guard the main gate',      1,    'pending'),
(2,  'Train recruits',           1,    'in_progress'),
(3,  'Night patrol',             1,    'completed'),
(4,  'Polish axes',              2,    'completed'),   -- только completed
(5,  'Survey the deep shaft',    5,    'pending'),
(6,  'Mine coal',                5,    'in_progress'), -- один гном, разные статусы
(7,  'Forge helmet',             8,    'pending'),
(8,  'Explore new tunnel',       7,    'pending'),     -- гном без отряда
(9,  'Repair armor',             9,    'in_progress'),
(10, 'Inventory check',          NULL, 'pending'),     -- край: не назначена
(11, 'Clean the great hall',     NULL, 'completed'),
(12, 'Sharpen swords',           3,    'pending'),
(13, 'Temper blade',             4,    'completed');
-- у Bofur (10) задач нет вовсе

INSERT INTO Items (item_id, name, type, owner_id) VALUES
(1,  'Battle axe',        'weapon', 1),
(2,  'War hammer',        'weapon', 1),    -- край: 2 оружия у одного гнома (DISTINCT)
(3,  'Steel sword',       'weapon', 9),
(4,  'Rusty dagger',      'weapon', 4),    -- оружие у не-Warrior
(5,  'Pickaxe',           'tool',   5),
(6,  'Mining lamp',       'tool',   7),
(7,  'Blacksmith hammer', 'tool',   8),
(8,  'Steel plate armor', 'armor',  2),    -- только броня → не в задании 3
(9,  'Mithril armor',     'armor',  NULL), -- край: ничей предмет
(10, 'Raw emerald',       'gem',    NULL);
-- у Dwalin (3) и Bofur (10) предметов нет

INSERT INTO Relationships (dwarf_id, related_to, relationship) VALUES
(1, 2, 'Друг'),
(2, 1, 'Друг'),      -- симметричная пара
(1, 3, 'Родитель'),  -- край: односторонняя запись (обратной нет)
(5, 6, 'Супруг'),
(6, 5, 'Супруг'),
(4, 8, 'Родитель'),
(9, 1, 'Друг'),
(7, 9, 'Друг');
-- Bofur (10) без связей; Dwalin (3) встречается только как related_to

INSERT INTO squads (squad_id, name, leader_id) VALUES
(5, 'guardians', NULL);                      -- регистр имени-двойника

INSERT INTO dwarves (dwarf_id, name, age, profession, squad_id) VALUES
(11, 'Khard',  NULL, 'Warrior', 1),          -- возраст неизвестен
(12, 'Thorin', 210,  'warrior', 1),          -- тёзка + другой регистр профессии
(13, 'Vera',   170,  NULL,      5);          -- профессии нет, задач нет, связей нет

INSERT INTO items (item_id, name, type, owner_id) VALUES
(11, 'Throwing axe', 'Weapon',  12),         -- регистр типа
(12, 'Broken sword', 'weapon',  NULL),
(13, 'Lucky charm',  'trinket', 13);

INSERT INTO tasks (task_id, description, assigned_to, status) VALUES
(14, 'Unassigned urgent',   NULL, NULL),     -- статус NULL
(15, 'Archive scrolls',     12,   'cancelled'),
(16, 'Watch the west gate', 11,   'pending'),
(17, 'Count barrels',       8,    'cancelled');

INSERT INTO relationships (dwarf_id, related_to, relationship) VALUES
(12, 1,  'Друг'),
(1,  12, 'Родитель'),                        -- та же пара, разные типы в обе стороны
(13, 11, 'Супруг'),
(11, 13, NULL);                              -- тип связи неизвестен
