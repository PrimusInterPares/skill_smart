-- ==========================================
-- Тестовые данные для Задачи 4*: Торговля и дипломатия
-- ==========================================

-- 1. Ресурсы под категории импорта (совмещаем с material_type из caravan_goods)
INSERT INTO resources (resource_id, name, type, rarity, description) VALUES
(202, 'Adamantine Ore', 'Exotic Metals', 'legendary', 'Rare deep metal'),
(208, 'Silver Ingot', 'Exotic Metals', 'uncommon', 'Precious silver'),
(215, 'Mithril Bar', 'Exotic Metals', 'rare', 'Lightweight strong metal'),
(203, 'Featherwood Log', 'Lumber', 'uncommon', 'Elven light wood'),
(209, 'Ironwood Timber', 'Lumber', 'rare', 'Dense durable wood'),
(216, 'Sunberry Plank', 'Lumber', 'uncommon', 'Exotic surface timber'),
(221, 'Giant Cave Silk', 'Silk', 'uncommon', 'Fine woven thread'),
(222, 'Starlight Velvet', 'Silk', 'rare', 'Elven luxury fabric'),
(223, 'Uncut Diamond', 'Gems', 'rare', 'Precious raw gemstone')
ON CONFLICT (resource_id) DO NOTHING;

-- 2. Караваны (5 цивилизаций, распределены по годам и кварталам для trade_timeline)
INSERT INTO caravans (caravan_id, arrival_date, departure_date, civilization_type, fortress_id) VALUES
-- Human (3 каравана, положительный баланс)
(1301, '2025-02-15', '2025-02-22', 'Human', 1),
(1305, '2025-08-10', '2025-08-18', 'Human', 1),
(1308, '2026-01-20', '2026-01-28', 'Human', 1),
-- Elven (3 каравана, отрицательный баланс — много импорта древесины и шёлка)
(1302, '2025-03-12', '2025-03-19', 'Elven', 1),
(1306, '2025-11-05', '2025-11-12', 'Elven', 1),
(1309, '2026-04-14', '2026-04-21', 'Elven', 1),
-- Dwarven (2 каравана, положительный баланс)
(1303, '2025-05-18', '2025-05-25', 'Dwarven', 1),
(1310, '2026-02-11', '2026-02-18', 'Dwarven', 1),
-- Gnome (2 каравана, положительный баланс)
(1304, '2025-09-22', '2025-09-29', 'Gnome', 1),
(1311, '2026-05-03', '2026-05-10', 'Gnome', 1),
-- Goblin (1 пустой караван без товаров/событий для проверки граничного случая)
(1399, '2026-06-01', '2026-06-03', 'Goblin', 1)
ON CONFLICT (caravan_id) DO NOTHING;

-- 3. Товары караванов (EXPORT с привязкой к products и IMPORT с material_type)
INSERT INTO caravan_goods (goods_id, caravan_id, name, type, quantity, value, material_type, price_fluctuation, original_product_id) VALUES
-- Караван 1301 (Human, 2025 Q1): Экспорт 180000 - Импорт 60000 = +120000
(4001, 1301, 'Fine Steel Battleaxe', 'EXPORT', 40, 2250, 'Weapons', 1.15, 804),
(4002, 1301, 'Superior Plate Armor', 'EXPORT', 25, 3600, 'Armor', 1.20, 805),
(4003, 1301, 'Silver Ingot', 'IMPORT', 300, 200, 'Exotic Metals', 1.05, NULL),

-- Караван 1305 (Human, 2025 Q3): Экспорт 210000 - Импорт 80000 = +130000
(4004, 1305, 'Masterwork Greatsword', 'EXPORT', 30, 5400, 'Weapons', 1.25, 806),
(4005, 1305, 'Cut Ruby', 'EXPORT', 30, 1600, 'Ornaments', 1.10, 820),
(4006, 1305, 'Sunberry Plank', 'IMPORT', 800, 100, 'Lumber', 0.95, NULL),

-- Караван 1308 (Human, 2026 Q1): Экспорт 240000 - Импорт 50000 = +190000
(4007, 1308, 'Reinforced Chainmail', 'EXPORT', 40, 1500, 'Armor', 1.10, 803),
(4008, 1308, 'Gold Ruby Ring', 'EXPORT', 40, 4500, 'Ornaments', 1.20, 822),
(4009, 1308, 'Mithril Bar', 'IMPORT', 100, 500, 'Exotic Metals', 1.15, NULL),

