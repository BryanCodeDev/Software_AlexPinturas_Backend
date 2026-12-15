import { query } from '../config/database.js'
import { validationResult } from 'express-validator'
import { sendEmail, contactNotificationHtml } from '../utils/email.js'

export async function sendContactMessage(req, res) {
  const errors = validationResult(req)
  if (!errors.isEmpty()) {
    return res.status(400).json({ errors: errors.array() })
  }

  try {
    const { name, email, phone, subject, message } = req.body

    // Enviar email de notificación al admin
    const emailResult = await sendEmail({
      to: process.env.RESEND_ADMIN_EMAIL || process.env.ADMIN_EMAIL || 'admin@alexpinturas.com',
      subject: `Nuevo mensaje de contacto: ${subject}`,
      html: contactNotificationHtml({ name, email, phone, subject, message }),
      text: `Nuevo mensaje de contacto de ${name} (${email}) - Asunto: ${subject}\n\n${message}`,
    })

    // Guardar el mensaje en la BD si existe la tabla contact_messages
    try {
      await query(
        `INSERT INTO contact_messages (name, email, phone, subject, message, created_at)
         VALUES (?, ?, ?, ?, ?, NOW())`,
        [name, email, phone || null, subject, message]
      )
    } catch (dbError) {
      // La tabla puede no existir aún, no es crítico
      console.debug('Tabla contact_messages no disponible:', dbError.message)
    }

    res.json({
      success: true,
      message: 'Mensaje enviado correctamente. Te responderemos a la brevedad.',
      emailSent: emailResult.success,
    })
  } catch (error) {
    console.error('Contact form error:', error)
    res.status(500).json({ error: 'Error al enviar el mensaje. Intenta nuevamente.' })
  }
}
