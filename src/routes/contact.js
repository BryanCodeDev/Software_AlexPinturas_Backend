import { Router } from 'express'
import * as contactController from '../controllers/contactController.js'
import { body } from 'express-validator'

const router = Router()

router.post(
  '/',
  [
    body('name').trim().notEmpty().withMessage('El nombre es requerido'),
    body('email').isEmail().normalizeEmail().withMessage('Email inválido'),
    body('phone').optional().trim(),
    body('subject').trim().notEmpty().withMessage('El asunto es requerido'),
    body('message').trim().notEmpty().withMessage('El mensaje es requerido'),
  ],
  contactController.sendContactMessage
)

export default router
