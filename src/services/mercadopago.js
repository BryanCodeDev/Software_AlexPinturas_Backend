import { MercadoPagoConfig, Preference, Payment } from 'mercadopago'

let mercadopagoClient = null

function getClient() {
  if (!mercadopagoClient) {
    const accessToken = process.env.MP_ACCESS_TOKEN
    if (!accessToken) {
      throw new Error('MP_ACCESS_TOKEN no configurado')
    }
    mercadopagoClient = new MercadoPagoConfig({
      accessToken,
      options: { timeout: 5000, idempotencyKeyHeader: 'X-Idempotency-Key' },
    })
  }
  return mercadopagoClient
}

/**
 * Crea una preferencia de pago en Mercado Pago.
 * Devuelve { preferenceId, initPoint, sandboxInitPoint }
 */
export async function createMercadoPagoPreference({ orderId, amount, title, description, payer, backUrls, externalReference }) {
  const client = getClient()
  const preference = new Preference(client)

  const preferenceData = {
    items: [
      {
        id: String(orderId),
        title: title || `Pedido #${externalReference || orderId} - ALEX Pinturas`,
        description: description || 'Compra en ALEX Pinturas & Asociados S.A.S.',
        category_id: 'pinturas_ferreteria',
        quantity: 1,
        currency_id: 'COP',
        unit_price: Math.round(Number(amount) * 100) / 100,
      },
    ],
    payer: {
      name: payer?.name || 'Cliente',
      surname: payer?.surname || '',
      email: payer?.email || '',
      phone: payer?.phone ? { number: String(payer.phone.number || payer.phone) } : undefined,
      address: payer?.address ? {
        zip_code: payer.address.zip_code || '',
        street_name: payer.address.street_name || '',
        street_number: payer.address.street_number || '',
      } : undefined,
    },
    back_urls: {
      success: backUrls?.success || `${process.env.FRONTEND_URL}/checkout/success`,
      failure: backUrls?.failure || `${process.env.FRONTEND_URL}/checkout/failure`,
      pending: backUrls?.pending || `${process.env.FRONTEND_URL}/checkout/pending`,
    },
    auto_return: 'approved',
    external_reference: String(externalReference || orderId),
    notification_url: `${process.env.BACKEND_URL || process.env.FRONTEND_URL || 'http://localhost:3001'}/api/payments/webhook`,
    statement_descriptor: 'ALEXPINTURAS',
  }

  const result = await preference.create({ body: preferenceData })

  return {
    preferenceId: result.id,
    initPoint: result.init_point,
    sandboxInitPoint: result.sandbox_init_point,
  }
}

/**
 * Obtiene el estado de un pago de Mercado Pago por su ID
 */
export async function getMercadoPagoPayment(paymentId) {
  const client = getClient()
  const payment = new Payment(client)
  return await payment.get({ id: paymentId })
}

/**
 * Busca pagos de Mercado Pago por referencia externa (order_number)
 */
export async function searchMercadoPagoPayments({ externalReference }) {
  const client = getClient()
  const payment = new Payment(client)
  return await payment.search({ filters: { external_reference: String(externalReference) } })
}

export { MercadoPagoConfig }