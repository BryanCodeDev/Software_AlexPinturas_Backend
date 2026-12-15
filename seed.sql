-- ============================================================
-- Seed data para ALEX PINTURAS & ASOCIADOS S.A.S. (v2)
-- Ejecutar después del esquema principal. Es IDEMPOTENTE: se puede
-- correr varias veces sin duplicar datos.
--
-- Qué hace:
--   1. Limpia relojes y categorías/marcas de tecnología del seed anterior
--   2. Carga roles, usuarios, categorías y marcas de pinturas y ferretería
--   3. Carga 20 productos con imágenes (mismas rutas de /assets/images/productos)
--   4. Carga datos demo: pedidos (online y POS), pagos, facturas, reseñas,
--      carritos, cajas, kardex, zonas de envío y configuración
--
-- IMPORTANTE:
--   * Productos, precios, marcas y stock son EJEMPLOS: reemplázalos por los reales.
--   * Las fotos /assets/images/productos/producto-XX-NN.jpeg son las de relojes
--     que ya tenías: cámbialas por fotos reales de cada producto.
--   * Todos los datos demo usan correos @example.com y números AP-DEMO-* para
--     poder identificarlos y borrarlos antes de salir a producción.
--   * Los usuarios comparten el hash de contraseña del seed original.
--     Cambia las contraseñas de admin y cajero en el primer ingreso.
--   * Borra admin@example.com antes de producción.
-- ============================================================

-- ------------------------------------------------------------
-- 1. LIMPIEZA DEL CATÁLOGO ANTERIOR (relojes y tecnología)
-- ------------------------------------------------------------
DELETE FROM `products` WHERE `sku` LIKE 'REL-%';

DELETE FROM `categories`
WHERE `slug` IN ('relojes-pulsera','relojes-deportivos','relojes-elegantes','relojes-ninos','partes','equipos','accesorios','ultimas-unidades')
  AND NOT EXISTS (SELECT 1 FROM `products` p WHERE p.`category_id` = `categories`.`id`);

DELETE FROM `brands`
WHERE `slug` IN ('intel','amd','nvidia','asus','msi','cooler-master','toshiba','lg','samsung','acer','epson','hp','gigabyte','wacom','canon','kingston')
  AND NOT EXISTS (SELECT 1 FROM `products` p WHERE p.`brand_id` = `brands`.`id`);

-- ------------------------------------------------------------
-- 2. ROLES
-- ------------------------------------------------------------
INSERT IGNORE INTO `roles` (`id`, `name`, `description`, `permissions`) VALUES
(1, 'admin', 'Administrador de la tienda', JSON_ARRAY('users.read', 'users.write', 'users.delete', 'products.read', 'products.write', 'products.delete', 'categories.read', 'categories.write', 'categories.delete', 'orders.read', 'orders.write', 'orders.delete', 'invoices.read', 'invoices.write', 'settings.read', 'settings.write', 'dashboard.read', 'pos.access', 'pos.sell', 'cash_register.open', 'cash_register.close', 'reports.read')),
(2, 'user', 'Cliente registrado', JSON_ARRAY('orders.own.read', 'profile.read', 'profile.write', 'cart.read', 'cart.write', 'wishlist.read', 'wishlist.write')),
(3, 'guest', 'Cuenta invitada / soporte', JSON_ARRAY()),
(4, 'cashier', 'Cajero punto de venta', JSON_ARRAY('pos.access', 'pos.sell', 'cash_register.open', 'cash_register.close', 'products.read', 'orders.read', 'orders.write'));


