-- 1. Мастерские
INSERT INTO workshops (workshop_id, name, type, quality, fortress_id) VALUES
(301, 'Royal Forge', 'Smithy', 'masterwork', 1),
(304, 'Gemcutter''s Studio', 'Jewelcrafting', 'superior', 1);

-- 2. Ремесленные навыки (skill_type = 'profession') и один боевой для проверки фильтра
INSERT INTO skills (skill_id, name, category, description, skill_type) VALUES
(201, 'Weaponsmithing', 'craft', 'Forging weapons', 'profession'),
(202, 'Armorsmithing', 'craft', 'Forging armor', 'profession'),
(203, 'Gem Cutting', 'craft', 'Cutting raw gems', 'profession'),
(204, 'Gem Setting', 'craft', 'Inlaying gems into items', 'profession'),
(205, 'Axe User', 'military', 'Combat with axes', 'military');

-- 3. Ресурсы (входные и побочные)
INSERT INTO resources (resource_id, name, type, rarity, description) VALUES
(201, 'Steel Bar', 'metal', 'uncommon', 'Refined steel'),
(204, 'Coal', 'fuel', 'common', 'Smelting fuel'),
(206, 'Raw Ruby', 'gem', 'rare', 'Uncut precious gem'),
(208, 'Silver Bar', 'metal', 'uncommon', 'Precious metal bar'),
(210, 'Flux Stone', 'stone', 'common', 'Smelting flux'),
(213, 'Raw Emerald', 'gem', 'rare', 'Uncut green gem'),
(217, 'Gold Bar', 'metal', 'rare', 'Precious gold bar'),
(220, 'Diamond Dust', 'gem', 'rare', 'Polishing abrasive'),
(299, 'Slag', 'waste', 'common', 'Smelting byproduct');

-- 4. Ремесленники
INSERT INTO dwarves (dwarf_id, name, age, profession, fortress_id) VALUES
(101, 'Kogan Steelbeard', 92, 'Weaponsmith', 1),
(103, 'Doren Anvilhand', 78, 'Armorsmith', 1),
(105, 'Masha Gemeye', 65, 'Jeweler', 1),
(108, 'Urist Sparkhammer', 54, 'Smith Apprentice', 1),
(112, 'Rith Brightfacet', 81, 'Master Jeweler', 1),
(115, 'Borin Ironheart', 110, 'Master Smith', 1);

-- 5. Назначение ремесленников в мастерские
INSERT INTO workshop_craftsdwarves (workshop_id, dwarf_id, assignment_date, role) VALUES
(301, 101, '2026-04-01', 'weaponsmith'),
(301, 103, '2026-04-01', 'armorsmith'),
(301, 108, '2026-04-05', 'apprentice'),
(301, 115, '2026-04-01', 'master_smith'),
(304, 105, '2026-04-10', 'gem_cutter'),
(304, 112, '2026-04-10', 'gem_setter');

-- 6. История навыков (старые записи + актуальные, чтобы проверить DISTINCT ON и фильтр по profession)
INSERT INTO dwarf_skills (dwarf_id, skill_id, level, experience, date) VALUES
-- Новичок 108 (средний ремесленный = 5.00, боевой 10 не должен попасть)
(108, 201, 3, 300, '2026-03-01'),
(108, 201, 5, 500, '2026-04-15'),
(108, 205, 10, 1000, '2026-04-20'),
-- Подмастерье 103 (два ремесленных навыка: 6 и 8 -> средний = 7.00)
(103, 202, 5, 500, '2026-03-01'),
(103, 202, 8, 800, '2026-04-18'),
(103, 201, 6, 600, '2026-04-18'),
-- Опытный 101 (средний ремесленный = 8.00)
(101, 201, 6, 600, '2026-03-01'),
(101, 201, 8, 800, '2026-04-20'),
-- Мастер 115 (два ремесленных: 9 и 9 -> средний = 9.00; среднее по цеху 301 = (5+7+8+9)/4 = 7.25)
(115, 201, 9, 900, '2026-04-22'),
(115, 202, 9, 900, '2026-04-22'),
-- Ювелир 105 (средний ремесленный = 8.00)
(105, 203, 6, 600, '2026-03-10'),
(105, 203, 8, 800, '2026-04-25'),
-- Мастер-ювелир 112 (два ремесленных: 9 и 9 -> средний = 9.00; среднее по цеху 304 = (8+9)/2 = 8.50)
(112, 203, 9, 900, '2026-04-25'),
(112, 204, 9, 900, '2026-04-25');

-- 7. Продукты с разным качеством от мастеров разного уровня (для положительной корреляции)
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
(823, 'Emerald Crown', 'jewelry', 'masterwork', 217, 3500, 112, 304);

-- 8. Партии выпуска с пропусками по датам (для проверки daily_production_rate и workshop_utilization_percent)
INSERT INTO workshop_products (workshop_id, product_id, production_date, quantity) VALUES
-- Мастерская 301: 4 активных дня на отрезке с 2026-05-01 по 2026-05-10 (10 дней -> загрузка 40.00%)
(301, 801, '2026-05-01', 20),
(301, 802, '2026-05-01', 30),
(301, 803, '2026-05-04', 50),
(301, 804, '2026-05-07', 60),
(301, 805, '2026-05-10', 56),
(301, 806, '2026-05-10', 40),
-- Мастерская 304: 3 активных дня на отрезке с 2026-05-02 по 2026-05-06 (5 дней -> загрузка 60.00%)
(304, 820, '2026-05-02', 40),
(304, 821, '2026-05-04', 38),
(304, 822, '2026-05-06', 30),
(304, 823, '2026-05-06', 20);

-- 9. Материалы (входные is_input = TRUE и побочный шлак is_input = FALSE)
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
(304, 299, FALSE, 10);

-- 10. Проекты мастерских
INSERT INTO projects (project_id, name, type, status, priority, workshop_id) VALUES
(701, 'Forge Royal Arsenal', 'military', 'active', 1, 301),
(702, 'Guard Plate Upgrade', 'military', 'planned', 2, 301),
(703, 'Siege Weaponry', 'defense', 'active', 1, 301),
(705, 'Noble Crown Commission', 'luxury', 'active', 1, 304),
(708, 'Temple Reliquary Inlay', 'craft', 'planned', 2, 304);
