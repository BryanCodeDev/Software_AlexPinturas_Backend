-- ============================================================
-- Seed data para ALEX PINTURAS
-- Ejecutar manualmente después de correr el esquema principal.
-- Es idempotente: se puede ejecutar más de una vez. Categorías y marcas se
-- resuelven por slug (no por id), así funciona también sobre bases que ya
-- tenían categorías con otros ids. migrate.js crea las mismas categorías y marcas.
-- Categorías basadas en las de alexpinturas.com; los productos
-- son ejemplos: reemplaza precios, stock y códigos de barras reales.
-- ============================================================

-- ------------------------------------------------------------
-- ROLES
-- ------------------------------------------------------------
INSERT IGNORE INTO `roles` (`id`, `name`, `description`, `permissions`) VALUES
(1, 'admin', 'Administrador de la tienda', JSON_ARRAY('users.read', 'users.write', 'users.delete', 'products.read', 'products.write', 'products.delete', 'categories.read', 'categories.write', 'categories.delete', 'orders.read', 'orders.write', 'orders.delete', 'invoices.read', 'invoices.write', 'settings.read', 'settings.write', 'dashboard.read', 'pos.access', 'pos.sell', 'cash_register.open', 'cash_register.close', 'reports.read')),
(2, 'user', 'Cliente registrado', JSON_ARRAY('orders.own.read', 'profile.read', 'profile.write', 'cart.read', 'cart.write', 'wishlist.read', 'wishlist.write')),
(3, 'guest', 'Cuenta invitada / soporte', JSON_ARRAY()),
(4, 'cashier', 'Cajero punto de venta', JSON_ARRAY('pos.access', 'pos.sell', 'cash_register.open', 'cash_register.close', 'products.read', 'orders.read', 'orders.write'));

-- ------------------------------------------------------------
-- USUARIOS INICIALES
-- IMPORTANTE: cambia las contraseñas de admin y cajero en el primer ingreso
-- y reemplaza los correos/teléfonos por los reales.
-- ------------------------------------------------------------
INSERT IGNORE INTO `users` (`first_name`, `last_name`, `email`, `password_hash`, `role_id`, `phone`, `city`, `province`, `is_active`, `email_verified`) VALUES
('ALEX', 'Pinturas', 'admin@alexpinturas.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 1, '3133245600', 'Mosquera', 'Cundinamarca', TRUE, TRUE),
  ('Cajero', 'Pinturas', 'cajero@alexpinturas.com', '$2a$12$V1fB6UjokcZZoVYABU9zJ.JM3lxw.ASnaS8RU0Z5c5lMGA6oDYWFC', 4, '3133245601', 'Mosquera', 'Cundinamarca', TRUE, TRUE),
  ('Admin', 'Prueba', 'admin@example.com', '$2a$12$YNNnDcaGRLrI.T6eodhEsegZI3Yo25cETiI1cUTc87kUTcox0eXBW', 1, '3000000000', 'Bogotá', 'Cundinamarca', TRUE, TRUE);


-- ------------------------------------------------------------
-- CATEGORÍAS (por slug). Raíz: PARTES / EQUIPOS / Accesorios / Últimas Unidades
-- ------------------------------------------------------------
INSERT INTO categories (name, slug, description, is_active, sort_order) VALUES
  ('PARTES', 'partes', 'Componentes internos y externos para armar, mejorar y mantener tu equipo', TRUE, 1),
  ('EQUIPOS', 'equipos', 'Computadores completos y monitores', TRUE, 2),
  ('Accesorios', 'accesorios', 'Periféricos y accesorios para tu equipo de cómputo', TRUE, 3),
  ('Últimas Unidades', 'ultimas-unidades', 'Productos con pocas unidades disponibles', TRUE, 4)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description),
  is_active = IF(deleted_at IS NOT NULL, TRUE, is_active),
  deleted_at = NULL,
  sort_order = VALUES(sort_order);

UPDATE categories SET parent_id = NULL
WHERE deleted_at IS NULL AND slug IN ('partes', 'equipos', 'accesorios', 'ultimas-unidades');