-- ------------------------------------------------------------
-- 3. USUARIOS (staff + clientes demo)
-- ------------------------------------------------------------
INSERT IGNORE INTO `users` (`first_name`, `last_name`, `email`, `password_hash`, `role_id`, `phone`, `address`, `city`, `province`, `is_active`, `email_verified`, `last_login`) VALUES
('ALEX', 'Pinturas', 'admin@alexpinturas.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 1, '3001027616', 'Calle 77 # 16A – 38', 'Facatativá', 'Cundinamarca', TRUE, TRUE, NOW() - INTERVAL 1 DAY),
('Cajero', 'Pinturas', 'cajero@alexpinturas.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 4, '3001027616', 'Calle 77 # 16A – 38', 'Facatativá', 'Cundinamarca', TRUE, TRUE, NOW() - INTERVAL 2 HOUR),
('Admin', 'Prueba', 'admin@example.com', '$2a$12$YNNnDcaGRLrI.T6eodhEsegZI3Yo25cETiI1cUTc87kUTcox0eXBW', 1, '3000000000', NULL, 'Bogotá', 'Bogotá D.C.', TRUE, TRUE, NULL),
('Carlos', 'Ramírez', 'carlos.ramirez@example.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 2, '3105550101', 'Carrera 5 # 12-30', 'Facatativá', 'Cundinamarca', TRUE, TRUE, NOW() - INTERVAL 3 DAY),
('Laura', 'Gómez', 'laura.gomez@example.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 2, '3115550102', 'Calle 8 # 4-21', 'Mosquera', 'Cundinamarca', TRUE, TRUE, NOW() - INTERVAL 5 DAY),
('Andrés', 'Pineda', 'andres.pineda@example.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 2, '3125550103', 'Diagonal 15 # 7-45', 'Madrid', 'Cundinamarca', TRUE, TRUE, NOW() - INTERVAL 9 DAY),
('Marcela', 'Torres', 'marcela.torres@example.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 2, '3135550104', 'Carrera 10 # 20-18', 'Funza', 'Cundinamarca', TRUE, TRUE, NOW() - INTERVAL 1 DAY),
('Jhon', 'Castillo', 'jhon.castillo@example.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 2, '3145550105', 'Calle 3 # 9-60', 'Bojacá', 'Cundinamarca', TRUE, FALSE, NULL),
('Diana', 'Rojas', 'diana.rojas@example.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 2, '3155550106', 'Calle 85 # 15-20', 'Bogotá', 'Bogotá D.C.', TRUE, TRUE, NOW() - INTERVAL 12 DAY),
('Taller', 'Los Andes', 'taller.losandes@example.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 2, '3165550107', 'Calle 14 # 2-80', 'Facatativá', 'Cundinamarca', TRUE, TRUE, NOW() - INTERVAL 4 DAY);


-- ------------------------------------------------------------
-- 4. CATEGORÍAS
-- ------------------------------------------------------------
INSERT INTO `categories` (`name`, `slug`, `description`, `seo_title`, `seo_description`, `is_active`, `sort_order`) VALUES
  ('Pinturas Arquitectónicas', 'pinturas-arquitectonicas', 'Vinilos, esmaltes, lacas y barnices para casas, apartamentos, locales y obras.', 'Pinturas Arquitectónicas | ALEX Pinturas', 'Vinilos, esmaltes, lacas y barnices para casas, apartamentos, locales y obras.', TRUE, 1),
  ('Pintura Automotriz', 'pintura-automotriz', 'Esmaltes, barnices y complementos para pintura y reparación de carrocerías.', 'Pintura Automotriz | ALEX Pinturas', 'Esmaltes, barnices y complementos para pintura y reparación de carrocerías.', TRUE, 2),
  ('Recubrimientos Industriales', 'recubrimientos-industriales', 'Anticorrosivos, epóxicos y poliuretanos para estructuras, maquinaria y pisos.', 'Recubrimientos Industriales | ALEX Pinturas', 'Anticorrosivos, epóxicos y poliuretanos para estructuras, maquinaria y pisos.', TRUE, 3),
  ('Masillas y Fondos', 'masillas-fondos', 'Masillas, fondos y selladores para preparar la superficie antes de pintar.', 'Masillas y Fondos | ALEX Pinturas', 'Masillas, fondos y selladores para preparar la superficie antes de pintar.', TRUE, 4),
  ('Brochas y Rodillos', 'brochas-rodillos', 'Brochas, rodillos y accesorios de aplicación para todo tipo de acabado.', 'Brochas y Rodillos | ALEX Pinturas', 'Brochas, rodillos y accesorios de aplicación para todo tipo de acabado.', TRUE, 5),
  ('Solventes y Disolventes', 'solventes-disolventes', 'Thinner, aguarrás y disolventes para diluir, limpiar y preparar.', 'Solventes y Disolventes | ALEX Pinturas', 'Thinner, aguarrás y disolventes para diluir, limpiar y preparar.', TRUE, 6),
  ('Cintas y Abrasivos', 'cintas-abrasivos', 'Cintas de enmascarar, lijas y abrasivos para preparación y acabado.', 'Cintas y Abrasivos | ALEX Pinturas', 'Cintas de enmascarar, lijas y abrasivos para preparación y acabado.', TRUE, 7),
  ('Herramientas y Ferretería', 'herramientas-ferreteria', 'Herramientas manuales y artículos de ferretería para el día a día.', 'Herramientas y Ferretería | ALEX Pinturas', 'Herramientas manuales y artículos de ferretería para el día a día.', TRUE, 8)
ON DUPLICATE KEY UPDATE
  `name` = VALUES(`name`), `description` = VALUES(`description`),
  `seo_title` = VALUES(`seo_title`), `seo_description` = VALUES(`seo_description`),
  `is_active` = TRUE, `deleted_at` = NULL, `sort_order` = VALUES(`sort_order`);

UPDATE `categories` SET `parent_id` = NULL WHERE `slug` IN ('pinturas-arquitectonicas','pintura-automotriz','recubrimientos-industriales','masillas-fondos','brochas-rodillos','solventes-disolventes','cintas-abrasivos','herramientas-ferreteria');

-- ------------------------------------------------------------
-- 5. MARCAS
-- ------------------------------------------------------------
INSERT INTO `brands` (`name`, `slug`, `description`, `is_active`) VALUES
  ('Genérico', 'generico', 'Productos sin marca específica', TRUE),
  ('Sherwin-Williams', 'sherwin-williams', 'Pinturas y recubrimientos', TRUE),
  ('Pinturas Toco', 'pinturas-toco', 'Pinturas arquitectónicas', TRUE),
  ('Dinsor', 'dinsor', 'Pinturas y recubrimientos', TRUE),
  ('Bergstein', 'bergstein', 'Pinturas y esmaltes', TRUE),
  ('Rust-Oleum', 'rust-oleum', 'Anticorrosivos y esmaltes', TRUE),
  ('3M', '3m', 'Cintas, abrasivos y soluciones de preparación', TRUE),
  ('Stanley', 'stanley', 'Herramientas manuales', TRUE),
  ('Black+Decker', 'black-decker', 'Herramientas y accesorios', TRUE),
  ('Bosch', 'bosch', 'Herramientas y accesorios', TRUE),
  ('Makita', 'makita', 'Herramientas y accesorios', TRUE)
ON DUPLICATE KEY UPDATE `description` = VALUES(`description`), `is_active` = TRUE;

-- ------------------------------------------------------------
-- 6. PRODUCTOS (INSERT IGNORE: no pisa productos que ya editaste)
-- ------------------------------------------------------------
INSERT IGNORE INTO `products` (`category_id`, `brand_id`, `name`, `slug`, `sku`, `short_description`, `description`,
  `specifications`, `features`, `warranty`, `price`, `original_price`, `discount_percent`, `cost_price`, `stock`, `min_stock`,
  `weight`, `dimensions`, `is_active`, `is_featured`, `is_new`, `is_on_sale`, `sale_starts_at`, `sale_ends_at`, `meta_title`, `meta_description`) VALUES
((SELECT id FROM categories WHERE slug='pinturas-arquitectonicas' LIMIT 1), (SELECT id FROM brands WHERE slug='pinturas-toco' LIMIT 1), 'Vinilo Tipo 1 Blanco Mate – Galón', 'vinilo-tipo-1-blanco-galon', 'PIN-001', 'Vinilo lavable de acabado mate para muros y techos interiores.', '<p>Vinilo para interiores con buen poder cubriente, fácil de aplicar con brocha o rodillo. Ideal para renovar salas, habitaciones y oficinas.</p>', '{"Presentación": "Galón", "Acabado": "Mate", "Uso": "Interior", "Base": "Agua", "Aplicación": "Brocha, rodillo"}', '["Base agua, bajo olor", "Fácil aplicación", "Acabado mate uniforme", "Se diluye con agua"]', NULL, 42000, NULL, 0, 28000, 60, 10, 4.0, '17 x 17 x 19 cm', TRUE, TRUE, FALSE, FALSE, NULL, NULL, 'Vinilo Tipo 1 Blanco Mate – Galón', 'Vinilo lavable de acabado mate para muros y techos interiores.'),
((SELECT id FROM categories WHERE slug='pinturas-arquitectonicas' LIMIT 1), (SELECT id FROM brands WHERE slug='pinturas-toco' LIMIT 1), 'Vinilo Tipo 2 Blanco – Cuñete 5 Galones', 'vinilo-tipo-2-blanco-cunete', 'PIN-002', 'Cuñete rendidor para obras grandes y repinte de fachadas o interiores.', '<p>Presentación económica para proyectos de mayor tamaño. Recomendado para repintes de interiores y exteriores protegidos.</p>', '{"Presentación": "Cuñete 5 galones", "Acabado": "Mate", "Uso": "Interior / exterior protegido", "Base": "Agua"}', '["Ahorro por volumen", "Buena cobertura", "Base agua"]', NULL, 165000, 189000, 13, 125000, 18, 4, 19.0, '30 x 30 x 36 cm', TRUE, TRUE, FALSE, TRUE, NOW() - INTERVAL 3 DAY, NOW() + INTERVAL 30 DAY, 'Vinilo Tipo 2 Blanco – Cuñete 5 Galones', 'Cuñete rendidor para obras grandes y repinte de fachadas o interiores.'),
((SELECT id FROM categories WHERE slug='pinturas-arquitectonicas' LIMIT 1), (SELECT id FROM brands WHERE slug='bergstein' LIMIT 1), 'Esmalte Sintético Brillante Blanco – Galón', 'esmalte-sintetico-blanco-galon', 'PIN-003', 'Esmalte brillante para madera, metal y superficies que necesitan acabado duro.', '<p>Esmalte a base de solvente para puertas, ventanas, rejas y muebles. Acabado brillante y resistente.</p>', '{"Presentación": "Galón", "Acabado": "Brillante", "Uso": "Madera y metal", "Base": "Solvente", "Dilución": "Thinner o varsol"}', '["Acabado brillante duradero", "Para madera y metal", "Se aplica con brocha, rodillo o pistola"]', NULL, 78000, NULL, 0, 52000, 35, 8, 3.8, '17 x 17 x 19 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Esmalte Sintético Brillante Blanco – Galón', 'Esmalte brillante para madera, metal y superficies que necesitan acabado duro.'),
((SELECT id FROM categories WHERE slug='recubrimientos-industriales' LIMIT 1), (SELECT id FROM brands WHERE slug='dinsor' LIMIT 1), 'Poliuretano 2K Transparente Alto Brillo – Kit', 'poliuretano-2k-transparente-kit', 'PIN-004', 'Kit de poliuretano de dos componentes para acabados de alta exigencia.', '<p>Recubrimiento de dos componentes (resina + catalizador) para superficies que requieren dureza y brillo. Consulta con un asesor la proporción de mezcla recomendada.</p>', '{"Presentación": "Kit resina + catalizador", "Acabado": "Alto brillo", "Componentes": "2"}', '["Dos componentes", "Alta dureza", "Alto brillo"]', NULL, 189000, NULL, 0, 135000, 12, 3, 4.5, '25 x 25 x 22 cm', TRUE, TRUE, TRUE, FALSE, NULL, NULL, 'Poliuretano 2K Transparente Alto Brillo – Kit', 'Kit de poliuretano de dos componentes para acabados de alta exigencia.'),
((SELECT id FROM categories WHERE slug='recubrimientos-industriales' LIMIT 1), (SELECT id FROM brands WHERE slug='sherwin-williams' LIMIT 1), 'Esmalte Epóxico para Pisos Gris – Galón', 'epoxico-pisos-gris-galon', 'PIN-005', 'Recubrimiento epóxico para pisos de bodegas, talleres y parqueaderos.', '<p>Pensado para pisos de concreto con tráfico. Se prepara la superficie y se aplica en capas siguiendo la ficha técnica.</p>', '{"Presentación": "Galón (kit)", "Color": "Gris", "Uso": "Pisos de concreto", "Componentes": "2"}', '["Para tráfico peatonal y vehicular liviano", "Fácil de limpiar", "Acabado uniforme"]', NULL, 215000, 239000, 10, 160000, 9, 3, 4.2, '25 x 25 x 22 cm', TRUE, FALSE, FALSE, TRUE, NOW() - INTERVAL 3 DAY, NOW() + INTERVAL 30 DAY, 'Esmalte Epóxico para Pisos Gris – Galón', 'Recubrimiento epóxico para pisos de bodegas, talleres y parqueaderos.'),
((SELECT id FROM categories WHERE slug='pinturas-arquitectonicas' LIMIT 1), (SELECT id FROM brands WHERE slug='dinsor' LIMIT 1), 'Laca Catalizada Transparente Brillante – Galón', 'laca-catalizada-transparente-galon', 'PIN-006', 'Laca para muebles y acabados en madera con aspecto liso y brillante.', '<p>Laca transparente para carpintería y muebles. Se utiliza con catalizador y se aplica con pistola.</p>', '{"Presentación": "Galón", "Acabado": "Brillante", "Uso": "Madera / muebles", "Aplicación": "Pistola"}', '["Resalta la veta", "Secado rápido", "Para carpintería fina"]', NULL, 98000, NULL, 0, 68000, 20, 5, 3.9, '17 x 17 x 19 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Laca Catalizada Transparente Brillante – Galón', 'Laca para muebles y acabados en madera con aspecto liso y brillante.'),
((SELECT id FROM categories WHERE slug='pintura-automotriz' LIMIT 1), (SELECT id FROM brands WHERE slug='sherwin-williams' LIMIT 1), 'Esmalte Automotriz Acrílico Negro – Cuarto', 'esmalte-automotriz-acrilico-negro-cuarto', 'PIN-007', 'Esmalte acrílico para repintado de carrocerías y piezas.', '<p>Esmalte para repintado automotriz. Para mejores resultados aplicar sobre fondo y proteger con barniz.</p>', '{"Presentación": "Cuarto de galón", "Color": "Negro", "Uso": "Automotriz", "Aplicación": "Pistola"}', '["Acabado uniforme", "Compatible con barniz automotriz", "Para retoques y repintado"]', NULL, 68000, NULL, 0, 45000, 24, 6, 1.1, '11 x 11 x 12 cm', TRUE, TRUE, FALSE, FALSE, NULL, NULL, 'Esmalte Automotriz Acrílico Negro – Cuarto', 'Esmalte acrílico para repintado de carrocerías y piezas.'),
((SELECT id FROM categories WHERE slug='pintura-automotriz' LIMIT 1), (SELECT id FROM brands WHERE slug='sherwin-williams' LIMIT 1), 'Barniz Automotriz Poliuretano 2K – Kit', 'barniz-automotriz-poliuretano-kit', 'PIN-008', 'Barniz de alto brillo para proteger y dar profundidad al color.', '<p>Barniz de dos componentes para terminar la pintura automotriz. Incluye catalizador. Consulta la proporción de mezcla con un asesor.</p>', '{"Presentación": "Kit barniz + catalizador", "Acabado": "Alto brillo", "Componentes": "2"}', '["Alto brillo", "Protección del color", "Dos componentes"]', NULL, 145000, 159000, 9, 100000, 14, 4, 1.6, '15 x 15 x 14 cm', TRUE, TRUE, TRUE, TRUE, NOW() - INTERVAL 3 DAY, NOW() + INTERVAL 30 DAY, 'Barniz Automotriz Poliuretano 2K – Kit', 'Barniz de alto brillo para proteger y dar profundidad al color.'),
((SELECT id FROM categories WHERE slug='masillas-fondos' LIMIT 1), (SELECT id FROM brands WHERE slug='generico' LIMIT 1), 'Fondo Gris Automotriz – Galón', 'fondo-gris-automotriz-galon', 'PIN-009', 'Fondo para preparar y nivelar la superficie antes de la pintura.', '<p>Fondo de relleno para lámina y piezas reparadas. Facilita el lijado y mejora la adherencia del acabado.</p>', '{"Presentación": "Galón", "Color": "Gris", "Uso": "Automotriz / metal"}', '["Buen relleno", "Lijado fácil", "Mejora adherencia"]', NULL, 72000, NULL, 0, 48000, 22, 5, 3.8, '17 x 17 x 19 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Fondo Gris Automotriz – Galón', 'Fondo para preparar y nivelar la superficie antes de la pintura.'),
((SELECT id FROM categories WHERE slug='masillas-fondos' LIMIT 1), (SELECT id FROM brands WHERE slug='generico' LIMIT 1), 'Masilla Plástica Poliéster – Galón', 'masilla-plastica-poliester-galon', 'PIN-010', 'Masilla para corregir abolladuras e imperfecciones en lámina.', '<p>Masilla de poliéster para reparaciones de carrocería. Se mezcla con endurecedor y se lija al curar.</p>', '{"Presentación": "Galón con endurecedor", "Uso": "Carrocería / metal"}', '["Fácil de lijar", "Rellena imperfecciones", "Incluye endurecedor"]', NULL, 58000, NULL, 0, 38000, 30, 8, 2.0, '17 x 17 x 15 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Masilla Plástica Poliéster – Galón', 'Masilla para corregir abolladuras e imperfecciones en lámina.'),
((SELECT id FROM categories WHERE slug='recubrimientos-industriales' LIMIT 1), (SELECT id FROM brands WHERE slug='rust-oleum' LIMIT 1), 'Anticorrosivo Rojo Óxido – Galón', 'anticorrosivo-rojo-oxido-galon', 'PIN-011', 'Pintura de protección contra el óxido para estructuras metálicas.', '<p>Base anticorrosiva para rejas, estructuras, tubería y maquinaria. Se recomienda terminar con esmalte.</p>', '{"Presentación": "Galón", "Color": "Rojo óxido", "Uso": "Metal", "Base": "Solvente"}', '["Protege el metal", "Se puede cubrir con esmalte", "Para interior y exterior"]', NULL, 64000, NULL, 0, 43000, 3, 6, 3.7, '17 x 17 x 19 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Anticorrosivo Rojo Óxido – Galón', 'Pintura de protección contra el óxido para estructuras metálicas.'),
((SELECT id FROM categories WHERE slug='brochas-rodillos' LIMIT 1), (SELECT id FROM brands WHERE slug='generico' LIMIT 1), 'Brocha de Cerda 3 Pulgadas', 'brocha-cerda-3-pulgadas', 'PIN-012', 'Brocha de cerda para muros, madera y metal.', '<p>Brocha de 3 pulgadas con mango de madera, adecuada para vinilos y esmaltes.</p>', '{"Ancho": "3 pulgadas", "Mango": "Madera"}', '["Cerda firme", "Buen agarre", "Uso general"]', NULL, 9500, NULL, 0, 5800, 80, 15, 0.12, '8 x 4 x 20 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Brocha de Cerda 3 Pulgadas', 'Brocha de cerda para muros, madera y metal.'),
((SELECT id FROM categories WHERE slug='brochas-rodillos' LIMIT 1), (SELECT id FROM brands WHERE slug='generico' LIMIT 1), 'Rodillo de Felpa 9 Pulgadas con Mango', 'rodillo-felpa-9-pulgadas', 'PIN-013', 'Rodillo para pintar muros y techos de forma rápida y pareja.', '<p>Rodillo de felpa de 9 pulgadas, ideal para vinilos en superficies amplias.</p>', '{"Ancho": "9 pulgadas", "Felpa": "Media"}', '["Aplicación pareja", "Rápido en superficies grandes", "Mango ergonómico"]', NULL, 14500, 16500, 12, 8800, 60, 12, 0.2, '25 x 8 x 8 cm', TRUE, TRUE, FALSE, TRUE, NOW() - INTERVAL 3 DAY, NOW() + INTERVAL 30 DAY, 'Rodillo de Felpa 9 Pulgadas con Mango', 'Rodillo para pintar muros y techos de forma rápida y pareja.'),
((SELECT id FROM categories WHERE slug='solventes-disolventes' LIMIT 1), (SELECT id FROM brands WHERE slug='generico' LIMIT 1), 'Thinner Corriente – Galón', 'thinner-corriente-galon', 'PIN-014', 'Disolvente para diluir esmaltes y limpiar herramientas.', '<p>Thinner de uso general para diluir pinturas a base de solvente y limpiar brochas y pistolas. Inflamable: manejar en lugar ventilado y lejos del fuego.</p>', '{"Presentación": "Galón", "Uso": "Dilución y limpieza"}', '["Uso general", "Limpia herramientas", "Diluye esmaltes"]', NULL, 34000, NULL, 0, 22000, 45, 10, 3.2, '17 x 17 x 19 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Thinner Corriente – Galón', 'Disolvente para diluir esmaltes y limpiar herramientas.'),
((SELECT id FROM categories WHERE slug='brochas-rodillos' LIMIT 1), (SELECT id FROM brands WHERE slug='generico' LIMIT 1), 'Brocha de Cerda 1½ Pulgadas', 'brocha-cerda-1-5-pulgadas', 'PIN-015', 'Brocha pequeña para detalles, marcos y retoques.', '<p>Brocha de 1½ pulgadas para zonas de difícil acceso y acabados finos.</p>', '{"Ancho": "1½ pulgadas", "Mango": "Madera"}', '["Ideal para detalles", "Liviana"]', NULL, 4500, NULL, 0, 2600, 100, 20, 0.06, '6 x 3 x 17 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Brocha de Cerda 1½ Pulgadas', 'Brocha pequeña para detalles, marcos y retoques.'),
((SELECT id FROM categories WHERE slug='cintas-abrasivos' LIMIT 1), (SELECT id FROM brands WHERE slug='3m' LIMIT 1), 'Cinta de Enmascarar 48 mm x 40 m', 'cinta-enmascarar-48mm-3m', 'PIN-016', 'Cinta de papel para proteger bordes y delimitar zonas al pintar.', '<p>Cinta de enmascarar para líneas limpias en trabajos de pintura. Retirar al terminar la aplicación.</p>', '{"Ancho": "48 mm", "Largo": "40 m", "Material": "Papel crepé"}', '["Líneas limpias", "Fácil de rasgar a mano", "Uso general"]', NULL, 11500, NULL, 0, 7200, 70, 15, 0.15, '5 x 5 x 5 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Cinta de Enmascarar 48 mm x 40 m', 'Cinta de papel para proteger bordes y delimitar zonas al pintar.'),
((SELECT id FROM categories WHERE slug='cintas-abrasivos' LIMIT 1), (SELECT id FROM brands WHERE slug='3m' LIMIT 1), 'Lija al Agua Grano 400 – Pliego', 'lija-agua-grano-400', 'PIN-017', 'Lija fina para acabados y preparación entre capas.', '<p>Lija al agua para lijado húmedo de superficies pintadas o con fondo.</p>', '{"Grano": "400", "Tipo": "Al agua", "Presentación": "Pliego"}', '["Acabado fino", "Uso en húmedo"]', NULL, 2200, NULL, 0, 1200, 200, 40, 0.01, '23 x 28 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Lija al Agua Grano 400 – Pliego', 'Lija fina para acabados y preparación entre capas.'),
((SELECT id FROM categories WHERE slug='solventes-disolventes' LIMIT 1), (SELECT id FROM brands WHERE slug='generico' LIMIT 1), 'Aguarrás Mineral – Galón', 'aguarras-mineral-galon', 'PIN-018', 'Disolvente para esmaltes y limpieza de superficies y equipos.', '<p>Aguarrás de uso general para diluir esmaltes y limpiar herramientas. Producto inflamable.</p>', '{"Presentación": "Galón", "Uso": "Dilución y limpieza"}', '["Uso general", "Limpieza de brochas"]', NULL, 38000, NULL, 0, 25000, 25, 6, 3.2, '17 x 17 x 19 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Aguarrás Mineral – Galón', 'Disolvente para esmaltes y limpieza de superficies y equipos.'),
((SELECT id FROM categories WHERE slug='herramientas-ferreteria' LIMIT 1), (SELECT id FROM brands WHERE slug='stanley' LIMIT 1), 'Juego de Destornilladores 6 Piezas', 'juego-destornilladores-6-piezas', 'PIN-019', 'Set de destornilladores planos y de estrella para el taller o el hogar.', '<p>Juego de 6 destornilladores de punta plana y Phillips con mango antideslizante.</p>', '{"Piezas": "6", "Puntas": "Plana y Phillips"}', '["Mango antideslizante", "Para el hogar y taller"]', NULL, 42000, 49000, 14, 28000, 15, 4, 0.5, '30 x 12 x 4 cm', TRUE, FALSE, FALSE, TRUE, NOW() - INTERVAL 3 DAY, NOW() + INTERVAL 30 DAY, 'Juego de Destornilladores 6 Piezas', 'Set de destornilladores planos y de estrella para el taller o el hogar.'),
((SELECT id FROM categories WHERE slug='herramientas-ferreteria' LIMIT 1), (SELECT id FROM brands WHERE slug='generico' LIMIT 1), 'Espátula de Acero 3 Pulgadas', 'espatula-acero-3-pulgadas', 'PIN-020', 'Espátula para aplicar masilla, raspar pintura vieja y limpiar superficies.', '<p>Espátula de hoja de acero de 3 pulgadas con mango de plástico.</p>', '{"Ancho": "3 pulgadas", "Hoja": "Acero"}', '["Hoja flexible", "Mango cómodo"]', NULL, 8500, NULL, 0, 5000, 50, 10, 0.15, '20 x 8 x 3 cm', TRUE, FALSE, FALSE, FALSE, NULL, NULL, 'Espátula de Acero 3 Pulgadas', 'Espátula para aplicar masilla, raspar pintura vieja y limpiar superficies.');

-- ------------------------------------------------------------
-- 7. IMÁGENES (mismas rutas que ya tenías; reemplaza por fotos reales)
-- ------------------------------------------------------------
INSERT IGNORE INTO `product_images` (`product_id`, `url`, `alt_text`, `is_main`, `sort_order`) VALUES
((SELECT id FROM products WHERE sku='PIN-001' LIMIT 1), '/assets/images/productos/producto-01-01.jpeg', 'Vinilo blanco galón', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-001' LIMIT 1), '/assets/images/productos/producto-01-02.jpeg', 'Vinilo blanco galón – vista 2', FALSE, 2),
((SELECT id FROM products WHERE sku='PIN-001' LIMIT 1), '/assets/images/productos/producto-01-03.jpeg', 'Vinilo blanco galón – vista 3', FALSE, 3),
((SELECT id FROM products WHERE sku='PIN-002' LIMIT 1), '/assets/images/productos/producto-02-01.jpeg', 'Cuñete de vinilo', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-002' LIMIT 1), '/assets/images/productos/producto-02-02.jpeg', 'Cuñete de vinilo – vista 2', FALSE, 2),
((SELECT id FROM products WHERE sku='PIN-003' LIMIT 1), '/assets/images/productos/producto-03-01.jpeg', 'Esmalte sintético blanco', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-003' LIMIT 1), '/assets/images/productos/producto-03-02.jpeg', 'Esmalte sintético blanco – vista 2', FALSE, 2),
((SELECT id FROM products WHERE sku='PIN-003' LIMIT 1), '/assets/images/productos/producto-03-03.jpeg', 'Esmalte sintético blanco – vista 3', FALSE, 3),
((SELECT id FROM products WHERE sku='PIN-003' LIMIT 1), '/assets/images/productos/producto-03-04.jpeg', 'Esmalte sintético blanco – vista 4', FALSE, 4),
((SELECT id FROM products WHERE sku='PIN-003' LIMIT 1), '/assets/images/productos/producto-03-05.jpeg', 'Esmalte sintético blanco – vista 5', FALSE, 5),
((SELECT id FROM products WHERE sku='PIN-004' LIMIT 1), '/assets/images/productos/producto-04-01.jpeg', 'Poliuretano 2K', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-004' LIMIT 1), '/assets/images/productos/producto-04-02.jpeg', 'Poliuretano 2K – vista 2', FALSE, 2),
((SELECT id FROM products WHERE sku='PIN-005' LIMIT 1), '/assets/images/productos/producto-05-01.jpeg', 'Epóxico para pisos', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-006' LIMIT 1), '/assets/images/productos/producto-06-01.jpeg', 'Laca catalizada', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-006' LIMIT 1), '/assets/images/productos/producto-06-02.jpeg', 'Laca catalizada – vista 2', FALSE, 2),
((SELECT id FROM products WHERE sku='PIN-006' LIMIT 1), '/assets/images/productos/producto-06-03.jpeg', 'Laca catalizada – vista 3', FALSE, 3),
((SELECT id FROM products WHERE sku='PIN-007' LIMIT 1), '/assets/images/productos/producto-07-01.jpeg', 'Esmalte automotriz negro', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-007' LIMIT 1), '/assets/images/productos/producto-07-02.jpeg', 'Esmalte automotriz negro – vista 2', FALSE, 2),
((SELECT id FROM products WHERE sku='PIN-007' LIMIT 1), '/assets/images/productos/producto-07-03.jpeg', 'Esmalte automotriz negro – vista 3', FALSE, 3),
((SELECT id FROM products WHERE sku='PIN-008' LIMIT 1), '/assets/images/productos/producto-08-01.jpeg', 'Barniz automotriz', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-008' LIMIT 1), '/assets/images/productos/producto-08-02.jpeg', 'Barniz automotriz – vista 2', FALSE, 2),
((SELECT id FROM products WHERE sku='PIN-008' LIMIT 1), '/assets/images/productos/producto-08-03.jpeg', 'Barniz automotriz – vista 3', FALSE, 3),
((SELECT id FROM products WHERE sku='PIN-008' LIMIT 1), '/assets/images/productos/producto-08-04.jpeg', 'Barniz automotriz – vista 4', FALSE, 4),
((SELECT id FROM products WHERE sku='PIN-009' LIMIT 1), '/assets/images/productos/producto-09-01.jpeg', 'Fondo gris', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-009' LIMIT 1), '/assets/images/productos/producto-09-02.jpeg', 'Fondo gris – vista 2', FALSE, 2),
((SELECT id FROM products WHERE sku='PIN-009' LIMIT 1), '/assets/images/productos/producto-09-03.jpeg', 'Fondo gris – vista 3', FALSE, 3),
((SELECT id FROM products WHERE sku='PIN-010' LIMIT 1), '/assets/images/productos/producto-10-01.jpeg', 'Masilla plástica', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-011' LIMIT 1), '/assets/images/productos/producto-11-01.jpeg', 'Anticorrosivo rojo', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-012' LIMIT 1), '/assets/images/productos/producto-12-01.jpeg', 'Brocha 3 pulgadas', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-013' LIMIT 1), '/assets/images/productos/producto-13-01.jpeg', 'Rodillo de felpa', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-014' LIMIT 1), '/assets/images/productos/producto-14-01.jpeg', 'Thinner galón', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-015' LIMIT 1), '/assets/images/productos/producto-12-01.jpeg', 'Brocha 1½ pulgadas', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-016' LIMIT 1), '/assets/images/productos/producto-13-01.jpeg', 'Cinta de enmascarar', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-017' LIMIT 1), '/assets/images/productos/producto-10-01.jpeg', 'Lija al agua 400', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-018' LIMIT 1), '/assets/images/productos/producto-14-01.jpeg', 'Aguarrás galón', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-019' LIMIT 1), '/assets/images/productos/producto-11-01.jpeg', 'Juego de destornilladores', TRUE, 1),
((SELECT id FROM products WHERE sku='PIN-020' LIMIT 1), '/assets/images/productos/producto-12-01.jpeg', 'Espátula 3 pulgadas', TRUE, 1);

-- ------------------------------------------------------------
-- 8. ZONAS DE ENVÍO (se añaden solo las que no existen)
-- ------------------------------------------------------------
INSERT INTO `shipping_zones` (`city`, `cost`, `is_active`)
SELECT v.city, v.cost, TRUE FROM (SELECT 'Facatativá' AS city, 0 AS cost
  UNION ALL SELECT 'Bojacá' AS city, 8000 AS cost
  UNION ALL SELECT 'Bogotá D.C.' AS city, 12000 AS cost
  UNION ALL SELECT 'Mosquera' AS city, 0 AS cost
  UNION ALL SELECT 'Madrid' AS city, 5000 AS cost
  UNION ALL SELECT 'Funza' AS city, 5000 AS cost
) v WHERE NOT EXISTS (SELECT 1 FROM `shipping_zones` z WHERE z.`city` = v.city);

-- ------------------------------------------------------------
-- 9. CONFIGURACIÓN
-- ------------------------------------------------------------
INSERT INTO `settings` (`key`, `value`, `description`) VALUES
  ('site_name', '"ALEX Pinturas & Asociados S.A.S."', 'Nombre del sitio'),
  ('site_url', '"https://alexpinturas.com"', 'URL del sitio'),
  ('whatsapp_number', '"573001027616"', 'Número de WhatsApp para pedidos'),
  ('store_phone', '"(601) 755 9202"', 'Teléfono fijo de la tienda'),
  ('store_phone_secondary', '"(601) 373 7118"', 'Teléfono fijo alterno'),
  ('store_address', '"Calle 77 # 16A – 38, Facatativá, Cundinamarca"', 'Dirección de la tienda física'),
  ('store_hours', '"Lunes a sábado, atención por WhatsApp 24/7"', 'Horario de atención (ajusta al real)'),
  ('free_shipping_threshold', '100000', 'Monto mínimo para envío gratis'),
  ('default_currency', '"COP"', 'Moneda por defecto'),
  ('site_currency', '"COP"', 'Moneda del sitio (alias de default_currency)'),
  ('tax_rate', '0.19', 'Tasa de IVA en Colombia (19%)'),
  ('pos_enabled', 'true', 'Habilitar módulo de punto de venta (tienda física)'),
  ('maintenance_mode', '"false"', 'Modo mantenimiento'),
  ('low_stock_alert', 'true', 'Alertar cuando el stock baje del mínimo')
ON DUPLICATE KEY UPDATE `value` = VALUES(`value`), `description` = VALUES(`description`);

-- ------------------------------------------------------------
-- 10. CAJAS (POS)
-- ------------------------------------------------------------
INSERT INTO `cash_registers` (`user_id`, `opening_amount`, `closing_amount`, `expected_amount`, `difference`, `status`, `opened_at`, `closed_at`, `notes`)
SELECT u.id, 100000, 187500, 187500, 0, 'closed', NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY + INTERVAL 9 HOUR, 'DEMO: caja de ayer, cuadre exacto'
FROM `users` u WHERE u.`email` = 'cajero@alexpinturas.com'
  AND NOT EXISTS (SELECT 1 FROM `cash_registers` c WHERE c.`notes` = 'DEMO: caja de ayer, cuadre exacto');

INSERT INTO `cash_registers` (`user_id`, `opening_amount`, `status`, `opened_at`, `notes`)
SELECT u.id, 100000, 'open', NOW() - INTERVAL 1 DAY, 'DEMO: caja abierta del turno actual'
FROM `users` u WHERE u.`email` = 'cajero@alexpinturas.com'
  AND NOT EXISTS (SELECT 1 FROM `cash_registers` c WHERE c.`notes` = 'DEMO: caja abierta del turno actual');

-- ------------------------------------------------------------
-- 11. PEDIDOS DEMO (online + POS) — totales calculados:
--     subtotal = a precio de lista, discount = ahorro por oferta,
--     total = subtotal - discount + envío
-- ------------------------------------------------------------
INSERT IGNORE INTO `orders` (`user_id`, `order_number`, `channel`, `status`, `payment_status`, `payment_method`, `subtotal`, `discount`, `shipping_cost`, `total`, `currency`, `customer_name`, `customer_email`, `customer_phone`, `customer_document_type`, `customer_document_number`, `address`, `city`, `province`, `notes`, `payment_id`, `cash_register_id`, `external_reference`, `paid_at`, `shipped_at`, `delivered_at`, `cancelled_at`, `created_at`) VALUES
((SELECT id FROM users WHERE email='carlos.ramirez@example.com' LIMIT 1), 'AP-DEMO-0001', 'online', 'delivered', 'approved', 'mercadopago', 224000, 4000, 0, 220000, 'COP', 'Carlos Ramírez', 'carlos.ramirez@example.com', '3105550101', 'CC', '1012345001', 'Carrera 5 # 12-30', 'Facatativá', 'Cundinamarca', NULL, 'MP-DEMO-0001', NULL, 'AP-DEMO-0001', NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 23 DAY, NOW() - INTERVAL 22 DAY, NULL, NOW() - INTERVAL 25 DAY),
((SELECT id FROM users WHERE email='laura.gomez@example.com' LIMIT 1), 'AP-DEMO-0002', 'online', 'delivered', 'approved', 'mercadopago', 208000, 24000, 0, 184000, 'COP', 'Laura Gómez', 'laura.gomez@example.com', '3115550102', 'CC', '1012345002', 'Calle 8 # 4-21', 'Mosquera', 'Cundinamarca', NULL, 'MP-DEMO-0002', NULL, 'AP-DEMO-0002', NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 16 DAY, NOW() - INTERVAL 15 DAY, NULL, NOW() - INTERVAL 18 DAY),
((SELECT id FROM users WHERE email='andres.pineda@example.com' LIMIT 1), 'AP-DEMO-0003', 'online', 'shipped', 'approved', 'bank_transfer', 389000, 14000, 0, 375000, 'COP', 'Andrés Pineda', 'andres.pineda@example.com', '3125550103', 'CC', '1012345003', 'Diagonal 15 # 7-45', 'Madrid', 'Cundinamarca', NULL, NULL, NULL, 'AP-DEMO-0003', NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 4 DAY, NULL, NULL, NOW() - INTERVAL 6 DAY),
((SELECT id FROM users WHERE email='marcela.torres@example.com' LIMIT 1), 'AP-DEMO-0004', 'online', 'preparing', 'approved', 'mercadopago', 367000, 24000, 0, 343000, 'COP', 'Marcela Torres', 'marcela.torres@example.com', '3135550104', 'CC', '1012345004', 'Carrera 10 # 20-18', 'Funza', 'Cundinamarca', NULL, 'MP-DEMO-0004', NULL, 'AP-DEMO-0004', NOW() - INTERVAL 3 DAY, NULL, NULL, NULL, NOW() - INTERVAL 3 DAY),
((SELECT id FROM users WHERE email='diana.rojas@example.com' LIMIT 1), 'AP-DEMO-0005', 'online', 'paid', 'approved', 'mercadopago', 190000, 0, 0, 190000, 'COP', 'Diana Rojas', 'diana.rojas@example.com', '3155550106', 'CC', '1012345006', 'Calle 85 # 15-20', 'Bogotá', 'Bogotá D.C.', NULL, 'MP-DEMO-0005', NULL, 'AP-DEMO-0005', NOW() - INTERVAL 1 DAY, NULL, NULL, NULL, NOW() - INTERVAL 1 DAY),
((SELECT id FROM users WHERE email='jhon.castillo@example.com' LIMIT 1), 'AP-DEMO-0006', 'online', 'pending', 'pending', 'whatsapp', 136000, 0, 0, 136000, 'COP', 'Jhon Castillo', 'jhon.castillo@example.com', '3145550105', 'CC', '1012345005', 'Calle 3 # 9-60', 'Bojacá', 'Cundinamarca', 'Cliente pide asesoría de color por WhatsApp.', NULL, NULL, 'AP-DEMO-0006', NULL, NULL, NULL, NULL, NOW() - INTERVAL 1 DAY),
((SELECT id FROM users WHERE email='carlos.ramirez@example.com' LIMIT 1), 'AP-DEMO-0007', 'online', 'cancelled', 'cancelled', 'cash_on_delivery', 189000, 0, 0, 189000, 'COP', 'Carlos Ramírez', 'carlos.ramirez@example.com', '3105550101', 'CC', '1012345001', 'Carrera 5 # 12-30', 'Facatativá', 'Cundinamarca', 'Cliente canceló: encontró el producto en otra tienda.', NULL, NULL, 'AP-DEMO-0007', NULL, NULL, NULL, NOW() - INTERVAL 14 DAY, NOW() - INTERVAL 14 DAY),
((SELECT id FROM users WHERE email='laura.gomez@example.com' LIMIT 1), 'AP-DEMO-0008', 'online', 'refunded', 'refunded', 'mercadopago', 188000, 0, 0, 188000, 'COP', 'Laura Gómez', 'laura.gomez@example.com', '3115550102', 'CC', '1012345002', 'Calle 8 # 4-21', 'Mosquera', 'Cundinamarca', 'Devolución por error en el color; reembolso aprobado.', 'MP-DEMO-0008', NULL, 'AP-DEMO-0008', NOW() - INTERVAL 10 DAY, NULL, NULL, NULL, NOW() - INTERVAL 10 DAY),
((SELECT id FROM users WHERE email='taller.losandes@example.com' LIMIT 1), 'AP-DEMO-0009', 'online', 'delivered', 'approved', 'bank_transfer', 798000, 0, 0, 798000, 'COP', 'Taller Los Andes S.A.S.', 'taller.losandes@example.com', '3165550107', 'NIT', '900123456', 'Calle 14 # 2-80', 'Facatativá', 'Cundinamarca', 'Pedido de obra: entregar en horario de la mañana.', NULL, NULL, 'AP-DEMO-0009', NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 28 DAY, NOW() - INTERVAL 27 DAY, NULL, NOW() - INTERVAL 30 DAY),
(NULL, 'AP-DEMO-0010', 'pos', 'delivered', 'approved', 'cash', 36500, 0, 0, 36500, 'COP', 'Cliente de mostrador', 'mostrador@alexpinturas.com', '3000000000', 'CC', '0', 'Calle 77 # 16A – 38', 'Facatativá', 'Cundinamarca', NULL, NULL, (SELECT id FROM cash_registers WHERE notes='DEMO: caja de ayer, cuadre exacto' LIMIT 1), 'AP-DEMO-0010', NOW() - INTERVAL 2 DAY, NULL, NOW() - INTERVAL 0 DAY, NULL, NOW() - INTERVAL 2 DAY),
(NULL, 'AP-DEMO-0011', 'pos', 'delivered', 'approved', 'card_pos', 133000, 7000, 0, 126000, 'COP', 'Cliente de mostrador', 'mostrador@alexpinturas.com', '3000000000', 'CC', '0', 'Calle 77 # 16A – 38', 'Facatativá', 'Cundinamarca', NULL, NULL, (SELECT id FROM cash_registers WHERE notes='DEMO: caja abierta del turno actual' LIMIT 1), 'AP-DEMO-0011', NOW() - INTERVAL 1 DAY, NULL, NOW() - INTERVAL 0 DAY, NULL, NOW() - INTERVAL 1 DAY),
(NULL, 'AP-DEMO-0012', 'pos', 'delivered', 'approved', 'cash', 67500, 0, 0, 67500, 'COP', 'Cliente de mostrador', 'mostrador@alexpinturas.com', '3000000000', 'CC', '0', 'Calle 77 # 16A – 38', 'Facatativá', 'Cundinamarca', NULL, NULL, (SELECT id FROM cash_registers WHERE notes='DEMO: caja abierta del turno actual' LIMIT 1), 'AP-DEMO-0012', NOW() - INTERVAL 0 DAY, NULL, NOW() - INTERVAL 0 DAY, NULL, NOW() - INTERVAL 0 DAY);

-- ------------------------------------------------------------
-- 12. ÍTEMS DE PEDIDO
-- ------------------------------------------------------------
INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 4 AS quantity, 42000 AS unit_price, NULL AS discount_price, 168000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-001' WHERE o.order_number='AP-DEMO-0001'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 16500 AS unit_price, 14500 AS discount_price, 29000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-013' WHERE o.order_number='AP-DEMO-0001'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 11500 AS unit_price, NULL AS discount_price, 23000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-016' WHERE o.order_number='AP-DEMO-0001'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0001'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 189000 AS unit_price, 165000 AS discount_price, 165000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-002' WHERE o.order_number='AP-DEMO-0002'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 9500 AS unit_price, NULL AS discount_price, 19000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-012' WHERE o.order_number='AP-DEMO-0002'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0002'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 68000 AS unit_price, NULL AS discount_price, 136000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-007' WHERE o.order_number='AP-DEMO-0003'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 159000 AS unit_price, 145000 AS discount_price, 145000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-008' WHERE o.order_number='AP-DEMO-0003'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 72000 AS unit_price, NULL AS discount_price, 72000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-009' WHERE o.order_number='AP-DEMO-0003'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 10 AS quantity, 2200 AS unit_price, NULL AS discount_price, 22000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-017' WHERE o.order_number='AP-DEMO-0003'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0003'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 239000 AS unit_price, 215000 AS discount_price, 215000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-005' WHERE o.order_number='AP-DEMO-0004'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 64000 AS unit_price, NULL AS discount_price, 128000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-011' WHERE o.order_number='AP-DEMO-0004'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0004'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 78000 AS unit_price, NULL AS discount_price, 156000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-003' WHERE o.order_number='AP-DEMO-0005'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 34000 AS unit_price, NULL AS discount_price, 34000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-014' WHERE o.order_number='AP-DEMO-0005'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0005'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 98000 AS unit_price, NULL AS discount_price, 98000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-006' WHERE o.order_number='AP-DEMO-0006'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 38000 AS unit_price, NULL AS discount_price, 38000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-018' WHERE o.order_number='AP-DEMO-0006'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0006'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 189000 AS unit_price, NULL AS discount_price, 189000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-004' WHERE o.order_number='AP-DEMO-0007'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0007'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 58000 AS unit_price, NULL AS discount_price, 116000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-010' WHERE o.order_number='AP-DEMO-0008'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 72000 AS unit_price, NULL AS discount_price, 72000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-009' WHERE o.order_number='AP-DEMO-0008'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0008'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 6 AS quantity, 64000 AS unit_price, NULL AS discount_price, 384000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-011' WHERE o.order_number='AP-DEMO-0009'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 4 AS quantity, 78000 AS unit_price, NULL AS discount_price, 312000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-003' WHERE o.order_number='AP-DEMO-0009'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 3 AS quantity, 34000 AS unit_price, NULL AS discount_price, 102000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-014' WHERE o.order_number='AP-DEMO-0009'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0009'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 9500 AS unit_price, NULL AS discount_price, 19000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-012' WHERE o.order_number='AP-DEMO-0010'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 4500 AS unit_price, NULL AS discount_price, 9000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-015' WHERE o.order_number='AP-DEMO-0010'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 8500 AS unit_price, NULL AS discount_price, 8500 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-020' WHERE o.order_number='AP-DEMO-0010'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0010'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 2 AS quantity, 42000 AS unit_price, NULL AS discount_price, 84000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-001' WHERE o.order_number='AP-DEMO-0011'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 1 AS quantity, 49000 AS unit_price, 42000 AS discount_price, 42000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-019' WHERE o.order_number='AP-DEMO-0011'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0011'));

INSERT INTO `order_items` (`order_id`,`product_id`,`product_name`,`product_sku`,`product_slug`,`quantity`,`unit_price`,`discount_price`,`subtotal`)
SELECT * FROM (
  SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 3 AS quantity, 11500 AS unit_price, NULL AS discount_price, 34500 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-016' WHERE o.order_number='AP-DEMO-0012'
  UNION ALL SELECT o.id AS order_id, p.id AS product_id, p.name AS product_name, p.sku AS product_sku, p.slug AS product_slug, 15 AS quantity, 2200 AS unit_price, NULL AS discount_price, 33000 AS subtotal FROM orders o JOIN products p ON p.sku='PIN-017' WHERE o.order_number='AP-DEMO-0012'
) t WHERE NOT EXISTS (SELECT 1 FROM order_items oi WHERE oi.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0012'));

-- ------------------------------------------------------------
-- 13. HISTORIAL DE ESTADOS
-- ------------------------------------------------------------

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 25 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0001'
  UNION ALL SELECT o.id AS order_id, 'paid' AS status, 'pending' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 24 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0001'
  UNION ALL SELECT o.id AS order_id, 'preparing' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido en preparación' AS notes, NOW() - INTERVAL 23 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0001'
  UNION ALL SELECT o.id AS order_id, 'shipped' AS status, 'preparing' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido despachado' AS notes, NOW() - INTERVAL 22 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0001'
  UNION ALL SELECT o.id AS order_id, 'delivered' AS status, 'shipped' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido entregado' AS notes, NOW() - INTERVAL 21 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0001'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0001'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 18 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0002'
  UNION ALL SELECT o.id AS order_id, 'paid' AS status, 'pending' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 17 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0002'
  UNION ALL SELECT o.id AS order_id, 'preparing' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido en preparación' AS notes, NOW() - INTERVAL 16 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0002'
  UNION ALL SELECT o.id AS order_id, 'shipped' AS status, 'preparing' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido despachado' AS notes, NOW() - INTERVAL 15 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0002'
  UNION ALL SELECT o.id AS order_id, 'delivered' AS status, 'shipped' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido entregado' AS notes, NOW() - INTERVAL 14 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0002'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0002'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 6 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0003'
  UNION ALL SELECT o.id AS order_id, 'paid' AS status, 'pending' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 5 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0003'
  UNION ALL SELECT o.id AS order_id, 'preparing' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido en preparación' AS notes, NOW() - INTERVAL 4 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0003'
  UNION ALL SELECT o.id AS order_id, 'shipped' AS status, 'preparing' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido despachado' AS notes, NOW() - INTERVAL 3 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0003'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0003'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 3 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0004'
  UNION ALL SELECT o.id AS order_id, 'paid' AS status, 'pending' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 2 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0004'
  UNION ALL SELECT o.id AS order_id, 'preparing' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido en preparación' AS notes, NOW() - INTERVAL 1 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0004'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0004'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 1 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0005'
  UNION ALL SELECT o.id AS order_id, 'paid' AS status, 'pending' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 0 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0005'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0005'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 1 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0006'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0006'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 14 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0007'
  UNION ALL SELECT o.id AS order_id, 'cancelled' AS status, 'pending' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido cancelado' AS notes, NOW() - INTERVAL 13 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0007'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0007'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 10 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0008'
  UNION ALL SELECT o.id AS order_id, 'paid' AS status, 'pending' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 9 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0008'
  UNION ALL SELECT o.id AS order_id, 'delivered' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido entregado' AS notes, NOW() - INTERVAL 8 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0008'
  UNION ALL SELECT o.id AS order_id, 'refunded' AS status, 'delivered' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Reembolso procesado' AS notes, NOW() - INTERVAL 7 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0008'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0008'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'pending' AS status, NULL AS previous_status, NULL AS changed_by, 'Pedido creado' AS notes, NOW() - INTERVAL 30 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0009'
  UNION ALL SELECT o.id AS order_id, 'paid' AS status, 'pending' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 29 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0009'
  UNION ALL SELECT o.id AS order_id, 'preparing' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido en preparación' AS notes, NOW() - INTERVAL 28 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0009'
  UNION ALL SELECT o.id AS order_id, 'shipped' AS status, 'preparing' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido despachado' AS notes, NOW() - INTERVAL 27 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0009'
  UNION ALL SELECT o.id AS order_id, 'delivered' AS status, 'shipped' AS previous_status, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido entregado' AS notes, NOW() - INTERVAL 26 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0009'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0009'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'paid' AS status, NULL AS previous_status, (SELECT id FROM users WHERE email='cajero@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 2 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0010'
  UNION ALL SELECT o.id AS order_id, 'delivered' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='cajero@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido entregado' AS notes, NOW() - INTERVAL 1 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0010'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0010'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'paid' AS status, NULL AS previous_status, (SELECT id FROM users WHERE email='cajero@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 1 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0011'
  UNION ALL SELECT o.id AS order_id, 'delivered' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='cajero@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido entregado' AS notes, NOW() - INTERVAL 0 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0011'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0011'));

INSERT INTO `order_status_history` (`order_id`,`status`,`previous_status`,`changed_by`,`notes`,`created_at`)
SELECT * FROM (
  SELECT o.id AS order_id, 'paid' AS status, NULL AS previous_status, (SELECT id FROM users WHERE email='cajero@alexpinturas.com' LIMIT 1) AS changed_by, 'Pago confirmado' AS notes, NOW() - INTERVAL 0 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0012'
  UNION ALL SELECT o.id AS order_id, 'delivered' AS status, 'paid' AS previous_status, (SELECT id FROM users WHERE email='cajero@alexpinturas.com' LIMIT 1) AS changed_by, 'Pedido entregado' AS notes, NOW() - INTERVAL 0 DAY AS created_at FROM orders o WHERE o.order_number='AP-DEMO-0012'
) h WHERE NOT EXISTS (SELECT 1 FROM order_status_history x WHERE x.order_id = (SELECT id FROM orders WHERE order_number='AP-DEMO-0012'));

-- ------------------------------------------------------------
-- 14. PAGOS (pasarela, transferencias y POS)
-- ------------------------------------------------------------
INSERT IGNORE INTO `payments` (`order_id`,`payment_id`,`reference`,`payment_method_id`,`payment_type`,`status`,`status_detail`,`amount`,`currency`,`fee`,`net_amount`,`payer_email`,`payer_id`,`external_reference`,`raw_data`,`signature_checked`,`processed_at`,`created_at`) VALUES
((SELECT id FROM orders WHERE order_number='AP-DEMO-0001'), 'MP-DEMO-0001', 'REF-AP-DEMO-0001', 'pse', 'bank_transfer', 'approved', 'accredited', 220000, 'COP', 8138, 211862, 'carlos.ramirez@example.com', NULL, 'AP-DEMO-0001', '{"demo": true, "order": "AP-DEMO-0001", "amount": 220000, "status": "approved"}', TRUE, NOW() - INTERVAL 25 DAY, NOW() - INTERVAL 25 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0002'), 'MP-DEMO-0002', 'REF-AP-DEMO-0002', 'visa', 'credit_card', 'approved', 'accredited', 184000, 'COP', 6954, 177046, 'laura.gomez@example.com', NULL, 'AP-DEMO-0002', '{"demo": true, "order": "AP-DEMO-0002", "amount": 184000, "status": "approved"}', TRUE, NOW() - INTERVAL 18 DAY, NOW() - INTERVAL 18 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0003'), 'TRF-DEMO-0003', 'REF-AP-DEMO-0003', 'bancolombia', 'bank_transfer', 'approved', 'accredited', 375000, 'COP', 0, 375000, 'andres.pineda@example.com', NULL, 'AP-DEMO-0003', '{"demo": true, "order": "AP-DEMO-0003", "amount": 375000, "status": "approved"}', FALSE, NOW() - INTERVAL 6 DAY, NOW() - INTERVAL 6 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0004'), 'MP-DEMO-0004', 'REF-AP-DEMO-0004', 'visa', 'credit_card', 'approved', 'accredited', 343000, 'COP', 12185, 330815, 'marcela.torres@example.com', NULL, 'AP-DEMO-0004', '{"demo": true, "order": "AP-DEMO-0004", "amount": 343000, "status": "approved"}', TRUE, NOW() - INTERVAL 3 DAY, NOW() - INTERVAL 3 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0005'), 'MP-DEMO-0005', 'REF-AP-DEMO-0005', 'pse', 'bank_transfer', 'approved', 'accredited', 190000, 'COP', 7151, 182849, 'diana.rojas@example.com', NULL, 'AP-DEMO-0005', '{"demo": true, "order": "AP-DEMO-0005", "amount": 190000, "status": "approved"}', TRUE, NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0008'), 'MP-DEMO-0008', 'REF-AP-DEMO-0008', 'visa', 'credit_card', 'refunded', 'refunded', 188000, 'COP', 7085, 180915, 'laura.gomez@example.com', NULL, 'AP-DEMO-0008', '{"demo": true, "order": "AP-DEMO-0008", "amount": 188000, "status": "refunded"}', TRUE, NOW() - INTERVAL 10 DAY, NOW() - INTERVAL 10 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0009'), 'TRF-DEMO-0009', 'REF-AP-DEMO-0009', 'bancolombia', 'bank_transfer', 'approved', 'accredited', 798000, 'COP', 0, 798000, 'taller.losandes@example.com', NULL, 'AP-DEMO-0009', '{"demo": true, "order": "AP-DEMO-0009", "amount": 798000, "status": "approved"}', FALSE, NOW() - INTERVAL 30 DAY, NOW() - INTERVAL 30 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0010'), 'POS-DEMO-0010', 'REF-AP-DEMO-0010', 'efectivo', 'cash', 'approved', 'accredited', 36500, 'COP', 0, 36500, 'mostrador@alexpinturas.com', NULL, 'AP-DEMO-0010', '{"demo": true, "order": "AP-DEMO-0010", "amount": 36500, "status": "approved"}', FALSE, NOW() - INTERVAL 2 DAY, NOW() - INTERVAL 2 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0011'), 'POS-DEMO-0011', 'REF-AP-DEMO-0011', 'datafono', 'card', 'approved', 'accredited', 126000, 'COP', 3150, 122850, 'mostrador@alexpinturas.com', NULL, 'AP-DEMO-0011', '{"demo": true, "order": "AP-DEMO-0011", "amount": 126000, "status": "approved"}', FALSE, NOW() - INTERVAL 1 DAY, NOW() - INTERVAL 1 DAY),
((SELECT id FROM orders WHERE order_number='AP-DEMO-0012'), 'POS-DEMO-0012', 'REF-AP-DEMO-0012', 'efectivo', 'cash', 'approved', 'accredited', 67500, 'COP', 0, 67500, 'mostrador@alexpinturas.com', NULL, 'AP-DEMO-0012', '{"demo": true, "order": "AP-DEMO-0012", "amount": 67500, "status": "approved"}', FALSE, NOW() - INTERVAL 0 DAY, NOW() - INTERVAL 0 DAY);

-- ------------------------------------------------------------
-- 15. FACTURAS ELECTRÓNICAS (DEMO: números y CUFE ficticios)
-- ------------------------------------------------------------
INSERT INTO `invoices` (`order_id`,`invoice_number`,`cufe`,`status`,`issued_at`)
SELECT o.id, 'DEMO-0001', 'demo-cufe-ap-demo-0001', 'issued', NOW() - INTERVAL 25 DAY FROM orders o
WHERE o.order_number='AP-DEMO-0001' AND NOT EXISTS (SELECT 1 FROM invoices i WHERE i.invoice_number='DEMO-0001');
INSERT INTO `invoices` (`order_id`,`invoice_number`,`cufe`,`status`,`issued_at`)
SELECT o.id, 'DEMO-0002', 'demo-cufe-ap-demo-0002', 'issued', NOW() - INTERVAL 18 DAY FROM orders o
WHERE o.order_number='AP-DEMO-0002' AND NOT EXISTS (SELECT 1 FROM invoices i WHERE i.invoice_number='DEMO-0002');
INSERT INTO `invoices` (`order_id`,`invoice_number`,`cufe`,`status`,`issued_at`)
SELECT o.id, 'DEMO-0003', 'demo-cufe-ap-demo-0003', 'issued', NOW() - INTERVAL 6 DAY FROM orders o
WHERE o.order_number='AP-DEMO-0003' AND NOT EXISTS (SELECT 1 FROM invoices i WHERE i.invoice_number='DEMO-0003');
INSERT INTO `invoices` (`order_id`,`invoice_number`,`cufe`,`status`,`issued_at`)
SELECT o.id, 'DEMO-0004', 'demo-cufe-ap-demo-0004', 'issued', NOW() - INTERVAL 3 DAY FROM orders o
WHERE o.order_number='AP-DEMO-0004' AND NOT EXISTS (SELECT 1 FROM invoices i WHERE i.invoice_number='DEMO-0004');
INSERT INTO `invoices` (`order_id`,`invoice_number`,`cufe`,`status`,`issued_at`)
SELECT o.id, 'DEMO-0009', 'demo-cufe-ap-demo-0009', 'issued', NOW() - INTERVAL 30 DAY FROM orders o
WHERE o.order_number='AP-DEMO-0009' AND NOT EXISTS (SELECT 1 FROM invoices i WHERE i.invoice_number='DEMO-0009');
INSERT INTO `invoices` (`order_id`,`invoice_number`,`cufe`,`status`,`issued_at`)
SELECT o.id, 'DEMO-0010', 'demo-cufe-ap-demo-0010', 'issued', NOW() - INTERVAL 2 DAY FROM orders o
WHERE o.order_number='AP-DEMO-0010' AND NOT EXISTS (SELECT 1 FROM invoices i WHERE i.invoice_number='DEMO-0010');

-- una factura con error para probar el panel de reintentos
INSERT INTO `invoices` (`order_id`,`invoice_number`,`status`,`error_message`)
SELECT o.id, 'DEMO-ERR-0005', 'error', 'DEMO: el proveedor de facturación no respondió (timeout)' FROM orders o
WHERE o.order_number='AP-DEMO-0005' AND NOT EXISTS (SELECT 1 FROM invoices i WHERE i.invoice_number='DEMO-ERR-0005');

UPDATE `orders` o JOIN `invoices` i ON i.order_id = o.id
SET o.invoice_id = i.id
WHERE o.order_number LIKE 'AP-DEMO-%' AND o.invoice_id IS NULL;

-- ------------------------------------------------------------
-- 16. RESEÑAS (la última queda pendiente de moderación)
-- ------------------------------------------------------------
INSERT IGNORE INTO `reviews` (`product_id`,`user_id`,`order_id`,`rating`,`title`,`comment`,`is_verified`,`is_approved`,`helpful_count`,`created_at`) VALUES
((SELECT id FROM products WHERE sku='PIN-001' LIMIT 1), (SELECT id FROM users WHERE email='carlos.ramirez@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0001' LIMIT 1), 5, 'Cubre muy bien', 'Con dos manos quedó parejo toda la sala. Fácil de aplicar.', 1, 1, 4, NOW() - INTERVAL 3 DAY),
((SELECT id FROM products WHERE sku='PIN-013' LIMIT 1), (SELECT id FROM users WHERE email='carlos.ramirez@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0001' LIMIT 1), 5, 'Rodillo cumplidor', 'No suelta pelusa y rinde para varias habitaciones.', 1, 1, 2, NOW() - INTERVAL 3 DAY),
((SELECT id FROM products WHERE sku='PIN-002' LIMIT 1), (SELECT id FROM users WHERE email='laura.gomez@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0002' LIMIT 1), 4, 'Buen precio por el cuñete', 'Rinde bastante, el color blanco queda limpio. Tardó un día más de lo esperado en llegar.', 1, 1, 1, NOW() - INTERVAL 6 DAY),
((SELECT id FROM products WHERE sku='PIN-011' LIMIT 1), (SELECT id FROM users WHERE email='taller.losandes@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0009' LIMIT 1), 5, 'Lo usamos en toda la reja', 'Buen anticorrosivo, lo pedimos por cantidad para la obra.', 1, 1, 3, NOW() - INTERVAL 27 DAY),
((SELECT id FROM products WHERE sku='PIN-003' LIMIT 1), (SELECT id FROM users WHERE email='taller.losandes@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0009' LIMIT 1), 4, 'Buen brillo', 'Brillo uniforme sobre metal ya preparado.', 1, 1, 0, NOW() - INTERVAL 27 DAY),
((SELECT id FROM products WHERE sku='PIN-007' LIMIT 1), (SELECT id FROM users WHERE email='andres.pineda@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0003' LIMIT 1), 5, 'Buen color', 'Tono parejo, lo combinamos con barniz y quedó muy bien.', 1, 1, 2, NOW() - INTERVAL 9 DAY),
((SELECT id FROM products WHERE sku='PIN-016' LIMIT 1), (SELECT id FROM users WHERE email='carlos.ramirez@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0001' LIMIT 1), 4, 'Líneas limpias', 'Cumple, no deja residuos al retirarla.', 1, 1, 0, NOW() - INTERVAL 3 DAY),
((SELECT id FROM products WHERE sku='PIN-012' LIMIT 1), (SELECT id FROM users WHERE email='laura.gomez@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0002' LIMIT 1), 3, 'Normal', 'Cumple para trabajos básicos, perdió algo de cerda al principio.', 1, 1, 0, NOW() - INTERVAL 6 DAY),
((SELECT id FROM products WHERE sku='PIN-005' LIMIT 1), (SELECT id FROM users WHERE email='marcela.torres@example.com' LIMIT 1), (SELECT id FROM orders WHERE order_number='AP-DEMO-0004' LIMIT 1), 5, 'Excelente para bodega', 'Muy buena atención y asesoría para la preparación del piso.', 0, 0, 0, NOW() - INTERVAL 12 DAY);

-- ------------------------------------------------------------
-- 17. CARRITOS ACTIVOS (clientes con compra en curso)
-- ------------------------------------------------------------
INSERT IGNORE INTO `cart_items` (`user_id`,`product_id`,`quantity`) VALUES
((SELECT id FROM users WHERE email='diana.rojas@example.com' LIMIT 1), (SELECT id FROM products WHERE sku='PIN-001' LIMIT 1), 3),
((SELECT id FROM users WHERE email='diana.rojas@example.com' LIMIT 1), (SELECT id FROM products WHERE sku='PIN-013' LIMIT 1), 1),
((SELECT id FROM users WHERE email='jhon.castillo@example.com' LIMIT 1), (SELECT id FROM products WHERE sku='PIN-014' LIMIT 1), 2),
((SELECT id FROM users WHERE email='jhon.castillo@example.com' LIMIT 1), (SELECT id FROM products WHERE sku='PIN-012' LIMIT 1), 1),
((SELECT id FROM users WHERE email='jhon.castillo@example.com' LIMIT 1), (SELECT id FROM products WHERE sku='PIN-016' LIMIT 1), 1);

-- ------------------------------------------------------------
-- 18. KARDEX (inventario inicial + movimientos de los pedidos demo)
--     Inicial = stock actual + salidas - devoluciones - compras - ajustes,
--     así el stock de products coincide con la suma del kardex.
-- ------------------------------------------------------------
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`created_by`,`created_at`)
SELECT * FROM (
  SELECT id AS product_id, 'in' AS type, 46 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-001'
  UNION ALL SELECT id AS product_id, 'in' AS type, 19 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-002'
  UNION ALL SELECT id AS product_id, 'in' AS type, 41 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-003'
  UNION ALL SELECT id AS product_id, 'in' AS type, 12 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-004'
  UNION ALL SELECT id AS product_id, 'in' AS type, 10 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-005'
  UNION ALL SELECT id AS product_id, 'in' AS type, 20 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-006'
  UNION ALL SELECT id AS product_id, 'in' AS type, 26 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-007'
  UNION ALL SELECT id AS product_id, 'in' AS type, 15 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-008'
  UNION ALL SELECT id AS product_id, 'in' AS type, 23 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-009'
  UNION ALL SELECT id AS product_id, 'in' AS type, 30 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-010'
  UNION ALL SELECT id AS product_id, 'in' AS type, 11 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-011'
  UNION ALL SELECT id AS product_id, 'in' AS type, 54 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-012'
  UNION ALL SELECT id AS product_id, 'in' AS type, 62 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-013'
  UNION ALL SELECT id AS product_id, 'in' AS type, 51 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-014'
  UNION ALL SELECT id AS product_id, 'in' AS type, 102 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-015'
  UNION ALL SELECT id AS product_id, 'in' AS type, 75 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-016'
  UNION ALL SELECT id AS product_id, 'in' AS type, 225 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-017'
  UNION ALL SELECT id AS product_id, 'in' AS type, 25 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-018'
  UNION ALL SELECT id AS product_id, 'in' AS type, 16 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-019'
  UNION ALL SELECT id AS product_id, 'in' AS type, 51 AS quantity, 'Inventario inicial' AS reason, 'manual' AS reference_type, (SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1) AS created_by, NOW() - INTERVAL 45 DAY AS created_at FROM products WHERE sku='PIN-020'
) k
WHERE NOT EXISTS (SELECT 1 FROM stock_movements sm WHERE sm.reason = 'Inventario inicial' AND sm.product_id IN (SELECT id FROM products WHERE sku LIKE 'PIN-%'));

-- salidas por pedido
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',4,'Venta AP-DEMO-0001','order',o.id,NOW() - INTERVAL 25 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0001' WHERE p.sku='PIN-001'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0001','order',o.id,NOW() - INTERVAL 25 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0001' WHERE p.sku='PIN-013'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0001','order',o.id,NOW() - INTERVAL 25 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0001' WHERE p.sku='PIN-016'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',1,'Venta AP-DEMO-0002','order',o.id,NOW() - INTERVAL 18 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0002' WHERE p.sku='PIN-002'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0002','order',o.id,NOW() - INTERVAL 18 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0002' WHERE p.sku='PIN-012'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0003','order',o.id,NOW() - INTERVAL 6 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0003' WHERE p.sku='PIN-007'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',1,'Venta AP-DEMO-0003','order',o.id,NOW() - INTERVAL 6 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0003' WHERE p.sku='PIN-008'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',1,'Venta AP-DEMO-0003','order',o.id,NOW() - INTERVAL 6 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0003' WHERE p.sku='PIN-009'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',10,'Venta AP-DEMO-0003','order',o.id,NOW() - INTERVAL 6 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0003' WHERE p.sku='PIN-017'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',1,'Venta AP-DEMO-0004','order',o.id,NOW() - INTERVAL 3 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0004' WHERE p.sku='PIN-005'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0004','order',o.id,NOW() - INTERVAL 3 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0004' WHERE p.sku='PIN-011'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0005','order',o.id,NOW() - INTERVAL 1 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0005' WHERE p.sku='PIN-003'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',1,'Venta AP-DEMO-0005','order',o.id,NOW() - INTERVAL 1 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0005' WHERE p.sku='PIN-014'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0008','order',o.id,NOW() - INTERVAL 10 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0008' WHERE p.sku='PIN-010'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',1,'Venta AP-DEMO-0008','order',o.id,NOW() - INTERVAL 10 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0008' WHERE p.sku='PIN-009'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'in',2,'Devolución AP-DEMO-0008','order',o.id,NOW() - INTERVAL 5 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0008' WHERE p.sku='PIN-010'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='in');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'in',1,'Devolución AP-DEMO-0008','order',o.id,NOW() - INTERVAL 5 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0008' WHERE p.sku='PIN-009'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='in');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',6,'Venta AP-DEMO-0009','order',o.id,NOW() - INTERVAL 30 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0009' WHERE p.sku='PIN-011'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',4,'Venta AP-DEMO-0009','order',o.id,NOW() - INTERVAL 30 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0009' WHERE p.sku='PIN-003'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',3,'Venta AP-DEMO-0009','order',o.id,NOW() - INTERVAL 30 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0009' WHERE p.sku='PIN-014'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0010','order',o.id,NOW() - INTERVAL 2 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0010' WHERE p.sku='PIN-012'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0010','order',o.id,NOW() - INTERVAL 2 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0010' WHERE p.sku='PIN-015'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',1,'Venta AP-DEMO-0010','order',o.id,NOW() - INTERVAL 2 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0010' WHERE p.sku='PIN-020'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',2,'Venta AP-DEMO-0011','order',o.id,NOW() - INTERVAL 1 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0011' WHERE p.sku='PIN-001'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',1,'Venta AP-DEMO-0011','order',o.id,NOW() - INTERVAL 1 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0011' WHERE p.sku='PIN-019'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',3,'Venta AP-DEMO-0012','order',o.id,NOW() - INTERVAL 0 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0012' WHERE p.sku='PIN-016'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`reference_id`,`created_at`)
SELECT p.id,'out',15,'Venta AP-DEMO-0012','order',o.id,NOW() - INTERVAL 0 DAY FROM products p JOIN orders o ON o.order_number='AP-DEMO-0012' WHERE p.sku='PIN-017'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.reference_type='order' AND m.reference_id=o.id AND m.product_id=p.id AND m.type='out');

-- reposición de proveedor y ajuste manual
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`created_at`)
SELECT id,'in',20,'DEMO: compra a proveedor','purchase',NOW() - INTERVAL 15 DAY FROM products WHERE sku='PIN-001'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.product_id=products.id AND m.reason='DEMO: compra a proveedor');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`created_at`)
SELECT id,'in',30,'DEMO: compra a proveedor','purchase',NOW() - INTERVAL 15 DAY FROM products WHERE sku='PIN-012'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.product_id=products.id AND m.reason='DEMO: compra a proveedor');
INSERT INTO `stock_movements` (`product_id`,`type`,`quantity`,`reason`,`reference_type`,`created_by`,`created_at`)
SELECT id,'adjustment',-2,'DEMO: ajuste por envase dañado','manual',(SELECT id FROM users WHERE email='admin@alexpinturas.com' LIMIT 1),NOW() - INTERVAL 8 DAY FROM products WHERE sku='PIN-014'
  AND NOT EXISTS (SELECT 1 FROM stock_movements m WHERE m.product_id=products.id AND m.reason='DEMO: ajuste por envase dañado');

-- ============================================================
-- Fin del seed. Notas:
--  * PIN-011 (Anticorrosivo) queda con stock bajo el mínimo para probar alertas.
--  * Para borrar los datos demo: DELETE FROM orders WHERE order_number LIKE 'AP-DEMO-%';
--    DELETE FROM users WHERE email LIKE '%@example.com';
-- ============================================================