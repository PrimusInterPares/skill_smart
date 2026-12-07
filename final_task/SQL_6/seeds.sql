-- ==========================================
-- Тестовые данные для Задачи 2* и Задачи 3*
-- ==========================================

-- 1. Мастерские
INSERT INTO workshops (workshop_id, name, type, quality, fortress_id) VALUES
(301, 'Royal Forge', 'Smithy', 'masterwork', 1),
(304, 'Gemcutter''s Studio', 'Jewelcrafting', 'superior', 1)
ON CONFLICT (workshop_id) DO NOTHING;

-- 2. Навыки (ремесленные и боевые)
INSERT INTO skills (skill_id, name, category, description, skill_type) VALUES
(201, 'Weaponsmithing', 'craft', 'Forging weapons', 'profession'),
(202, 'Armorsmithing', 'craft', 'Forging armor', 'profession'),
(203, 'Gem Cutting', 'craft', 'Cutting raw gems', 'profession'),
(204, 'Gem Setting', 'craft', 'Inlaying gems into items', 'profession'),
(205, 'Axe User', 'military', 'Combat with axes', 'military'),
(301, 'Axe User', 'combat', 'Melee combat with axes', 'combat'),
(302, 'Shield User', 'combat', 'Blocking with shields', 'combat'),
(303, 'Marksdwarf', 'combat', 'Ranged combat with crossbows', 'combat'),
(304, 'Dodger', 'combat', 'Evading enemy attacks', 'combat'),
(305, 'Brewing', 'craft', 'Making dwarf ale', 'profession')
ON CONFLICT (skill_id) DO NOTHING;

-- 3. Ресурсы
INSERT INTO resources (resource_id, name, type, rarity, description) VALUES
(201, 'Steel Bar', 'metal', 'uncommon', 'Refined steel'),
(204, 'Coal', 'fuel', 'common', 'Smelting fuel'),
(206, 'Raw Ruby', 'gem', 'rare', 'Uncut precious gem'),
(208, 'Silver Bar', 'metal', 'uncommon', 'Precious metal bar'),
(210, 'Flux Stone', 'stone', 'common', 'Smelting flux'),
(213, 'Raw Emerald', 'gem', 'rare', 'Uncut green gem'),
(217, 'Gold Bar', 'metal', 'rare', 'Precious gold bar'),
(220, 'Diamond Dust', 'gem', 'rare', 'Polishing abrasive'),
(299, 'Slag', 'waste', 'common', 'Smelting byproduct')
ON CONFLICT (resource_id) DO NOTHING;

-- 4. Дварфы (ремесленники + военные + выбывшие)
INSERT INTO dwarves (dwarf_id, name, age, profession, fortress_id) VALUES
(101, 'Kogan Steelbeard', 92, 'Weaponsmith', 1),
(102, 'Urist McAxelord', 95, 'Axe Lord', 1),
(103, 'Doren Anvilhand', 78, 'Armorsmith', 1),
(104, 'Bembul Shieldwall', 82, 'Axedwarf', 1),
(105, 'Masha Gemeye', 65, 'Jeweler', 1),
(106, 'Dokath Targetmaster', 88, 'Crossbowman', 1),
(107, 'Doren Ironchopper', 69, 'Axedwarf', 1),
(108, 'Urist Sparkhammer', 54, 'Smith Apprentice', 1),
(109, 'Masha Boltseeker', 63, 'Crossbowman', 1),
(110, 'Rith Grimblade', 77, 'Axedwarf', 1),
(112, 'Rith Brightfacet', 81, 'Master Jeweler', 1),
(114, 'Borin Hawkeye', 71, 'Crossbowman', 1),
(115, 'Borin Ironheart', 110, 'Master Smith', 1),
(116, 'Fikod Quickdraw', 59, 'Crossbowman', 1),
(118, 'Lorbam Battleborn', 80, 'Axedwarf', 1),
(119, 'Melbil Deadeye', 68, 'Crossbowman', 1),
(122, 'Sibrek Youngaxe', 48, 'Recruit', 1),
(123, 'Vucar Sharpstring', 55, 'Crossbowman', 1),
(125, 'Atir Farshot', 61, 'Crossbowman', 1),
(131, 'Kadol Fallen', 70, 'Axedwarf', 1),
(132, 'Olin Retired', 115, 'Axedwarf', 1),
(133, 'Geshud Lost', 64, 'Axedwarf', 1),
(134, 'Thob Crushed', 58, 'Axedwarf', 1),
(135, 'Nomal Blinded', 73, 'Crossbowman', 1),
(136, 'Endok Retired', 112, 'Crossbowman', 1),
(137, 'Stinthad Fallen', 60, 'Crossbowman', 1),
(140, 'Zuglar Lonewolf', 90, 'Captain', 1)
ON CONFLICT (dwarf_id) DO NOTHING;