-- ------------------------------------------------------------
-- MARCAS (por slug)
-- ------------------------------------------------------------
INSERT INTO brands (name, slug, description, is_active) VALUES
  ('Intel', 'intel', 'Procesadores y componentes Intel', TRUE),
  ('AMD', 'amd', 'Procesadores y gráficos AMD', TRUE),
  ('NVIDIA', 'nvidia', 'Tarjetas gráficas y tecnologías NVIDIA', TRUE),
  ('Genérico', 'generico', 'Accesorios y componentes sin marca específica', TRUE),
  ('ASUS', 'asus', 'Tarjetas madre, gráficas, portátiles y monitores ASUS', TRUE),
  ('MSI', 'msi', 'Componentes y equipos gaming MSI', TRUE),
  ('Cooler Master', 'cooler-master', 'Refrigeración, chasis y fuentes Cooler Master', TRUE),
  ('Toshiba', 'toshiba', 'Almacenamiento Toshiba', TRUE),
  ('LG', 'lg', 'Monitores y electrónica LG', TRUE),
  ('Samsung', 'samsung', 'Monitores, memorias y almacenamiento Samsung', TRUE),
  ('Acer', 'acer', 'Portátiles, equipos y monitores Acer', TRUE),
  ('Epson', 'epson', 'Impresoras y consumibles Epson', TRUE),
  ('HP', 'hp', 'Equipos e impresoras HP', TRUE),
  ('Gigabyte', 'gigabyte', 'Tarjetas madre y gráficas Gigabyte', TRUE),
  ('Wacom', 'wacom', 'Tabletas gráficas Wacom', TRUE),
  ('Canon', 'canon', 'Impresoras y cámaras Canon', TRUE),
  ('Kingston', 'kingston', 'Memorias y almacenamiento Kingston', TRUE)
ON DUPLICATE KEY UPDATE description = VALUES(description), is_active = TRUE;

-- ------------------------------------------------------------

-- ------------------------------------------------------------
-- CATEGORÍAS DE RELOJES (ALEX PINTURAS)
-- ------------------------------------------------------------
INSERT INTO categories (name, slug, description, is_active, sort_order) VALUES
  ('Relojes de Pulsera', 'relojes-pulsera', 'Relojes de pulsera para hombre, mujer y unisex', TRUE, 1),
  ('Relojes Deportivos', 'relojes-deportivos', 'Relojes deportivos y smartwatches para actividad física', TRUE, 2),
  ('Relojes Elegantes', 'relojes-elegantes', 'Relojes formales y elegantes para ocasiones especiales', TRUE, 3),
  ('Relojes Niños', 'relojes-ninos', 'Relojes diseñados para niños', TRUE, 4)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description),
  is_active = IF(deleted_at IS NOT NULL, TRUE, is_active),
  deleted_at = NULL,
  sort_order = VALUES(sort_order);

UPDATE categories SET parent_id = NULL
WHERE deleted_at IS NULL AND slug IN ('relojes-pulsera', 'relojes-deportivos', 'relojes-elegantes', 'relojes-ninos');

-- ------------------------------------------------------------
-- PRODUCTOS DESDE FOTOS (imágenes en frontend/public/assets/images/productos)
-- Las fotos de WhatsApp tomadas el mismo minuto se agrupan como variantes
-- de imagen de un mismo producto (producto-XX-01 es la principal).
-- Productos de ALEX PINTURAS: relojes con variantes de imagen y color.
-- ------------------------------------------------------------
INSERT IGNORE INTO `products` (
  `category_id`, `brand_id`, `name`, `slug`, `sku`, `barcode`, `short_description`, `description`,
  `specifications`, `features`, `warranty`, `price`, `original_price`, `discount_percent`,
  `cost_price`, `stock`, `min_stock`, `weight`, `dimensions`, `is_active`, `is_featured`,
  `is_new`, `is_on_sale`, `meta_title`, `meta_description`
) VALUES
-- PROD-01 Reloj de Pulsera Clásico Negro (3 variantes)
((SELECT id FROM categories WHERE slug = 'relojes-pulsera' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj de Pulsera Clásico Negro', 'reloj-pulsera-clasico-negro', 'REL-01', '7700001000322',
 'Reloj de pulsera clásico con correa de cuero negro y esfera analógica.',
 '<p>Reloj de pulsera clásico para hombre con correa de cuero genuino negro, esfera analógica blanca y cierre hebilla. Estilo elegante y atemporal.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Correa', 'Cuero negro', 'Esfera', 'Blanca', 'Cierre', 'Hebilla', 'Género', 'Hombre'),
 JSON_ARRAY('Correa de cuero', 'Esfera analógica', 'Estilo clásico', 'Resistente al agua'),
 '1 año', 89000, NULL, 0, 45000, 25, 5, 0.08, '4 x 4 x 1 cm',
 TRUE, TRUE, FALSE, FALSE, 'Reloj de Pulsera Clásico Negro', 'Reloj clásico de correa de cuero negro para hombre.'),

