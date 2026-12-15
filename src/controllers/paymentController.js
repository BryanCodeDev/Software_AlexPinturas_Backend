import { query, queryOne, transaction } from '../config/database.js'
import { validationResult } from 'express-validator'
import { triggerInvoiceGeneration } from './invoiceController.js'

export async function getMercadoPagoConfig(order) {
  const currency = order.currency || 'COP'
  return { currency }
}

export async function createPayment(req, res) {
  const errors = validationResult(req)
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() })
  }

  try {
    const { orderId } = req.body
    const order = await queryOne('SELECT * FROM orders WHERE id = ?', [orderId])

    if (!order) {
      return res.status(404).json({ error: 'Pedido no encontrado' })
    }
    if (order.payment_status === 'approved') {
      return res.status(400).json({ error: 'El pedido ya fue pagado' })
    }

    const amountInCents = Math.round(Number(order.total || 0)) * 100
    const reference = order.order_number

    await query(
      `INSERT INTO payments
        (order_id, payment_id, reference, payment_method_id, payment_type, status, amount, currency, external_reference, signature_checked)
       VALUES (?, ?, ?, 'mercadopago', 'mercadopago', 'pending', ?, ?, ?, ?)
       ON DUPLICATE KEY UPDATE status = 'pending', updated_at = CURRENT_TIMESTAMP`,
      [order.id, reference, reference, order.total, currency, order.order_number, true]
    )

    res.json({
      orderId: order.id,
      currency,
      amountInCents,
      reference,
      redirectUrl: `${process.env.FRONTEND_URL || ''}/checkout/success?orderId=${order.id}`,
      paymentMethod: 'mercadopago',
    })
  } catch (error) {
    console.error('Create payment error:', error)
    res.status(500).json({ error: 'Error al crear el pago' })
  }
}

export async function webhook(req, res) {
  try {
    const body = req.body || {}
    const data = body.data || {}
    const reference = data.reference || data.external_reference || body.reference || null
    const status = String(body.status || data.status || 'pending').toLowerCase()
    const transactionId = data.id || body.payment_id || reference

    if (!reference) {
      return res.status(200).json({ received: true })
    }

    const order = await queryOne(
      'SELECT * FROM orders WHERE order_number = ? OR external_reference = ? LIMIT 1',
      [reference, reference]
    )

    if (!order) {
      return res.status(200).json({ received: true })
    }

    const statusMap = {
      approved: 'approved',
      rejected: 'rejected',
      cancelled: 'cancelled',
      pending: 'pending',
      in_process: 'pending',
      in_mediation: 'pending',
      charged_back: 'refunded',
      refunded: 'refunded',
    }

    const newPaymentStatus = statusMap[status] || 'pending'
    const isApproval = status === 'approved'
    const isFailure = ['rejected', 'cancelled', 'refunded', 'charged_back'].includes(status)

    const prevPaymentStatus = order.payment_status
    const shouldInvoice = isApproval && prevPaymentStatus !== 'approved'
    const shouldRestore =
      isFailure && !['rejected', 'cancelled', 'refunded'].includes(prevPaymentStatus)

    await transaction(async (conn) => {
      await conn.execute(
        `INSERT INTO payments
          (order_id, payment_id, reference, payment_method_id, payment_type, status, status_detail,
           amount, currency, fee, net_amount, payer_email, payer_id, external_reference,
           raw_data, signature_checked, processed_at)
         VALUES (?, ?, ?, 'mercadopago', 'mercadopago', ?, ?, ?, ?, 0, ?, ?, ?, ?, ?, ?, NOW())
         ON DUPLICATE KEY UPDATE
           payment_id = VALUES(payment_id),
           status = VALUES(status),
           status_detail = VALUES(status_detail),
           amount = VALUES(amount),
           fee = VALUES(fee),
           net_amount = VALUES(net_amount),
           raw_data = VALUES(raw_data),
           signature_checked = VALUES(signature_checked),
           processed_at = VALUES(processed_at),
           updated_at = CURRENT_TIMESTAMP`,
        [
          order.id,
          transactionId,
          reference,
          newPaymentStatus,
          status,
          order.total,
          order.currency,
          order.total,
          null,
          null,
          order.order_number,
          JSON.stringify(body),
          true,
        ]
      )

      if (isApproval) {
        await conn.execute(
          `UPDATE orders
           SET payment_status = 'approved',
               status = 'paid',
               payment_id = ?,
               paid_at = NOW(),
               updated_at = CURRENT_TIMESTAMP
           WHERE id = ?`,
          [transactionId, order.id]
        )
        await conn.execute(
          `INSERT INTO order_status_history (order_id, status, previous_status, changed_by, notes)
           VALUES (?, 'paid', ?, NULL, ?)`,
          [order.id, order.status, `Pago aprobado vía Mercado Pago (transacción ${transactionId})`]
        )
      } else if (isFailure) {
        await conn.execute(
          `UPDATE orders
           SET payment_status = ?,
               payment_id = ?,
               updated_at = CURRENT_TIMESTAMP
           WHERE id = ?`,
          [newPaymentStatus, transactionId, order.id]
        )

        if (shouldRestore) {
          const [orderItems] = await conn.execute(
            'SELECT product_id, quantity FROM order_items WHERE order_id = ?',
            [order.id]
          )
          for (const orderItem of orderItems) {
            await conn.execute(
              'UPDATE products SET stock = stock + ? WHERE id = ?',
              [orderItem.quantity, orderItem.product_id]
            )
            await conn.execute(
              `INSERT INTO stock_movements (product_id, type, quantity, reason, reference_type, reference_id, created_by)
               VALUES (?, 'in', ?, ?, 'order', ?, NULL)`,
              [
                orderItem.product_id,
                orderItem.quantity,
                `Restaurado por pago fallido (${status}) pedido #${order.order_number}`,
                order.id,
              ]
            )
          }
        }

        if (status === 'cancelled') {
          await conn.execute(
            `UPDATE orders SET status = 'cancelled', cancelled_at = NOW(), updated_at = CURRENT_TIMESTAMP WHERE id = ?`,
            [order.id]
          )
        }

        await conn.execute(
          `INSERT INTO order_status_history (order_id, status, previous_status, changed_by, notes)
           VALUES (?, ?, ?, NULL, ?)`,
          [
            order.id,
            order.status || 'pending',
            prevPaymentStatus,
            `Pago ${status} vía Mercado Pago (transacción ${transactionId})`,
          ]
        )
      }
    })

    if (shouldInvoice) {
      triggerInvoiceGeneration(order.id).catch((err) => {
        console.error(`Error generando factura para pedido ${order.id}:`, err)
      })
    }

    res.status(200).json({ received: true })
  } catch (error) {
    console.error('Webhook error:', error)
    res.status(500).json({ error: 'Error procesando el webhook' })
  }
}

export async function getPaymentStatus(req, res) {
  try {
    const { id } = req.params
    const payment = await queryOne(
      'SELECT * FROM payments WHERE payment_id = ? OR reference = ? LIMIT 1',
      [id, id]
    )
    if (!payment) {
      return res.status(404).json({ error: 'Pago no encontrado' })
    }
    res.json({ payment })
  } catch (error) {
    console.error('Get payment status error:', error)
    res.status(500).json({ error: 'Error al obtener estado de pago' })
  }
}
