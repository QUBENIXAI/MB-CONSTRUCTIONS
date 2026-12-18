import { z } from 'zod';
import {
  ExpenseCategory,
  MediaKind,
  PayMode,
  PlaceType,
  ProjectType,
  UserRole,
} from './enums.js';

export const uuidSchema = z.string().uuid();
export const phoneE164Schema = z.string().regex(/^\+91[6-9]\d{9}$/, 'Must be a valid Indian +91 mobile number');
export const businessDateSchema = z.string().regex(/^\d{4}-\d{2}-\d{2}$/, 'Must be YYYY-MM-DD (IST)');

export const otpRequestSchema = z.object({
  phone: phoneE164Schema,
});

export const otpVerifySchema = z.object({
  phone: phoneE164Schema,
  code: z.string().regex(/^\d{6}$/, '6-digit OTP required'),
  deviceId: z.string().min(4).max(128),
  deviceModel: z.string().max(128).optional(),
  appVersion: z.string().max(32).optional(),
  fcmToken: z.string().max(512).optional(),
});

export const webLoginSchema = z.object({
  email: z.string().email(),
  password: z.string().min(8),
});

export const mfaVerifySchema = z.object({
  mfaToken: z.string().min(10),
  totp: z.string().regex(/^\d{6}$/, '6-digit authenticator code required'),
});

export const createPlaceSchema = z.object({
  id: uuidSchema.optional(),
  code: z.string().min(2).max(40),
  name: z.string().min(2).max(120),
  type: z.nativeEnum(PlaceType),
  districtId: uuidSchema,
  block: z.string().max(80).optional(),
  village: z.string().max(80).optional(),
  lat: z.number().min(-90).max(90),
  lng: z.number().min(-180).max(180),
  geofenceM: z.number().int().min(50).max(2000).default(200),
  address: z.string().max(255).optional(),
});

export const createProjectSchema = z.object({
  id: uuidSchema.optional(),
  placeId: uuidSchema,
  code: z.string().min(2).max(40),
  projectType: z.nativeEnum(ProjectType),
  operatorId: uuidSchema,
  towerTypeId: uuidSchema.optional(),
  operatorRef: z.string().max(80).optional(),
  contractValuePaise: z.number().int().nonnegative().default(0),
  plannedDays: z.number().int().min(1).max(365).default(25),
});

export const mediaUploadUrlSchema = z.object({
  id: uuidSchema,
  kind: z.nativeEnum(MediaKind),
  mime: z.enum(['image/jpeg', 'image/png', 'application/pdf']),
  bytes: z.number().int().positive().max(10 * 1024 * 1024),
});

export const mediaCompleteSchema = z.object({
  sha256: z.string().length(64),
  lat: z.number().min(-90).max(90).optional(),
  lng: z.number().min(-180).max(180).optional(),
  accuracyM: z.number().nonnegative().optional(),
  capturedAt: z.string().datetime(),
  isMock: z.boolean().default(false),
  placeId: uuidSchema.optional(),
});

export const createExpenseSchema = z.object({
  id: uuidSchema,
  placeId: uuidSchema,
  expenseDate: businessDateSchema,
  estimateLineId: uuidSchema.optional(),
  unplannedReason: z.string().min(3).max(255).optional(),
  category: z.nativeEnum(ExpenseCategory),
  description: z.string().min(2).max(255),
  qty: z.number().positive().optional(),
  uom: z.string().max(32).optional(),
  ratePaise: z.number().int().nonnegative().optional(),
  amountPaise: z.number().int().positive(),
  payeeName: z.string().min(2).max(120),
  vendorId: uuidSchema.optional(),
  billMediaId: uuidSchema.optional(),
  noBillReason: z.string().min(3).max(255).optional(),
  materialMediaIds: z.array(uuidSchema).optional(),
});

export const createAdvanceSchema = z.object({
  supervisorId: uuidSchema,
  estimateIds: z.array(uuidSchema).min(1),
  amountPaise: z.number().int().positive(),
  mode: z.nativeEnum(PayMode),
  reference: z.string().max(120).optional(),
  paidOn: businessDateSchema,
});

export const createUserSchema = z.object({
  name: z.string().min(2).max(120),
  phone: phoneE164Schema.optional(),
  email: z.string().email().optional(),
  role: z.nativeEnum(UserRole),
  language: z.enum(['or', 'hi', 'en']).default('or'),
  placeIds: z.array(uuidSchema).optional(),
});
