import { Resend } from 'resend'

const resend = new Resend(process.env.RESEND_API_KEY)

const FROM_EMAIL = process.env.RESEND_FROM_EMAIL || 'onboarding@resend.dev'
const ADMIN_EMAIL = process.env.RESEND_ADMIN_EMAIL || process.env.ADMIN_EMAIL || 'admin@alexpinturas.com'
const FRONTEND_URL = process.env.FRONTEND_URL || 'http://localhost:5173'

/**
 * Envía un email usando Resend. Si no hay RESEND_API_KEY configurada,
 * solo lo loguea y no falla (permite desarrollar sin email real).
 */
export async function sendEmail({ to, subject, html, text }) {
  if (!process.env.RESEND_API_KEY) {
    console.log(`[EMAIL] (modo desarrollo, sin RESEND_API_KEY) Enviaría a ${to}: ${subject}`)
    return { success: true, skipped: true }
  }

  try {
    const result = await resend.emails.send({
      from: `ALEX Pinturas <${FROM_EMAIL}>`,
      to: Array.isArray(to) ? to : [to],
      subject,
      html,
      text,
    })
    console.log(`[EMAIL] Enviado a ${to}: ${subject} (id: ${result.data?.id})`)
    return { success: true, data: result.data }
  } catch (error) {
    console.error('[EMAIL] Error enviando a', to, ':', error.message)
    return { success: false, error: error.message }
  }
}

/**
 * Plantilla de email: confirmación de pedido al cliente
 */
export function orderConfirmationHtml(order, items) {
  const itemsHtml = items.map(
    (item) => `
    <tr>
      <td style="padding: 8px; border-bottom: 1px solid #eee;">
        <img src="${item.main_image || 'https://via.placeholder.com/50'}" alt="${item.product_name}" style="width: 50px; height: 50px; object-fit: cover; border-radius: 4px;" />
      </td>
      <td style="padding: 8px; border-bottom: 1px solid #eee;">${item.product_name}</td>
      <td style="padding: 8px; border-bottom: 1px solid #eee; text-align: center;">${item.quantity}</td>
      <td style="padding: 8px; border-bottom: 1px solid #eee; text-align: right;">$${Number(item.unit_price).toLocaleString('es-CO')}</td>
      <td style="padding: 8px; border-bottom: 1px solid #eee; text-align: right;">$${Number(item.subtotal).toLocaleString('es-CO')}</td>
    </tr>
  `
  ).join('')

  return `
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="utf-8" />
      <title>Confirmación de pedido - ALEX Pinturas</title>
      <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; line-height: 1.6; color: #1a1a1a; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: #171717; color: white; padding: 24px; text-align: center; border-radius: 8px 8px 0 0; }
        .header h1 { margin: 0; font-size: 24px; }
        .content { background: #ffffff; padding: 24px; border: 1px solid #e5e2d9; }
        .order-info { background: #f8f9fa; padding: 16px; border-radius: 8px; margin-bottom: 20px; }
        .order-info p { margin: 4px 0; font-size: 14px; }
        .order-info .label { font-weight: 600; color: #666; }
        table { width: 100%; border-collapse: collapse; margin-bottom: 20px; }
        th { text-align: left; padding: 12px; background: #171717; color: white; font-size: 14px; }
        .total-row { font-weight: bold; font-size: 18px; color: #171717; padding-top: 16px; border-top: 2px solid #171717; text-align: right; }
        .footer { background: #171717; color: white; padding: 20px; text-align: center; border-radius: 0 0 8px 8px; font-size: 12px; }
        .footer a { color: #ffc400; text-decoration: none; }
        .btn { display: inline-block; background: #ffc400; color: #171717; padding: 12px 24px; text-decoration: none; border-radius: 6px; font-weight: 600; margin-top: 16px; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h1>ALEX Pinturas &amp; Asociados S.A.S.</h1>
          <p>Pinturas y Ferretería - Facatativá, Cundinamarca</p>
        </div>
        <div class="content">
          <h2>¡Gracias por tu compra!</h2>
          <p>Hola <strong>${order.customer_name}</strong>, hemos recibido tu pedido <strong>#${order.order_number}</strong>. Está siendo procesado y te avisaremos por email cuando el pago se confirme.</p>

          <div class="order-info">
            <p><span class="label">Número de pedido:</strong> #${order.order_number}</p>
            <p><span class="label">Fecha:</strong> ${new Date(order.created_at).toLocaleDateString('es-CO')}</p>
            <p><span class="label">Total:</strong> $${Number(order.total).toLocaleString('es-CO')}</p>
            <p><span class="label">Estado:</strong> ${order.status.charAt(0).toUpperCase() + order.status.slice(1)}</p>
          </div>

          <table>
            <thead>
              <tr>
                <th>Producto</th>
                <th>Cantidad</th>
                <th>Precio Unitario</th>
                <th>Subtotal</th>
              </tr>
            </thead>
            <tbody>
              ${itemsHtml}
            </tbody>
          </table>

          <div class="total-row">Total: $${Number(order.total).toLocaleString('es-CO')}</div>

          <p>Puedes consultar el estado de tu pedido en cualquier momento desde <a href="${FRONTEND_URL}/cuenta/pedido/${order.order_number}">Mi cuenta</a> o usando el número de pedido.</p>
          ${order.payment_method === 'mercadopago' ? `<p>Si elegiste Mercado Pago, serás redirigido para completar el pago. Tu pedido quedará reservado hasta que el pago se procese.</p>` : ''}
        </div>
        <div class="footer">
          <p>ALEX Pinturas &amp; Asociados S.A.S. - Venta y distribución de pinturas y ferretería</p>
          <p>Facatativá, Cundinamarca, Colombia | WhatsApp: +57 305 8136741</p>
          <p><a href="${FRONTEND_URL}">Visitar nuestra tienda</a></p>
        </div>
      </div>
    </body>
    </html>
  `
}

