import { query, queryOne, transaction } from '../config/database.js'

async function loadOrderForInvoice(orderId) {
  const order = await queryOne('SELECT * FROM orders WHERE id = ?', [orderId])
  const items = await query(
    `SELECT product_id, product_name, product_sku, quantity, unit_price, discount_price, subtotal
     FROM order_items WHERE order_id = ?`,
    [orderId]
  )
  return { order, items }
}

export async function generateInvoice(orderId, options = {}) {
  const { order, items } = await loadOrderForInvoice(orderId)
  if (!order) {
    const err = new Error('Pedido no encontrado')
    err.code = 'ORDER_NOT_FOUND'
    throw err
  }

  const existing = await queryOne(
    'SELECT id, status FROM invoices WHERE order_id = ? ORDER BY id DESC LIMIT 1',
    [orderId]
  )
  if (existing && existing.status === 'issued') {
    return { skipped: true, invoiceId: existing.id, status: 'issued' }
  }

  const invoiceNumber = options.invoiceNumber || `FAC-${order.order_number}`

  const invoice = await transaction(async (conn) => {
    const [r] = await conn.execute(
      `INSERT INTO invoices
        (order_id, invoice_number, cufe, status, xml_url, pdf_url, error_message, issued_at)
       VALUES (?, ?, NULL, 'issued', NULL, NULL, NULL, NOW())`,
      [orderId, invoiceNumber]
    )

    await conn.execute(
      'UPDATE orders SET invoice_id = ?, updated_at = CURRENT_TIMESTAMP WHERE id = ?',
      [r.insertId, orderId]
    )

    return {
      id: r.insertId,
      status: 'issued',
      invoiceNumber,
      invoiceId: r.insertId,
    }
  })

  return invoice
}

export async function triggerInvoiceGeneration(orderId) {
  try {
    const result = await generateInvoice(orderId)
    if (result.status === 'issued') {
      console.log(`✅ Factura generada (id ${result.id}) para pedido ${orderId}`)
    } else if (result.skipped) {
      console.log(`ℹ️ Pedido ${orderId}: factura ya emitida, se omite`)
    }
    return result
  } catch (e) {
    console.error(`Error generando factura para pedido ${orderId}:`, e)
    return null
  }
}

export async function getInvoice(req, res) {
  try {
    const { orderId } = req.params
    const row = await queryOne(
      `SELECT o.id, o.order_number, o.total, o.currency, o.payment_method, o.payment_status, o.customer_name,
              o.customer_email, o.customer_document_type, o.customer_document_number,
              i.id AS invoice_id, i.invoice_number, i.cufe, i.status AS invoice_status,
              i.xml_url, i.pdf_url, i.error_message, i.issued_at, i.created_at
       FROM orders o
       LEFT JOIN invoices i ON o.invoice_id = i.id
       WHERE o.id = ?`,
      [orderId]
    )
    if (!row) {
      return res.status(404).json({ error: 'Pedido no encontrado' })
    }

    const invoice = row.invoice_id
      ? {
          id: row.invoice_id,
          invoiceNumber: row.invoice_number,
          cufe: row.cufe,
          status: row.invoice_status,
          xmlUrl: row.xml_url,
          pdfUrl: row.pdf_url,
          errorMessage: row.error_message,
          issuedAt: row.issued_at,
          createdAt: row.created_at,
        }
      : null

    res.json({ order: { id: row.id, orderNumber: row.order_number, total: row.total, currency: row.currency }, invoice })
  } catch (error) {
    console.error('Get invoice error:', error)
    res.status(500).json({ error: 'Error al obtener la factura' })
  }
}

export async function retryInvoice(req, res) {
  try {
    const { orderId } = req.params
    const result = await generateInvoice(Number(orderId))
    if (result.status === 'issued') {
      return res.json({ message: 'Factura generada correctamente', invoice: result })
    }
    return res.status(422).json({
      error: 'No se pudo generar la factura',
      detail: result.error_message || 'Respuesta inesperada',
    })
  } catch (error) {
    if (error.code === 'ORDER_NOT_FOUND') {
      return res.status(404).json({ error: error.message })
    }
    console.error('Retry invoice error:', error)
    res.status(500).json({ error: 'Error al reintentar la generación de la factura' })
  }
}

export async function downloadDocument(req, res) {
  try {
    const { orderId, docType } = req.params
    if (!['pdf', 'xml'].includes(docType)) {
      return res.status(400).json({ error: 'Tipo de documento inválido' })
    }

    const invoice = await queryOne(
      `SELECT i.invoice_number, i.pdf_url, i.xml_url
       FROM invoices i
       JOIN orders o ON i.order_id = o.id
       WHERE o.id = ?
       ORDER BY i.id DESC LIMIT 1`,
      [orderId]
    )
    if (!invoice) {
      return res.status(404).json({ error: 'Factura no encontrada' })
    }

    const url = docType === 'pdf' ? invoice.pdf_url : invoice.xml_url
    if (!url) {
      return res.status(404).json({ error: 'No hay URL de documento disponible' })
    }

    res.set('Content-Type', docType === 'pdf' ? 'application/pdf' : 'application/xml')
    res.set('Content-Disposition', `inline; filename="${invoice.invoice_number || 'factura'}.${docType}"`)
    res.redirect(url)
  } catch (error) {
    console.error('Download document error:', error)
    res.status(500).json({ error: 'Error al descargar el documento' })
  }
}