-- 5. Ремесленники в мастерских (Задача 2*)
INSERT INTO workshop_craftsdwarves (workshop_id, dwarf_id, assignment_date, role) VALUES
(301, 101, '2026-04-01', 'weaponsmith'),
(301, 103, '2026-04-01', 'armorsmith'),
(301, 108, '2026-04-05', 'apprentice'),
(301, 115, '2026-04-01', 'master_smith'),
(304, 105, '2026-04-10', 'gem_cutter'),
(304, 112, '2026-04-10', 'gem_setter')
ON CONFLICT DO NOTHING;

-- 6. История навыков (ремесленные и боевые)
INSERT INTO dwarf_skills (dwarf_id, skill_id, level, experience, date) VALUES
(108, 201, 3, 300, '2026-03-01'),
(108, 201, 5, 500, '2026-04-15'),
(108, 205, 10, 1000, '2026-04-20'),
(103, 202, 5, 500, '2026-03-01'),
(103, 202, 8, 800, '2026-04-18'),
(103, 201, 6, 600, '2026-04-18'),
(101, 201, 6, 600, '2026-03-01'),
(101, 201, 8, 800, '2026-04-20'),
(115, 201, 9, 900, '2026-04-22'),
(115, 202, 9, 900, '2026-04-22'),
(105, 203, 6, 600, '2026-03-10'),
(105, 203, 8, 800, '2026-04-25'),
(112, 203, 9, 900, '2026-04-25'),
(112, 204, 9, 900, '2026-04-25'),
-- Боевые навыки (Задача 3*)
(102, 301, 6, 600, '2025-01-10'), (102, 301, 10, 1000, '2026-04-01'),
(102, 305, 8, 800, '2026-04-01'),
(104, 301, 4, 400, '2025-01-10'), (104, 301, 8, 800, '2026-04-01'),
(105, 301, 3, 300, '2025-02-01'), (105, 301, 7, 700, '2026-04-01'),
(107, 302, 4, 400, '2025-02-15'), (107, 302, 7, 700, '2026-04-01'),
(110, 301, 3, 300, '2025-03-01'), (110, 301, 7, 700, '2026-04-01'),
(115, 302, 2, 200, '2025-04-10'), (115, 302, 6, 600, '2026-04-01'),
(118, 301, 3, 300, '2025-05-20'), (118, 301, 7, 700, '2026-04-01'),
(122, 304, 1, 100, '2025-08-01'), (122, 304, 4, 400, '2026-04-01'),
(106, 303, 5, 500, '2025-01-15'), (106, 303, 10, 1000, '2026-04-01'),
(109, 303, 4, 400, '2025-01-15'), (109, 303, 8, 800, '2026-04-01'),
(114, 303, 3, 300, '2025-02-10'), (114, 303, 7, 700, '2026-04-01'),
(116, 304, 3, 300, '2025-03-05'), (116, 304, 7, 700, '2026-04-01'),
(119, 303, 2, 200, '2025-04-12'), (119, 303, 6, 600, '2026-04-01'),
(123, 303, 2, 200, '2025-06-01'), (123, 303, 6, 600, '2026-04-01'),
(125, 303, 1, 100, '2025-07-15'), (125, 303, 5, 500, '2026-04-01')
ON CONFLICT DO NOTHING;

-- 7. Продукты, выпуск, материалы и проекты мастерских (Задача 2*)
INSERT INTO products (product_id, name, type, quality, material_id, value, created_by, workshop_id) VALUES
(801, 'Rough Iron Dagger', 'weapon', 'poor', 201, 150, 108, 301),
(802, 'Steel Short Sword', 'weapon', 'standard', 201, 400, 108, 301),
(803, 'Reinforced Chainmail', 'armor', 'good', 201, 750, 103, 301),
(804, 'Fine Steel Battleaxe', 'weapon', 'well-crafted', 201, 1200, 101, 301),
(805, 'Superior Plate Armor', 'armor', 'superior', 201, 2000, 115, 301),
(806, 'Masterwork Greatsword', 'weapon', 'masterwork', 201, 3000, 115, 301),
(820, 'Cut Ruby', 'gem', 'good', 206, 900, 105, 304),
(821, 'Polished Emerald', 'gem', 'well-crafted', 213, 1400, 105, 304),
(822, 'Gold Ruby Ring', 'jewelry', 'superior', 217, 2200, 112, 304),
(823, 'Emerald Crown', 'jewelry', 'masterwork', 217, 3500, 112, 304)
ON CONFLICT (product_id) DO NOTHING;

