import 'dotenv/config'
import { query } from '../config/database.js'
import fs from 'fs'
import path from 'path'

const migrations = [
  `CREATE TABLE IF NOT EXISTS roles (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(50) NOT NULL UNIQUE,
    description VARCHAR(255),
    permissions JSON,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS users (
    id INT AUTO_INCREMENT PRIMARY KEY,
    role_id INT NOT NULL DEFAULT 2,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    phone VARCHAR(50),
    address TEXT,
    city VARCHAR(100),
    province VARCHAR(100),
    avatar_url VARCHAR(500),
    is_active BOOLEAN DEFAULT TRUE,
    email_verified BOOLEAN DEFAULT FALSE,
    last_login TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    FOREIGN KEY (role_id) REFERENCES roles(id),
    INDEX idx_email (email),
    INDEX idx_role (role_id),
    INDEX idx_active (is_active)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS categories (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    slug VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    image_url VARCHAR(500),
    parent_id INT NULL,
    seo_title VARCHAR(200),
    seo_description VARCHAR(300),
    is_active BOOLEAN DEFAULT TRUE,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    FOREIGN KEY (parent_id) REFERENCES categories(id) ON DELETE SET NULL,
    INDEX idx_slug (slug),
    INDEX idx_active (is_active),
    INDEX idx_parent (parent_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS brands (
    id INT AUTO_INCREMENT PRIMARY KEY,
    name VARCHAR(100) NOT NULL UNIQUE,
    slug VARCHAR(120) NOT NULL UNIQUE,
    description TEXT,
    logo_url VARCHAR(500),
    website_url VARCHAR(500),
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  // products ya incluye "barcode" para el lector de código de barras del POS
  `CREATE TABLE IF NOT EXISTS products (
    id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT NOT NULL,
    brand_id INT NULL,
    name VARCHAR(255) NOT NULL,
    slug VARCHAR(280) NOT NULL UNIQUE,
    sku VARCHAR(100) NOT NULL UNIQUE,
    barcode VARCHAR(50) NULL,
    short_description TEXT,
    description LONGTEXT,
    specifications JSON,
    features JSON,
    warranty TEXT,
    price DECIMAL(12,2) NOT NULL,
    original_price DECIMAL(12,2) NULL,
    discount_percent INT DEFAULT 0,
    cost_price DECIMAL(12,2) NULL,
    stock INT NOT NULL DEFAULT 0,
    min_stock INT DEFAULT 5,
    weight DECIMAL(8,3) NULL,
    dimensions VARCHAR(100) NULL,
    is_active BOOLEAN DEFAULT TRUE,
    is_featured BOOLEAN DEFAULT FALSE,
    is_new BOOLEAN DEFAULT FALSE,
    is_on_sale BOOLEAN DEFAULT FALSE,
    sale_starts_at TIMESTAMP NULL,
    sale_ends_at TIMESTAMP NULL,
    meta_title VARCHAR(200),
    meta_description VARCHAR(300),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    deleted_at TIMESTAMP NULL,
    FOREIGN KEY (category_id) REFERENCES categories(id),
    FOREIGN KEY (brand_id) REFERENCES brands(id) ON DELETE SET NULL,
    UNIQUE KEY uniq_barcode (barcode),
    INDEX idx_slug (slug),
    INDEX idx_sku (sku),
    INDEX idx_category (category_id),
    INDEX idx_brand (brand_id),
    INDEX idx_active (is_active),
    INDEX idx_featured (is_featured),
    INDEX idx_on_sale (is_on_sale),
    INDEX idx_price (price),
    INDEX idx_created (created_at),
    FULLTEXT idx_search (name, short_description, description)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS product_images (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    url VARCHAR(500) NOT NULL,
    alt_text VARCHAR(255),
    is_main BOOLEAN DEFAULT FALSE,
    sort_order INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_product (product_id),
    INDEX idx_main (product_id, is_main)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS cart_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    session_id VARCHAR(255) NULL,
    product_id INT NOT NULL,
    quantity INT NOT NULL DEFAULT 1,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    INDEX idx_user (user_id),
    INDEX idx_session (session_id),
    INDEX idx_product (product_id),
    UNIQUE KEY unique_user_product (user_id, product_id),
    UNIQUE KEY unique_session_product (session_id, product_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  // cash_registers (control de caja para POS) — se crea antes que orders
  // porque orders.cash_register_id la referencia
  `CREATE TABLE IF NOT EXISTS cash_registers (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    opening_amount DECIMAL(12,2) NOT NULL DEFAULT 0,
    closing_amount DECIMAL(12,2) NULL,
    expected_amount DECIMAL(12,2) NULL,
    difference DECIMAL(12,2) NULL,
    status ENUM('open','closed') NOT NULL DEFAULT 'open',
    opened_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    closed_at TIMESTAMP NULL,
    notes TEXT NULL,
    FOREIGN KEY (user_id) REFERENCES users(id),
    INDEX idx_user (user_id),
    INDEX idx_status (status)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  // invoices se crea SIN el FK a orders (se agrega después con ALTER,
  // porque orders.invoice_id también referencia a invoices → dependencia cruzada)
  `CREATE TABLE IF NOT EXISTS invoices (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    invoice_number VARCHAR(50) NULL,
    cufe VARCHAR(255) NULL,
    status ENUM('pending','issued','error','cancelled') DEFAULT 'pending',
    xml_url VARCHAR(500) NULL,
    pdf_url VARCHAR(500) NULL,
    error_message TEXT NULL,
    issued_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    INDEX idx_invoices_order (order_id),
    INDEX idx_invoices_status (status)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  // orders ya incluye "channel" (online/pos) y "cash_register_id" para
  // vincular una venta física con la sesión de caja que la generó
  `CREATE TABLE IF NOT EXISTS orders (
    id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NULL,
    order_number VARCHAR(50) NOT NULL UNIQUE,
    channel ENUM('online','pos') NOT NULL DEFAULT 'online',
    status ENUM('pending', 'paid', 'preparing', 'shipped', 'delivered', 'cancelled', 'refunded') DEFAULT 'pending',
    payment_status ENUM('pending', 'approved', 'rejected', 'cancelled', 'refunded', 'in_process', 'in_mediation', 'charged_back') DEFAULT 'pending',
    payment_method ENUM('mercadopago', 'whatsapp', 'bank_transfer', 'cash_on_delivery', 'cash', 'card_pos') NOT NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    discount DECIMAL(12,2) DEFAULT 0,
    shipping_cost DECIMAL(12,2) DEFAULT 0,
    total DECIMAL(12,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'COP',
    customer_name VARCHAR(200) NOT NULL,
    customer_email VARCHAR(255) NOT NULL,
    customer_phone VARCHAR(50) NOT NULL,
    customer_document_type ENUM('CC','NIT','CE','PASSPORT') NOT NULL DEFAULT 'CC',
    customer_document_number VARCHAR(20) NOT NULL DEFAULT '',
    address TEXT NOT NULL,
    city VARCHAR(100) NOT NULL,
    province VARCHAR(100) NOT NULL,
    notes TEXT,
    payment_id VARCHAR(100),
    invoice_id INT NULL,
    cash_register_id INT NULL,
    external_reference VARCHAR(100),
    paid_at TIMESTAMP NULL,
    shipped_at TIMESTAMP NULL,
    delivered_at TIMESTAMP NULL,
    cancelled_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE SET NULL,
    FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE SET NULL,
    FOREIGN KEY (cash_register_id) REFERENCES cash_registers(id) ON DELETE SET NULL,
    INDEX idx_user (user_id),
    INDEX idx_order_number (order_number),
    INDEX idx_channel (channel),
    INDEX idx_status (status),
    INDEX idx_payment_status (payment_status),
    INDEX idx_payment_id (payment_id),
    INDEX idx_created (created_at),
    INDEX idx_external_ref (external_reference)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  // Ahora que orders existe, cerramos la dependencia cruzada en invoices
  `ALTER TABLE invoices
    ADD CONSTRAINT fk_invoices_order FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE;`,

  `CREATE TABLE IF NOT EXISTS order_items (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    product_id INT NULL,
    product_name VARCHAR(255) NOT NULL,
    product_sku VARCHAR(100),
    product_slug VARCHAR(280),
    quantity INT NOT NULL,
    unit_price DECIMAL(12,2) NOT NULL,
    discount_price DECIMAL(12,2) NULL,
    subtotal DECIMAL(12,2) NOT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE SET NULL,
    INDEX idx_order (order_id),
    INDEX idx_product (product_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS order_status_history (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    status VARCHAR(50) NOT NULL,
    previous_status VARCHAR(50),
    changed_by INT NULL,
    notes TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    FOREIGN KEY (changed_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_order (order_id),
    INDEX idx_created (created_at)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS payments (
    id INT AUTO_INCREMENT PRIMARY KEY,
    order_id INT NOT NULL,
    payment_id VARCHAR(100) NOT NULL,
    reference VARCHAR(100) NULL,
    payment_method_id VARCHAR(100),
    payment_type VARCHAR(50),
    status VARCHAR(50) NOT NULL,
    status_detail VARCHAR(100),
    amount DECIMAL(12,2) NOT NULL,
    currency VARCHAR(3) DEFAULT 'COP',
    fee DECIMAL(12,2) DEFAULT 0,
    net_amount DECIMAL(12,2),
    payer_email VARCHAR(255),
    payer_id VARCHAR(100),
    external_reference VARCHAR(100),
    raw_data JSON,
    signature_checked BOOLEAN DEFAULT FALSE,
    processed_at TIMESTAMP NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE CASCADE,
    INDEX idx_order (order_id),
    UNIQUE KEY uniq_payment_id (payment_id),
    UNIQUE KEY uniq_reference (reference),
    INDEX idx_status (status),
    INDEX idx_external_ref (external_reference)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS reviews (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    user_id INT NOT NULL,
    order_id INT NULL,
    rating TINYINT NOT NULL CHECK (rating >= 1 AND rating <= 5),
    title VARCHAR(255),
    comment TEXT,
    is_verified BOOLEAN DEFAULT FALSE,
    is_approved BOOLEAN DEFAULT FALSE,
    helpful_count INT DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE,
    FOREIGN KEY (order_id) REFERENCES orders(id) ON DELETE SET NULL,
    INDEX idx_product (product_id),
    INDEX idx_user (user_id),
    INDEX idx_approved (is_approved),
    UNIQUE KEY unique_user_product_order (user_id, product_id, order_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS settings (
    id INT AUTO_INCREMENT PRIMARY KEY,
    \`key\` VARCHAR(100) NOT NULL UNIQUE,
    value JSON,
    description VARCHAR(255),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP ON UPDATE CURRENT_TIMESTAMP
   ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  // city es UNIQUE para que el INSERT IGNORE de abajo no duplique las zonas
  // en cada reinicio del servidor
  `CREATE TABLE IF NOT EXISTS shipping_zones (
    id INT AUTO_INCREMENT PRIMARY KEY,
    city VARCHAR(100) NOT NULL,
    cost DECIMAL(12,2) NOT NULL DEFAULT 0,
    is_active BOOLEAN DEFAULT TRUE,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    UNIQUE KEY uniq_shipping_city (city)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  `CREATE TABLE IF NOT EXISTS stock_movements (
    id INT AUTO_INCREMENT PRIMARY KEY,
    product_id INT NOT NULL,
    type ENUM('in','out','adjustment') NOT NULL,
    quantity INT NOT NULL,
    reason VARCHAR(255) NULL,
    reference_type ENUM('order','manual','purchase') DEFAULT 'manual',
    reference_id INT NULL,
    created_by INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    FOREIGN KEY (product_id) REFERENCES products(id) ON DELETE CASCADE,
    FOREIGN KEY (created_by) REFERENCES users(id) ON DELETE SET NULL,
    INDEX idx_product (product_id)
  ) ENGINE=InnoDB DEFAULT CHARSET=utf8mb4 COLLATE=utf8mb4_unicode_ci;`,

  // ---- Parche de compatibilidad para bases que ya corrieron las
  // migraciones anteriores a esta (antes de POS). CREATE TABLE IF NOT
  // EXISTS no modifica tablas ya existentes, así que estos ALTER agregan
  // lo nuevo (channel, invoice_id, cash_register_id, barcode, cash/card_pos)
  // sin romper nada. Si la tabla ya tiene el cambio, el error es benigno y
  // se salta (ver BENIGN_MIGRATION_CODES). ----

  `ALTER TABLE products ADD COLUMN barcode VARCHAR(50) NULL AFTER sku;`,
  `ALTER TABLE products ADD UNIQUE KEY uniq_barcode (barcode);`,
  `ALTER TABLE orders ADD COLUMN channel ENUM('online','pos') NOT NULL DEFAULT 'online' AFTER order_number;`,

  // FIX: en bases creadas antes de que "orders" incluyera invoice_id,
  // esta columna no existía. El ALTER de cash_register_id la necesitaba
  // (AFTER invoice_id) y fallaba con ER_BAD_FIELD_ERROR, tumbando el server.
  // Se agrega aquí, antes de cash_register_id, con su FK correspondiente.
  `ALTER TABLE orders ADD COLUMN invoice_id INT NULL AFTER payment_id;`,
  `ALTER TABLE orders ADD CONSTRAINT fk_orders_invoice FOREIGN KEY (invoice_id) REFERENCES invoices(id) ON DELETE SET NULL;`,

  `ALTER TABLE orders ADD COLUMN cash_register_id INT NULL AFTER invoice_id;`,
  `ALTER TABLE orders MODIFY COLUMN payment_method ENUM('mercadopago', 'whatsapp', 'bank_transfer', 'cash_on_delivery', 'cash', 'card_pos') NOT NULL;`,
  `ALTER TABLE orders ADD CONSTRAINT fk_orders_cash_register FOREIGN KEY (cash_register_id) REFERENCES cash_registers(id) ON DELETE SET NULL;`,
  `ALTER TABLE orders ADD INDEX idx_channel (channel);`,

  // Bases que ya existían con shipping_zones sin UNIQUE: se eliminan los
  // duplicados (queda el de menor id) y luego se agrega la clave única.
  // Si la clave ya existe, el error es benigno (ER_DUP_KEYNAME).
  `DELETE z1 FROM shipping_zones z1
    JOIN shipping_zones z2 ON z1.city = z2.city AND z1.id > z2.id;`,
  `ALTER TABLE shipping_zones ADD UNIQUE KEY uniq_shipping_city (city);`,

  // ---- Seed mínimo embebido en la migración (roles, marcas, categorías, zonas, settings) ----
  // El resto de productos/usuario admin se maneja desde seed.sql (runSeed) para
  // no mezclar datos de catálogo dentro de la migración de esquema.

  `INSERT IGNORE INTO roles (id, name, description, permissions) VALUES
  (1, 'admin', 'Administrador completo', '{"all": true}'),
  (2, 'user', 'Usuario registrado', '{"orders": ["read", "create"], "profile": ["read", "update"], "cart": ["read", "create", "update", "delete"]}'),
  (3, 'guest', 'Usuario invitado', '{"cart": ["read", "create", "update", "delete"]}'),
  (4, 'cashier', 'Cajero de punto de venta', '{"pos": ["read", "create"], "cash_registers": ["read", "create", "update"]}');`,

  // ---- Marcas (se resuelven por slug, no por id) ----
  `INSERT INTO brands (name, slug, description, is_active) VALUES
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
ON DUPLICATE KEY UPDATE description = VALUES(description), is_active = TRUE;`,

  `INSERT IGNORE INTO shipping_zones (city, cost) VALUES
  ('Mosquera', 0),
  ('Madrid', 5000),
  ('Funza', 5000);`,

  `INSERT IGNORE INTO settings (\`key\`, value, description) VALUES
  ('site_name', '"ALEX Pinturas &amp; Asociados S.A.S."', 'Nombre del sitio'),
  ('site_url', '"https://alexpinturas.com"', 'URL del sitio'),
  ('whatsapp_number', '"573133245600"', 'Número de WhatsApp para pedidos'),
  ('free_shipping_threshold', '100000', 'Monto mínimo para envío gratis'),
  ('default_currency', '"COP"', 'Moneda por defecto'),
  ('site_currency', '"COP"', 'Moneda del sitio (alias de default_currency)'),
  ('tax_rate', '0.19', 'Tasa de IVA en Colombia (19%)'),
  ('pos_enabled', 'true', 'Habilitar módulo de punto de venta (tienda física)'),
  ('maintenance_mode', 'false', 'Modo mantenimiento');`,

  // ---- Catálogo de categorías de ALEX PINTURAS ----
  // Fuente de verdad: las categorías reales de alexpinturas.com,
  // agrupadas en PARTES / EQUIPOS / Accesorios (+ Últimas Unidades).
  // Todo se resuelve por slug (los ids dependen del AUTO_INCREMENT de cada
  // base) y es idempotente: se puede ejecutar en cada arranque.
  //
  // 1) Upsert de todas las categorías (también reactiva las que se hubieran
  //    dado de baja antes, p. ej. "computadores" de la plantilla anterior).
  `INSERT INTO categories (name, slug, description, is_active, sort_order) VALUES
  ('PARTES', 'partes', 'Componentes internos y externos para armar, mejorar y mantener tu equipo', TRUE, 1),
  ('EQUIPOS', 'equipos', 'Computadores completos y monitores', TRUE, 2),
  ('Accesorios', 'accesorios', 'Periféricos y accesorios para tu equipo de cómputo', TRUE, 3),
  ('Últimas Unidades', 'ultimas-unidades', 'Productos con pocas unidades disponibles', TRUE, 4)
ON DUPLICATE KEY UPDATE
  name = VALUES(name),
  description = VALUES(description),
  is_active = IF(deleted_at IS NOT NULL, TRUE, is_active),
  deleted_at = NULL,
  sort_order = VALUES(sort_order);`,

  `UPDATE categories SET parent_id = NULL
WHERE deleted_at IS NULL AND slug IN ('partes', 'equipos', 'accesorios', 'ultimas-unidades');`,

  // 3) Los productos de categorías antiguas se reasignan a su equivalente
  //    actual para no dejarlos huérfanos (products.category_id es NOT NULL y
  //    la API pública filtra por deleted_at IS NULL).
  `UPDATE products p
    JOIN categories oc ON oc.id = p.category_id
    JOIN (
      SELECT 'procesadores' AS old_slug, 'procesador' AS new_slug
      UNION ALL SELECT 'refrigeraciones', 'refrigeracion-disipador'
      UNION ALL SELECT 'discos-hdd-ssd', 'discos-duros'
      UNION ALL SELECT 'memorias', 'memoria-ram'
      UNION ALL SELECT 'fuentes', 'fuente'
      UNION ALL SELECT 'portatiles', 'computadores'
      UNION ALL SELECT 'pcs', 'computadores'
      UNION ALL SELECT 'todo-en-uno', 'computadores'
      UNION ALL SELECT 'televisores', 'equipos'
      UNION ALL SELECT 'diademas', 'accesorios'
      UNION ALL SELECT 'combo-teclado', 'combos'
      UNION ALL SELECT 'audio', 'accesorios'
      UNION ALL SELECT 'smartphones', 'accesorios'
      UNION ALL SELECT 'gaming', 'accesorios'
      UNION ALL SELECT 'smartwatch', 'accesorios'
      UNION ALL SELECT 'cargadores', 'accesorios'
      UNION ALL SELECT 'perifericos', 'accesorios'
      UNION ALL SELECT 'gadgets', 'accesorios'
    ) m ON m.old_slug = oc.slug
    JOIN categories nc ON nc.slug = m.new_slug AND nc.deleted_at IS NULL
    SET p.category_id = nc.id
    WHERE p.deleted_at IS NULL;`,

  // 4) Baja lógica de las categorías que ya no existen en el catálogo
  //    (las de la versión anterior de SYM y las heredadas de la plantilla
  //    "techstore"). "computadores" ya NO está aquí: ahora es una categoría real.
  `UPDATE categories SET
    is_active = FALSE,
    deleted_at = CURRENT_TIMESTAMP
   WHERE deleted_at IS NULL
     AND slug IN ('procesadores','refrigeraciones','discos-hdd-ssd','memorias','fuentes','portatiles','pcs','todo-en-uno','televisores','diademas','combo-teclado','audio','smartphones','gaming','smartwatch','cargadores','perifericos','gadgets');`,
]

function splitSqlStatements(sql) {
  return sql
    .split(/;\s*(?:\r?\n|$)/)
    .map((statement) =>
      statement
        .replace(/^--.*$/gm, '')
        .trim()
    )
    .filter((statement) => {
      if (!statement) return false
      const upper = statement.toUpperCase()
      if (upper.startsWith('CREATE DATABASE')) return false
      if (upper.startsWith('USE ')) return false
      return true
    })
}

const BENIGN_MIGRATION_CODES = new Set([
  'ER_TABLE_EXISTS_ERROR',
  'ER_DUP_KEYNAME',
  'ER_DUP_ENTRY',
  'ER_FK_DUP_NAME',
  'ER_DUP_FIELDNAME',
])

export async function runMigrations() {
  console.log('🔄 Running migrations...')
  for (let i = 0; i < migrations.length; i++) {
    try {
      await query(migrations[i], undefined, {
        silentCodes: [...BENIGN_MIGRATION_CODES],
      })
      console.log(`✅ Migration ${i + 1} completed`)
    } catch (error) {
      if (BENIGN_MIGRATION_CODES.has(error.code)) {
        console.log(`~ Migration ${i + 1} skipped (ya existía: ${error.code})`)
        continue
      }
      console.error(`❌ Migration ${i + 1} failed:`, error.message)
      throw error
    }
  }
  console.log('✅ All migrations completed')
}

export async function runSeed() {
  console.log('🌱 Running seed...')

  const seedPath = path.resolve(process.cwd(), 'seed.sql')

  if (!fs.existsSync(seedPath)) {
    console.log('⚠️  seed.sql not found, skipping seed')
    return 0
  }

  const raw = fs.readFileSync(seedPath, 'utf8')
  const statements = splitSqlStatements(raw)

  console.log(`🌱 seed.sql: ${statements.length} statements found`)

  const { createConnection } = await import('mysql2/promise')
  const conn = await createConnection({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    charset: 'utf8mb4',
    multipleStatements: true,
    allowPublicKeyRetrieval: true,
  })

  try {
    let applied = 0

    for (const statement of statements) {
      const head = statement.slice(0, 100).replace(/\s+/g, ' ')

      try {
        await conn.query(statement)
        applied += 1
        console.log(`  ✓ ${head}${statement.length > 100 ? '...' : ''}`)
      } catch (error) {
        const benign =
          error.code === 'ER_TABLE_EXISTS_ERROR' ||
          error.code === 'ER_DUP_KEYNAME' ||
          error.code === 'ER_DUP_ENTRY' ||
          error.code === 'ER_FK_DUP_NAME' ||
          error.code === 'ER_ROW_IS_REFERENCED_2' ||
          error.code === 'ER_NO_REFERENCED_ROW_2'

        if (benign) {
          applied += 1
          console.log(`  ~ ${head} (skipped: ${error.code})`)
          continue
        }

        console.error(`  ✗ ${head} → ${error.code || error.message}`)
        throw error
      }
    }

    console.log(`🌱 Seed completed: ${applied} statements applied`)
    return applied
  } finally {
    await conn.end()
  }
}

function parseArgs() {
  const args = process.argv.slice(2).map((a) => a.toLowerCase())
  return {
    reset: args.includes('reset') || args.includes('--reset'),
    seed: args.includes('seed') || args.includes('--seed'),
  }
}

async function dropAllTables() {
  console.log(`🗑️  Eliminando base de datos ${process.env.DB_NAME}...`)
  const { createConnection } = await import('mysql2/promise')
  const rootConn = await createConnection({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    multipleStatements: true,
    allowPublicKeyRetrieval: true,
  })
  try {
    await rootConn.query(
      `CREATE DATABASE IF NOT EXISTS \`${process.env.DB_NAME.replace(/`/g, '``')}\` CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci`
    )
    console.log(`Base de datos ${process.env.DB_NAME} lista.`)
  } finally {
    await rootConn.end().catch(() => {})
  }

  const conn = await createConnection({
    host: process.env.DB_HOST,
    port: Number(process.env.DB_PORT || 3306),
    user: process.env.DB_USER,
    password: process.env.DB_PASSWORD,
    database: process.env.DB_NAME,
    multipleStatements: true,
    allowPublicKeyRetrieval: true,
  })
  try {
    await conn.query('SET FOREIGN_KEY_CHECKS = 0')
    const [tables] = await conn.query(
      "SELECT table_name AS table_name FROM information_schema.tables WHERE table_schema = ? AND table_type = 'BASE TABLE'",
      [process.env.DB_NAME]
    )
    for (const { table_name } of tables) {
      await conn.query(`DROP TABLE IF EXISTS \`${table_name}\``)
    }
    await conn.query('SET FOREIGN_KEY_CHECKS = 1')
    console.log(`Base de datos ${process.env.DB_NAME} eliminada. Recreando...`)
    console.log(`Esquema aplicado.`)
  } finally {
    await conn.end().catch(() => {})
  }
}

async function main() {
  try {
    const { reset, seed } = parseArgs()

    console.log(`[migrate] Arrancando. DB_HOST=${process.env.DB_HOST} DB_PORT=${process.env.DB_PORT} DB_USER=${process.env.DB_USER} DB_NAME=${process.env.DB_NAME} NODE_ENV=${process.env.NODE_ENV}`)

    if (reset) {
      await dropAllTables()
    }

    console.log(`🔄 Aplicando migraciones de esquema...`)
    await runMigrations()

    if (seed) {
      console.log(`🌱 Aplicando seed.sql...`)
      await runSeed()
      console.log(`Seed aplicado correctamente.`)
    } else {
      console.log('💡 Pasa --seed para ejecutar también seed.sql (productos, usuario admin, etc.)')
    }

    console.log(`Base de datos restablecida.`)
    process.exit(0)
  } catch (error) {
    console.error(`❌ Migración falló:`, error.message)
    process.exit(1)
  }
}

const selfPath = path.normalize(new URL(import.meta.url).pathname).replace(/^[/\\]+/, '')
const argPath = path.normalize(path.resolve(process.argv[1])).replace(/^[/\\]+/, '')
if (selfPath.toLowerCase() === argPath.toLowerCase()) {
  main()
}

export { migrations, dropAllTables, parseArgs }