-- PROD-02 Reloj Deportivo Silicona (2 variantes)
((SELECT id FROM categories WHERE slug = 'relojes-deportivos' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Deportivo Silicona Azul', 'reloj-deportivo-silicona-azul', 'REL-02', '7700001000339',
 'Reloj deportivo con correa de silicona azul, cronómetro y resistencia al agua.',
 '<p>Reloj deportivo unisex con correa de silicona azul, función cronómetro, alarma y resistencia al agua. Ideal para actividad física y uso diario.</p>',
 JSON_OBJECT('Tipo', 'Digital', 'Correa', 'Silicona azul', 'Funciones', 'Cronómetro, alarma', 'Resistencia al agua', '3 ATM', 'Género', 'Unisex'),
 JSON_ARRAY('Correa de silicona', 'Cronómetro', 'Alarma', 'Resistente al agua 3 ATM', 'Deportivo'),
 '1 año', 65000, NULL, 0, 32000, 30, 8, 0.05, '4.5 x 4.5 x 1.2 cm',
 TRUE, FALSE, TRUE, FALSE, 'Reloj Deportivo Silicona Azul', 'Reloj deportivo con correa de silicona azul y cronómetro.'),

-- PROD-03 Reloj Elegante Acero (5 variantes)
((SELECT id FROM categories WHERE slug = 'relojes-elegantes' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Elegante Acero Inoxidable Plateado', 'reloj-elegante-acero-plateado', 'REL-03', '7700001000346',
 'Reloj elegante de acero inoxidable plateado con esfera blanca y brazalete metálico.',
 '<p>Reloj formal elegante con brazalete de acero inoxidable plateado, esfera blanca y manecillas doradas. Ideal para ocasiones especiales y uso de oficina.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Material', 'Acero inoxidable', 'Color', 'Plateado', 'Esfera', 'Blanca', 'Género', 'Hombre'),
 JSON_ARRAY('Acero inoxidable', 'Esfera blanca', 'Manecillas doradas', 'Estilo formal', 'Brazalete metálico'),
 '2 años', 145000, NULL, 0, 72000, 15, 3, 0.12, '4.2 x 4.2 x 1 cm',
 TRUE, TRUE, FALSE, FALSE, 'Reloj Elegante Acero Inoxidable Plateado', 'Reloj elegante de acero inoxidable plateado para ocasiones especiales.'),

-- PROD-04 Reloj de Mujer Rosa (2 variantes)
((SELECT id FROM categories WHERE slug = 'relojes-pulsera' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj de Mujer Esfera Rosa', 'reloj-mujer-esfera-rosa', 'REL-04', '7700001000353',
 'Reloj de mujer con correa de acero rosa y esfera rosa brillante.',
 '<p>Reloj femenino con correa de acero inoxidable en tono rosa, esfera rosa brillante y detalles de stris. Diseño delicado y moderno para el uso diario.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Correa', 'Acero rosa', 'Esfera', 'Rosa', 'Género', 'Mujer'),
 JSON_ARRAY('Correa acero rosa', 'Esfera rosa', 'Diseño femenino', 'Detalles stris', 'Uso diario'),
 '1 año', 78000, NULL, 0, 39000, 20, 5, 0.06, '3.5 x 3.5 x 0.8 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj de Mujer Esfera Rosa', 'Reloj femenino con correa de acero rosa y esfera brillante.'),

-- PROD-05 Reloj Niños Dibujo (1 variante)
((SELECT id FROM categories WHERE slug = 'relojes-ninos' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Niños Correa Silicona Rojo', 'reloj-ninos-silicona-rojo', 'REL-05', '7700001000360',
 'Reloj para niños con correa de silicona roja y esfera con números grandes.',
 '<p>Reloj infantil con correa de silicona roja suave, esfera con números grandes y fáciles de leer, y diseño divertido. Resistente a golpes y salpicaduras.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Correa', 'Silicona roja', 'Esfera', 'Números grandes', 'Género', 'Niños'),
 JSON_ARRAY('Correa silicona suave', 'Números grandes', 'Diseño divertido', 'Resistente a salpicaduras', 'Para niños'),
 '6 meses', 45000, NULL, 0, 22000, 35, 10, 0.04, '3.8 x 3.8 x 1 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj Niños Correa Silicona Rojo', 'Reloj infantil con correa de silicona roja y esfera fácil de leer.'),

-- PROD-06 Reloj Deportivo Negro (3 variantes)
((SELECT id FROM categories WHERE slug = 'relojes-deportivos' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Deportivo Negro Silicona', 'reloj-deportivo-negro-silicona', 'REL-06', '7700001000377',
 'Reloj deportivo con correa de silicona negra, esfera negra y cronómetro.',
 '<p>Reloj deportivo unisex con correa de silicona negra, esfera negra, cronómetro y resistencia al agua. Estilo moderno y resistente para el entrenamiento.</p>',
 JSON_OBJECT('Tipo', 'Digital', 'Correa', 'Silicona negra', 'Esfera', 'Negra', 'Funciones', 'Cronómetro', 'Resistencia al agua', '5 ATM'),
 JSON_ARRAY('Correa silicona negra', 'Esfera negra', 'Cronómetro', 'Resistente al agua 5 ATM', 'Estilo deportivo'),
 '1 año', 72000, NULL, 0, 36000, 25, 5, 0.05, '4.5 x 4.5 x 1.2 cm',
 TRUE, FALSE, TRUE, FALSE, 'Reloj Deportivo Negro Silicona', 'Reloj deportivo con correa de silicona negra y cronómetro.'),

-- PROD-07 Reloj Cuero Marrón (3 variantes)
((SELECT id FROM categories WHERE slug = 'relojes-pulsera' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Cuero Marrón Vintage', 'reloj-cuero-marron-vintage', 'REL-07', '7700001000384',
 'Reloj vintage con correa de cuero marrón y esfera beige.',
 '<p>Reloj de estilo vintage con correa de cuero marrón envejecido, esfera beige y números romanos. Toque retro y elegante para cualquier ocasión.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Correa', 'Cuero marrón', 'Esfera', 'Beige', 'Estilo', 'Vintage', 'Género', 'Unisex'),
 JSON_ARRAY('Correa cuero marrón', 'Esfera beige', 'Números romanos', 'Estilo vintage', 'Unisex'),
 '1 año', 68000, NULL, 0, 34000, 20, 5, 0.07, '4 x 4 x 1 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj Cuero Marrón Vintage', 'Reloj vintage con correa de cuero marrón y esfera beige.'),

-- PROD-08 Reloj Smartwatch (4 variantes)
((SELECT id FROM categories WHERE slug = 'relojes-deportivos' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Smartwatch Pantalla Tactil Negro', 'smartwatch-pantalla-tactil-negro', 'REL-08', '7700001000391',
 'Smartwatch con pantalla táctil, monitor de frecuencia cardíaca y notificaciones.',
 '<p>Reloj inteligente con pantalla táctil a color, monitor de frecuencia cardíaca, contador de pasos, notificaciones de llamadas y mensajes. Compatible con Android e iOS.</p>',
 JSON_OBJECT('Tipo', 'Smartwatch', 'Pantalla', 'Táctil a color', 'Conectividad', 'Bluetooth', 'Batería', 'Hasta 7 días', 'Compatibilidad', 'Android / iOS'),
 JSON_ARRAY('Pantalla táctil', 'Monitor cardíaco', 'Contador de pasos', 'Notificaciones', 'Bluetooth'),
 '1 año', 159000, NULL, 0, 85000, 12, 3, 0.04, '4.4 x 3.6 x 1 cm',
 TRUE, TRUE, FALSE, FALSE, 'Smartwatch Pantalla Tactil Negro', 'Smartwatch con pantalla táctil y monitor de frecuencia cardíaca.'),

-- PROD-09 Reloj Acero Negro (3 variantes)
((SELECT id FROM categories WHERE slug = 'relojes-elegantes' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Acero Inoxidable Negro', 'reloj-acero-inoxidable-negro', 'REL-09', '7700001000407',
 'Reloj elegante de acero inoxidable negro con esfera negra y brazalete metálico.',
 '<p>Reloj formal con brazalete de acero inoxidable negro, esfera negra y acabado pulido. Diseño sofisticado para uso ejecutivo y eventos formales.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Material', 'Acero inoxidable', 'Color', 'Negro', 'Esfera', 'Negra', 'Género', 'Hombre'),
 JSON_ARRAY('Acero inoxidable negro', 'Esfera negra', 'Acabado pulido', 'Estilo ejecutivo', 'Brazalete metálico'),
 '2 años', 135000, NULL, 0, 68000, 15, 3, 0.13, '4.2 x 4.2 x 1 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj Acero Inoxidable Negro', 'Reloj elegante de acero inoxidable negro para uso ejecutivo.'),

-- PROD-10 Reloj Mujer Oro (1 variante)
((SELECT id FROM categories WHERE slug = 'relojes-pulsera' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Mujer Acero Dorado', 'reloj-mujer-acero-dorado', 'REL-10', '7700001000414',
 'Reloj de mujer con brazalete de acero dorado y esfera blanca.',
 '<p>Reloj femenino con brazalete de acero inoxidable dorado, esfera blanca y detalles elegantes. Diseño delicado para mujeres que buscan estilo y sofisticación.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Material', 'Acero dorado', 'Esfera', 'Blanca', 'Género', 'Mujer'),
 JSON_ARRAY('Acero dorado', 'Esfera blanca', 'Diseño femenino', 'Elegant', 'Para occasions especiales'),
 '1 año', 95000, NULL, 0, 48000, 18, 5, 0.06, '3.5 x 3.5 x 0.8 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj Mujer Acero Dorado', 'Reloj de mujer con brazalete de acero dorado y esfera blanca.'),

-- PROD-11 Reloj Niños Azul (1 variante)
((SELECT id FROM categories WHERE slug = 'relojes-ninos' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Niños Silicona Azul', 'reloj-ninos-silicona-azul', 'REL-11', '7700001000421',
 'Reloj para niños con correa de silicona azul y esfera con dibujos animados.',
 '<p>Reloj infantil con correa de silicona azul brillante, esfera con dibujos animados y números fáciles de leer. Correa suave y cómoda para niños.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Correa', 'Silicona azul', 'Esfera', 'Dibujos animados', 'Género', 'Niños'),
 JSON_ARRAY('Correa silicona azul', 'Dibujos animados', 'Números fáciles de leer', 'Correa suave', 'Para niños'),
 '6 meses', 48000, NULL, 0, 24000, 30, 8, 0.04, '3.8 x 3.8 x 1 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj Niños Silicona Azul', 'Reloj infantil con correa de silicona azul y esfera divertida.'),

-- PROD-12 Reloj Cuero Negro (1 variante)
((SELECT id FROM categories WHERE slug = 'relojes-pulsera' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Cuero Negro Ejecutivo', 'reloj-cuero-negro-ejecutivo', 'REL-12', '7700001000438',
 'Reloj ejecutivo con correa de cuero negro y esfera negra.',
 '<p>Reloj ejecutivo con correa de cuero negro genuino, esfera negra y manecillas plateadas. Diseño sobrio y profesional para la oficina y reuniones.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Correa', 'Cuero negro', 'Esfera', 'Negra', 'Estilo', 'Ejecutivo', 'Género', 'Hombre'),
 JSON_ARRAY('Correa cuero negro', 'Esfera negra', 'Estilo ejecutivo', 'Sobrio y profesional', 'Para oficina'),
 '1 año', 85000, NULL, 0, 42000, 22, 5, 0.07, '4 x 4 x 1 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj Cuero Negro Ejecutivo', 'Reloj ejecutivo con correa de cuero negro y esfera negra.'),

-- PROD-13 Reloj Deportivo Verde (1 variante)
((SELECT id FROM categories WHERE slug = 'relojes-deportivos' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Deportivo Silicona Verde', 'reloj-deportivo-silicona-verde', 'REL-13', '7700001000445',
 'Reloj deportivo con correa de silicona verde y esfera negra.',
 '<p>Reloj deportivo con correa de silicona verde vibrante, esfera negra y función cronómetro. Ideal para actividades al aire libre y entrenamiento.</p>',
 JSON_OBJECT('Tipo', 'Digital', 'Correa', 'Silicona verde', 'Esfera', 'Negra', 'Funciones', 'Cronómetro', 'Resistencia al agua', '3 ATM'),
 JSON_ARRAY('Correa silicona verde', 'Esfera negra', 'Cronómetro', 'Resistente al agua 3 ATM', 'Actividades al aire libre'),
 '1 año', 69000, NULL, 0, 34000, 20, 5, 0.05, '4.5 x 4.5 x 1.2 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj Deportivo Silicona Verde', 'Reloj deportivo con correa de silicona verde y cronómetro.'),

-- PROD-14 Reloj Elegante Mujer Plateado (1 variante)
((SELECT id FROM categories WHERE slug = 'relojes-elegantes' LIMIT 1), (SELECT id FROM brands WHERE slug = 'generico' LIMIT 1),
 'Reloj Mujer Acero Plateado Esfera Blanca', 'reloj-mujer-acero-plateado-esfera-blanca', 'REL-14', '7700001000452',
 'Reloj de mujer con brazalete de acero plateado y esfera blanca.',
 '<p>Reloj femenino con brazalete de acero inoxidable plateado, esfera blanca y diseño minimalista. Ideal para uso diario y ocasiones especiales.</p>',
 JSON_OBJECT('Tipo', 'Analógico', 'Material', 'Acero plateado', 'Esfera', 'Blanca', 'Género', 'Mujer'),
 JSON_ARRAY('Acero plateado', 'Esfera blanca', 'Diseño minimalista', 'Femenino', 'Uso diario'),
 '1 año', 88000, NULL, 0, 44000, 16, 5, 0.06, '3.5 x 3.5 x 0.8 cm',
 TRUE, FALSE, FALSE, FALSE, 'Reloj Mujer Acero Plateado Esfera Blanca', 'Reloj de mujer con brazalete de acero plateado y esfera blanca.');

-- ------------------------------------------------------------
-- IMÁGENES DE PRODUCTO (variantes por producto; producto-XX-01 = principal)
-- ------------------------------------------------------------
INSERT IGNORE INTO `product_images` (`product_id`, `url`, `alt_text`, `is_main`, `sort_order`) VALUES
-- PROD-01 Reloj Clásico Negro (3 variantes)
((SELECT id FROM products WHERE slug = 'reloj-pulsera-clasico-negro' LIMIT 1), '/assets/images/productos/producto-01-01.jpeg', 'Reloj clásico negro vista frontal', TRUE, 1),
((SELECT id FROM products WHERE slug = 'reloj-pulsera-clasico-negro' LIMIT 1), '/assets/images/productos/producto-01-02.jpeg', 'Reloj clásico negro vista lateral', FALSE, 2),
((SELECT id FROM products WHERE slug = 'reloj-pulsera-clasico-negro' LIMIT 1), '/assets/images/productos/producto-01-03.jpeg', 'Reloj clásico negro detalle esfera', FALSE, 3),
-- PROD-02 Reloj Deportivo Silicona Azul (2 variantes)
((SELECT id FROM products WHERE slug = 'reloj-deportivo-silicona-azul' LIMIT 1), '/assets/images/productos/producto-02-01.jpeg', 'Reloj deportivo silicona azul vista frontal', TRUE, 1),
((SELECT id FROM products WHERE slug = 'reloj-deportivo-silicona-azul' LIMIT 1), '/assets/images/productos/producto-02-02.jpeg', 'Reloj deportivo silicona azul detalle correa', FALSE, 2),
-- PROD-03 Reloj Elegante Acero (5 variantes)
((SELECT id FROM products WHERE slug = 'reloj-elegante-acero-plateado' LIMIT 1), '/assets/images/productos/producto-03-01.jpeg', 'Reloj elegante acero plateado vista frontal', TRUE, 1),
((SELECT id FROM products WHERE slug = 'reloj-elegante-acero-plateado' LIMIT 1), '/assets/images/productos/producto-03-02.jpeg', 'Reloj elegante acero plateado vista lateral', FALSE, 2),
((SELECT id FROM products WHERE slug = 'reloj-elegante-acero-plateado' LIMIT 1), '/assets/images/productos/producto-03-03.jpeg', 'Reloj elegante acero plateado detalle esfera', FALSE, 3),
((SELECT id FROM products WHERE slug = 'reloj-elegante-acero-plateado' LIMIT 1), '/assets/images/productos/producto-03-04.jpeg', 'Reloj elegante acero plateado detalle brazalete', FALSE, 4),
((SELECT id FROM products WHERE slug = 'reloj-elegante-acero-plateado' LIMIT 1), '/assets/images/productos/producto-03-05.jpeg', 'Reloj elegante acero plateado uso en muñeca', FALSE, 5),
-- PROD-04 Reloj Mujer Rosa (2 variantes)
((SELECT id FROM products WHERE slug = 'reloj-mujer-esfera-rosa' LIMIT 1), '/assets/images/productos/producto-04-01.jpeg', 'Reloj mujer esfera rosa vista frontal', TRUE, 1),
((SELECT id FROM products WHERE slug = 'reloj-mujer-esfera-rosa' LIMIT 1), '/assets/images/productos/producto-04-02.jpeg', 'Reloj mujer esfera rosa detalle correa', FALSE, 2),
-- PROD-05 Reloj Niños Rojo (1 variante)
((SELECT id FROM products WHERE slug = 'reloj-ninos-silicona-rojo' LIMIT 1), '/assets/images/productos/producto-05-01.jpeg', 'Reloj niños silicona rojo vista principal', TRUE, 1),
-- PROD-06 Reloj Deportivo Negro (3 variantes)
((SELECT id FROM products WHERE slug = 'reloj-deportivo-negro-silicona' LIMIT 1), '/assets/images/productos/producto-06-01.jpeg', 'Reloj deportivo negro vista frontal', TRUE, 1),
((SELECT id FROM products WHERE slug = 'reloj-deportivo-negro-silicona' LIMIT 1), '/assets/images/productos/producto-06-02.jpeg', 'Reloj deportivo negro vista lateral', FALSE, 2),
((SELECT id FROM products WHERE slug = 'reloj-deportivo-negro-silicona' LIMIT 1), '/assets/images/productos/producto-06-03.jpeg', 'Reloj deportivo negro detalle esfera', FALSE, 3),
-- PROD-07 Reloj Cuero Marrón (3 variantes)
((SELECT id FROM products WHERE slug = 'reloj-cuero-marron-vintage' LIMIT 1), '/assets/images/productos/producto-07-01.jpeg', 'Reloj cuero marrón vintage vista frontal', TRUE, 1),
((SELECT id FROM products WHERE slug = 'reloj-cuero-marron-vintage' LIMIT 1), '/assets/images/productos/producto-07-02.jpeg', 'Reloj cuero marrón vintage vista lateral', FALSE, 2),
((SELECT id FROM products WHERE slug = 'reloj-cuero-marron-vintage' LIMIT 1), '/assets/images/productos/producto-07-03.jpeg', 'Reloj cuero marrón vintage detalle esfera', FALSE, 3),
-- PROD-08 Smartwatch (4 variantes)
((SELECT id FROM products WHERE slug = 'smartwatch-pantalla-tactil-negro' LIMIT 1), '/assets/images/productos/producto-08-01.jpeg', 'Smartwatch negro vista frontal', TRUE, 1),
((SELECT id FROM products WHERE slug = 'smartwatch-pantalla-tactil-negro' LIMIT 1), '/assets/images/productos/producto-08-02.jpeg', 'Smartwatch negro vista lateral', FALSE, 2),
((SELECT id FROM products WHERE slug = 'smartwatch-pantalla-tactil-negro' LIMIT 1), '/assets/images/productos/producto-08-03.jpeg', 'Smartwatch negro detalle pantalla', FALSE, 3),
((SELECT id FROM products WHERE slug = 'smartwatch-pantalla-tactil-negro' LIMIT 1), '/assets/images/productos/producto-08-04.jpeg', 'Smartwatch negro en muñeca', FALSE, 4),
-- PROD-09 Reloj Acero Negro (3 variantes)
((SELECT id FROM products WHERE slug = 'reloj-acero-inoxidable-negro' LIMIT 1), '/assets/images/productos/producto-09-01.jpeg', 'Reloj acero negro vista frontal', TRUE, 1),
((SELECT id FROM products WHERE slug = 'reloj-acero-inoxidable-negro' LIMIT 1), '/assets/images/productos/producto-09-02.jpeg', 'Reloj acero negro vista lateral', FALSE, 2),
((SELECT id FROM products WHERE slug = 'reloj-acero-inoxidable-negro' LIMIT 1), '/assets/images/productos/producto-09-03.jpeg', 'Reloj acero negro detalle esfera', FALSE, 3),
-- PROD-10 Reloj Mujer Oro (1 variante)
((SELECT id FROM products WHERE slug = 'reloj-mujer-acero-dorado' LIMIT 1), '/assets/images/productos/producto-10-01.jpeg', 'Reloj mujer acero dorado vista principal', TRUE, 1),
-- PROD-11 Reloj Niños Azul (1 variante)
((SELECT id FROM products WHERE slug = 'reloj-ninos-silicona-azul' LIMIT 1), '/assets/images/productos/producto-11-01.jpeg', 'Reloj niños silicona azul vista principal', TRUE, 1),
-- PROD-12 Reloj Cuero Negro (1 variante)
((SELECT id FROM products WHERE slug = 'reloj-cuero-negro-ejecutivo' LIMIT 1), '/assets/images/productos/producto-12-01.jpeg', 'Reloj cuero negro ejecutivo vista principal', TRUE, 1),
-- PROD-13 Reloj Deportivo Verde (1 variante)
((SELECT id FROM products WHERE slug = 'reloj-deportivo-silicona-verde' LIMIT 1), '/assets/images/productos/producto-13-01.jpeg', 'Reloj deportivo verde vista principal', TRUE, 1),
-- PROD-14 Reloj Mujer Plateado (1 variante)
((SELECT id FROM products WHERE slug = 'reloj-mujer-acero-plateado-esfera-blanca' LIMIT 1), '/assets/images/productos/producto-14-01.jpeg', 'Reloj mujer acero plateado vista principal', TRUE, 1);

-- ------------------------------------------------------------
-- KARDEX: inventario inicial de los relojes
-- ------------------------------------------------------------
INSERT INTO `stock_movements` (`product_id`, `type`, `quantity`, `reason`, `reference_type`)
SELECT p.`id`, 'in', p.`stock`, 'Inventario inicial', 'manual'
FROM `products` p
WHERE p.`sku` IN ('REL-01','REL-02','REL-03','REL-04','REL-05','REL-06','REL-07','REL-08','REL-09','REL-10','REL-11','REL-12','REL-13','REL-14')
  AND p.`stock` > 0
  AND NOT EXISTS (SELECT 1 FROM `stock_movements` sm WHERE sm.`product_id` = p.`id`);

-- Nota: las imágenes de producto se cargan desde el panel admin (Cloudinary)
-- o se insertan en `product_images` con las URLs reales de cada producto.