INSERT INTO workshop_products (workshop_id, product_id, production_date, quantity) VALUES
(301, 801, '2026-05-01', 20),
(301, 802, '2026-05-01', 30),
(301, 803, '2026-05-04', 50),
(301, 804, '2026-05-07', 60),
(301, 805, '2026-05-10', 56),
(301, 806, '2026-05-10', 40),
(304, 820, '2026-05-02', 40),
(304, 821, '2026-05-04', 38),
(304, 822, '2026-05-06', 30),
(304, 823, '2026-05-06', 20)
ON CONFLICT DO NOTHING;

INSERT INTO workshop_materials (workshop_id, material_id, is_input, quantity) VALUES
(301, 201, TRUE, 80),
(301, 204, TRUE, 50),
(301, 208, TRUE, 20),
(301, 210, TRUE, 14),
(301, 299, FALSE, 35),
(304, 206, TRUE, 50),
(304, 213, TRUE, 40),
(304, 217, TRUE, 35),
(304, 220, TRUE, 25),
(304, 299, FALSE, 10)
ON CONFLICT DO NOTHING;

INSERT INTO projects (project_id, name, type, status, priority, workshop_id) VALUES
(701, 'Forge Royal Arsenal', 'military', 'active', 1, 301),
(702, 'Guard Plate Upgrade', 'military', 'planned', 2, 301),
(703, 'Siege Weaponry', 'defense', 'active', 1, 301),
(705, 'Noble Crown Commission', 'luxury', 'active', 1, 304),
(708, 'Temple Reliquary Inlay', 'craft', 'planned', 2, 304)
ON CONFLICT (project_id) DO NOTHING;

-- 8. Военные отряды и состав (Задача 3*)
INSERT INTO military_squads (squad_id, name, formation_type, leader_id, fortress_id) VALUES
(401, 'The Axe Lords', 'Melee', 102, 1),
(403, 'Crossbow Legends', 'Ranged', 106, 1),
(405, 'Reserve Guard', 'Defensive', 140, 1)
ON CONFLICT (squad_id) DO NOTHING;

INSERT INTO squad_members (squad_id, dwarf_id, join_date, role, exit_date, exit_reason) VALUES
(401, 102, '2025-01-10', 'leader', NULL, NULL),
(401, 104, '2025-01-10', 'soldier', NULL, NULL),
(401, 105, '2025-02-01', 'soldier', NULL, NULL),
(401, 107, '2025-02-15', 'soldier', NULL, NULL),
(401, 110, '2025-03-01', 'soldier', NULL, NULL),
(401, 115, '2025-04-10', 'soldier', NULL, NULL),
(401, 118, '2025-05-20', 'soldier', NULL, NULL),
(401, 122, '2025-08-01', 'recruit', NULL, NULL),
(401, 131, '2025-01-10', 'soldier', '2025-06-15', 'killed_in_action'),
(401, 132, '2025-01-10', 'soldier', '2025-09-01', 'retired'),
(401, 133, '2025-02-01', 'soldier', '2025-10-12', 'killed_in_action'),
(401, 134, '2025-03-01', 'soldier', '2025-11-05', 'injured'),
(403, 106, '2025-01-15', 'leader', NULL, NULL),
(403, 109, '2025-01-15', 'soldier', NULL, NULL),
(403, 114, '2025-02-10', 'soldier', NULL, NULL),
(403, 116, '2025-03-05', 'soldier', NULL, NULL),
(403, 119, '2025-04-12', 'soldier', NULL, NULL),
(403, 123, '2025-06-01', 'soldier', NULL, NULL),
(403, 125, '2025-07-15', 'soldier', NULL, NULL),
(403, 135, '2025-01-15', 'soldier', '2025-05-10', 'injured'),
(403, 136, '2025-01-15', 'soldier', '2025-08-20', 'retired'),
(403, 137, '2025-02-10', 'soldier', '2025-11-18', 'killed_in_action')
ON CONFLICT DO NOTHING;

-- 9. Экипировка отрядов и бойцов
INSERT INTO equipment (equipment_id, name, type, material_id, quality) VALUES
(5001, 'Steel Battleaxe', 'weapon', 201, 'superior'),
(5002, 'Steel Shield', 'shield', 201, 'well-crafted'),
(5003, 'Steel Breastplate', 'armor', 201, 'masterwork'),
(5004, 'Steel Helm', 'armor', 201, 'good'),
(5020, 'Masterwork Crossbow', 'weapon', 201, 'masterwork'),
(5021, 'Steel Bolts Quiver', 'ammo', 201, 'superior'),
(5022, 'Leather Armor', 'armor', 208, 'well-crafted')
ON CONFLICT (equipment_id) DO NOTHING;

