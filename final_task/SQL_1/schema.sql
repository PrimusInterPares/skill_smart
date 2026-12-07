DROP TABLE IF EXISTS Tasks;
DROP TABLE IF EXISTS Items;
DROP TABLE IF EXISTS Dwarves;
DROP TABLE IF EXISTS Squads;

CREATE TABLE Squads (
    squad_id INT PRIMARY KEY,
    name VARCHAR(100),
    mission VARCHAR(100)
);

CREATE TABLE Dwarves (
    dwarf_id INT PRIMARY KEY,
    name VARCHAR(100),
    age INT,
    profession VARCHAR(100),
    squad_id INT REFERENCES Squads(squad_id)
);

CREATE TABLE Tasks (
    task_id INT PRIMARY KEY,
    description VARCHAR(255),
    priority INT,
    assigned_to INT REFERENCES Dwarves(dwarf_id),
    status VARCHAR(50)
);

CREATE TABLE Items (
    item_id INT PRIMARY KEY,
    name VARCHAR(100),
    type VARCHAR(100),
    owner_id INT REFERENCES Dwarves(dwarf_id)
);

INSERT INTO Squads (squad_id, name, mission) VALUES
(1, 'Iron Beards', 'Mithril mining'),
(2, 'Stone Fists', 'Gate defense'),
(3, 'Empty Squad', 'No mission');

INSERT INTO Dwarves (dwarf_id, name, age, profession, squad_id) VALUES
(1, 'Thorin', 150, 'warrior', 1),
(2, 'Gimli', 130, 'axe_wielder', 1),
(4, 'Dwalin', 180, 'miner', 2),
(7, 'Ori', 155, 'miner', 2),
(8, 'Gloin', 170, 'blacksmith', 1),

(5, 'Durin', 160, 'miner', NULL),
(6, 'Nori', 140, 'miner', NULL),
(9, 'Bifur', 145, 'warrior', NULL),

(3, 'Balin', 200, 'blacksmith', NULL),
(10, 'Bofur', 190, 'warrior', NULL);

INSERT INTO Tasks (task_id, description, priority, assigned_to, status) VALUES
(4, 'Fix mine elevator', 1, 5, 'pending'),
(10, 'Repair gate mechanism', 1, 4, 'pending'),

(1, 'Forge sword', 1, 3, 'in_progress'),
(2, 'Patrol east tunnel', 2, 1, 'pending'),
(3, 'Mine coal', 3, 4, 'completed'),
(5, 'Explore new tunnel', 1, 6, 'in_progress'),
(6, 'Sharpen pickaxes', 2, 7, 'pending'),
(7, 'Deliver ore', 3, 8, 'pending'),

(8, 'Temper blade', 2, 8, 'pending'),
(9, 'Repair armor', 1, 8, 'in_progress'),
(11, 'Forge helmet', 2, 8, 'pending'),
(12, 'Fix weapons', 1, 8, 'in_progress'),

(13, 'Deep shaft survey', 2, 5, 'pending'),
(14, 'Clear rubble', 3, 7, 'in_progress'),

(15, 'Inventory check', 1, NULL, 'pending'),

(16, 'Polish axes', 2, 2, 'completed'),

(17, 'Reinforce support beams', 1, 4, 'completed');

INSERT INTO Items (item_id, name, type, owner_id) VALUES
(1, 'Battle axe', 'weapon', 2),
(2, 'Pickaxe', 'tool', 4),
(3, 'Mithril armor', 'armor', NULL),
(4, 'Mining lamp', 'tool', 5),
(5, 'Prospector pickaxe', 'tool', 6),
(6, 'Blacksmith hammer', 'tool', 8),
(7, 'Anvil', 'tool', 8),
(8, 'War hammer', 'weapon', 1),
(9, 'Steel sword', 'weapon', 9),

(10, 'Steel plate armor', 'armor', 1),

(11, 'Raw emerald', 'gem', NULL);
