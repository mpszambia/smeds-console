import { z } from 'zod';

/** Zambian mobile number: 260 followed by 9 digits (spaces, + and dashes allowed). */
export const zambianPhone = z
  .string()
  .transform((v) => v.replace(/\D/g, ''))
  .refine((v) => /^260\d{9}$/.test(v), 'Enter a Zambian number, for example +260 97 123 4567');

/** NRC as printed: 123456/78/1 */
export const nrc = z.string().regex(/^\d{6}\/\d{2}\/\d$/, 'Enter the NRC as 123456/78/1');

export const email = z.string().email('Enter a valid email address');