INSERT INTO squad_equipment (squad_id, equipment_id, quantity, issued_date) VALUES
(401, 5001, 8, '2025-02-01'),
(401, 5002, 8, '2025-02-01'),
(401, 5003, 6, '2025-03-01'),
(401, 5004, 8, '2025-03-01'),
(403, 5020, 7, '2025-02-15'),
(403, 5021, 14, '2025-02-15'),
(403, 5022, 7, '2025-03-10')
ON CONFLICT DO NOTHING;

INSERT INTO dwarf_equipment (dwarf_id, equipment_id, quality, equipped_date) VALUES
(102, 5001, 'masterwork', '2025-02-05'),
(104, 5002, 'superior', '2025-02-05'),
(106, 5020, 'masterwork', '2025-02-20'),
(109, 5022, 'superior', '2025-03-12')
ON CONFLICT DO NOTHING;

-- 10. Тренировки и расширенные отчёты о сражениях (с потерями)
INSERT INTO squad_training (schedule_id, squad_id, type, frequency, location_id, effectiveness, duration_hours, date) VALUES
(901, 401, 'sparring', 'weekly', 1, 0.85, 4, '2026-01-10'),
(902, 401, 'formation_drill', 'weekly', 1, 0.90, 6, '2026-01-25'),
(903, 401, 'weapon_practice', 'daily', 1, 0.55, 2, '2026-02-10'),
(904, 401, 'shield_wall', 'weekly', 1, 0.88, 5, '2026-02-25'),
(905, 401, 'endurance', 'weekly', 1, 0.92, 6, '2026-03-12'),
(906, 401, 'sparring', 'daily', 1, 0.82, 4, '2026-03-25'),
(920, 403, 'archery', 'daily', 1, 0.92, 5, '2026-01-12'),
(921, 403, 'volley_fire', 'weekly', 1, 0.95, 6, '2026-01-28'),
(922, 403, 'target_practice', 'daily', 1, 0.60, 2, '2026-02-14'),
(923, 403, 'skirmish', 'weekly', 1, 0.91, 5, '2026-03-01'),
(924, 403, 'archery', 'daily', 1, 0.94, 6, '2026-03-20')
ON CONFLICT (schedule_id) DO NOTHING;

INSERT INTO squad_battles (report_id, squad_id, date, outcome, enemy_type, casualties, enemy_casualties) VALUES
-- Отряд 401: 14 боёв (11 побед, 3 поражения), наши потери = 12, потери врага = 45 -> exchange_ratio = 3.75
(1101, 401, '2026-01-15', 'victory', 'goblins', 1, 6),
(1102, 401, '2026-01-30', 'victory', 'trolls', 0, 5),
(1103, 401, '2026-02-15', 'defeat', 'forgotten_beast', 4, 2),
(1104, 401, '2026-03-02', 'victory', 'goblins', 1, 5),
(1105, 401, '2026-03-16', 'victory', 'undead', 0, 6),
(1106, 401, '2026-03-29', 'victory', 'goblins', 0, 4),
(1107, 401, '2026-04-05', 'defeat', 'dragon', 2, 0),
(1108, 401, '2026-04-12', 'victory', 'kobolds', 0, 2),
(1109, 401, '2026-04-20', 'victory', 'elves', 1, 4),
(1110, 401, '2026-05-03', 'victory', 'giants', 1, 3),
(1111, 401, '2026-05-14', 'defeat', 'vampires', 2, 2),
(1112, 401, '2026-05-28', 'victory', 'goblins', 0, 3),
(1113, 401, '2026-06-10', 'victory', 'undead', 0, 2),
(1114, 401, '2026-06-22', 'victory', 'kobolds', 0, 1),

-- Отряд 403: 10 боёв (8 побед, 2 поражения), наши потери = 8, потери врага = 42 -> exchange_ratio = 5.25
(1120, 403, '2026-01-18', 'victory', 'goblins', 0, 6),
(1121, 403, '2026-02-02', 'victory', 'giant_bats', 1, 7),
(1122, 403, '2026-02-18', 'defeat', 'necromancer', 3, 2),
(1123, 403, '2026-03-05', 'victory', 'goblins', 0, 5),
(1124, 403, '2026-03-24', 'victory', 'harpies', 1, 4),
(1125, 403, '2026-04-10', 'victory', 'kobolds', 0, 2),
(1126, 403, '2026-04-25', 'victory', 'rocs', 1, 5),
(1127, 403, '2026-05-08', 'defeat', 'hydras', 2, 2),
(1128, 403, '2026-05-21', 'victory', 'elves', 0, 5),
(1129, 403, '2026-06-05', 'victory', 'goblins', 0, 4)
ON CONFLICT (report_id) DO NOTHING;