-- Караван 1302 (Elven, 2025 Q1): Экспорт 40000 - Импорт 120000 = -80000
(4010, 1302, 'Polished Emerald', 'EXPORT', 16, 2500, 'Ornaments', 1.05, 821),
(4011, 1302, 'Featherwood Log', 'IMPORT', 600, 120, 'Lumber', 1.10, NULL),
(4012, 1302, 'Starlight Velvet', 'IMPORT', 160, 300, 'Silk', 1.15, NULL),

-- Караван 1306 (Elven, 2025 Q4): Экспорт 35000 - Импорт 135000 = -100000
(4013, 1306, 'Emerald Crown', 'EXPORT', 5, 7000, 'Ornaments', 1.10, 823),
(4014, 1306, 'Ironwood Timber', 'IMPORT', 500, 150, 'Lumber', 1.20, NULL),
(4015, 1306, 'Giant Cave Silk', 'IMPORT', 300, 200, 'Silk', 1.05, NULL),

-- Караван 1309 (Elven, 2026 Q2): Экспорт 50000 - Импорт 150000 = -100000
(4016, 1309, 'Gold Ruby Ring', 'EXPORT', 10, 5000, 'Ornaments', 1.15, 822),
(4017, 1309, 'Featherwood Log', 'IMPORT', 500, 140, 'Lumber', 1.10, NULL),
(4018, 1309, 'Starlight Velvet', 'IMPORT', 200, 400, 'Silk', 1.25, NULL),

-- Караван 1303 (Dwarven, 2025 Q2): Экспорт 190000 - Импорт 110000 = +80000
(4019, 1303, 'Steel Short Sword', 'EXPORT', 25, 760, 'Weapons', 1.10, 802),
(4020, 1303, 'Superior Plate Armor', 'EXPORT', 45, 3800, 'Armor', 1.15, 805),
(4021, 1303, 'Adamantine Ore', 'IMPORT', 110, 1000, 'Exotic Metals', 1.30, NULL),

-- Караван 1310 (Dwarven, 2026 Q1): Экспорт 220000 - Импорт 90000 = +130000
(4022, 1310, 'Masterwork Greatsword', 'EXPORT', 40, 5500, 'Weapons', 1.20, 806),
(4023, 1310, 'Mithril Bar', 'IMPORT', 180, 500, 'Exotic Metals', 1.10, NULL),

-- Караван 1304 (Gnome, 2025 Q3): Экспорт 135000 - Импорт 75000 = +60000
(4024, 1304, 'Cut Ruby', 'EXPORT', 30, 1800, 'Ornaments', 1.15, 820),
(4025, 1304, 'Polished Emerald', 'EXPORT', 30, 2700, 'Ornaments', 1.10, 821),
(4026, 1304, 'Uncut Diamond', 'IMPORT', 150, 500, 'Gems', 1.20, NULL),

-- Караван 1311 (Gnome, 2026 Q2): Экспорт 165000 - Импорт 65000 = +100000
(4027, 1311, 'Emerald Crown', 'EXPORT', 22, 7500, 'Ornaments', 1.25, 823),
(4028, 1311, 'Uncut Diamond', 'IMPORT', 130, 500, 'Gems', 1.15, NULL)
ON CONFLICT (goods_id) DO NOTHING;

-- 4. Дипломатические события (связаны с караванами для расчёта diplomatic_correlation)
INSERT INTO diplomatic_events (event_id, caravan_id, type, outcome, date, relationship_change, civilization_type) VALUES
(6001, 1301, 'trade_agreement', 'success', '2025-02-20', 8, 'Human'),
(6002, 1305, 'gift_exchange', 'success', '2025-08-15', 10, 'Human'),
(6003, 1308, 'trade_summit', 'success', '2026-01-25', 14, 'Human'),
(6004, 1302, 'tariff_dispute', 'tension', '2025-03-17', -4, 'Elven'),
(6005, 1306, 'logging_protest', 'hostile', '2025-11-10', -9, 'Elven'),
(6006, 1309, 'border_negotiation', 'tension', '2026-04-19', -7, 'Elven'),
(6007, 1303, 'kinship_feast', 'success', '2025-05-23', 6, 'Dwarven'),
(6008, 1310, 'alliance_pact', 'success', '2026-02-16', 12, 'Dwarven'),
(6009, 1304, 'tech_exchange', 'success', '2025-09-27', 5, 'Gnome'),
(6010, 1311, 'gem_guild_accord', 'success', '2026-05-08', 9, 'Gnome')
ON CONFLICT (event_id) DO NOTHING;