/**
 * Plantilla de email: notificación de contacto al admin
 */
export function contactNotificationHtml(contact) {
  return `
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="utf-8" />
      <title>Nuevo mensaje de contacto - ALEX Pinturas</title>
      <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; line-height: 1.6; color: #1a1a1a; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: #171717; color: white; padding: 24px; text-align: center; border-radius: 8px 8px 0 0; }
        .header h1 { margin: 0; font-size: 24px; }
        .content { background: #ffffff; padding: 24px; border: 1px solid #e5e2d9; }
        .contact-info { background: #f8f9fa; padding: 16px; border-radius: 8px; margin-bottom: 20px; }
        .contact-info p { margin: 4px 0; font-size: 14px; }
        .contact-info .label { font-weight: 600; color: #666; }
        .message { background: #fff; border: 1px solid #e5e2d9; border-radius: 8px; padding: 16px; white-space: pre-wrap; }
        .footer { background: #171717; color: white; padding: 20px; text-align: center; border-radius: 0 0 8px 8px; font-size: 12px; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h1>Nuevo mensaje de contacto</h1>
          <p>ALEX Pinturas &amp; Asociados S.A.S.</p>
        </div>
        <div class="content">
          <h2>Tienes un nuevo mensaje desde el formulario de contacto</h2>

          <div class="contact-info">
            <p><span class="label">Nombre:</strong> ${contact.name}</p>
            <p><span class="label">Email:</strong> ${contact.email}</p>
            <p><span class="label">Teléfono:</strong> ${contact.phone || 'No proporcionado'}</p>
            <p><span class="label">Asunto:</strong> ${contact.subject}</p>
            <p><span class="label">Fecha:</strong> ${new Date().toLocaleString('es-CO')}</p>
          </div>

          <div class="message">${contact.message}</div>
        </div>
        <div class="footer">
          <p>ALEX Pinturas &amp; Asociados S.A.S. - Sistema de contacto</p>
        </div>
      </div>
    </body>
    </html>
  `
}

/**
 * Plantilla de email: actualización de estado de pedido al cliente
 */
export function orderStatusUpdateHtml(order, newStatus) {
  const statusLabels = {
    pending: 'Pendiente',
    paid: 'Pagado',
    preparing: 'En preparación',
    shipped: 'Enviado',
    delivered: 'Entregado',
    cancelled: 'Cancelado',
    refunded: 'Reembolsado',
  }

  return `
    <!DOCTYPE html>
    <html>
    <head>
      <meta charset="utf-8" />
      <title>Actualización de pedido #${order.order_number} - ALEX Pinturas</title>
      <style>
        body { font-family: -apple-system, BlinkMacSystemFont, 'Segoe UI', Roboto, sans-serif; line-height: 1.6; color: #1a1a1a; margin: 0; padding: 0; }
        .container { max-width: 600px; margin: 0 auto; padding: 20px; }
        .header { background: #171717; color: white; padding: 24px; text-align: center; border-radius: 8px 8px 0 0; }
        .header h1 { margin: 0; font-size: 24px; }
        .content { background: #ffffff; padding: 24px; border: 1px solid #e5e2d9; }
        .status-badge { display: inline-block; padding: 6px 12px; border-radius: 20px; font-size: 12px; font-weight: 600; text-transform: uppercase; }
        .footer { background: #171717; color: white; padding: 20px; text-align: center; border-radius: 0 0 8px 8px; font-size: 12px; }
      </style>
    </head>
    <body>
      <div class="container">
        <div class="header">
          <h1>Actualización de tu pedido</h1>
          <p>ALEX Pinturas &amp; Asociados S.A.S.</p>
        </div>
        <div class="content">
          <h2>Tu pedido <strong>#${order.order_number}</strong> ha sido actualizado</h2>
          <p>Hola <strong>${order.customer_name}</strong>, el estado de tu pedido ha cambiado a:</p>
          <div style="text-align: center; margin: 20px 0;">
            <span class="status-badge" style="background: #ffc400; color: #171717;">${statusLabels[newStatus] || newStatus}</span>
          </div>
          <p>Puedes consultar el detalle completo desde <a href="${FRONTEND_URL}/cuenta/pedido/${order.order_number}">Mi cuenta</a>.</p>
        </div>
        <div class="footer">
          <p>ALEX Pinturas &amp; Asociados S.A.S. - Venta y distribución de pinturas y ferretería</p>
          <p>Facatativá, Cundinamarca, Colombia | WhatsApp: +57 305 8136741</p>
        </div>
      </div>
    </body>
    </html>
  `
}