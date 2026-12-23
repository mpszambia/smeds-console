import dayjs from 'dayjs';

/** K12,500.00 (kwacha) — or 12,500.00 when the column header already carries the currency. */
export function formatMoney(amount: number | null | undefined, withCurrency = true): string {
  if (amount === null || amount === undefined || Number.isNaN(amount)) return '–';
  const text = amount.toLocaleString('en-GB', { minimumFractionDigits: 2, maximumFractionDigits: 2 });
  return withCurrency ? `K${text}` : text;
}

/** For figure tiles: K2.15 bn, K12.4 m, K184,250.50 (full amount below a million). */
export function formatMoneyShort(amount: number | null | undefined): string {
  if (amount === null || amount === undefined || Number.isNaN(amount)) return '–';
  const a = Math.abs(amount);
  if (a >= 1e9) return `K${(amount / 1e9).toLocaleString('en-GB', { maximumFractionDigits: 2 })} bn`;
  if (a >= 1e6) return `K${(amount / 1e6).toLocaleString('en-GB', { maximumFractionDigits: 1 })} m`;
  return formatMoney(amount);
}

/** 19 Dec 2026 */
export function formatDate(value: string | number | Date | null | undefined): string {
  return value ? dayjs(value).format('D MMM YYYY') : '–';
}

/** 19 Dec 2026, 14:05 */
export function formatDateTime(value: string | number | Date | null | undefined): string {
  return value ? dayjs(value).format('D MMM YYYY, HH:mm') : '–';
}

/** 23 Dec 2026, 21:32:07 — for times where the seconds matter, such as a terminal's last sync. */
export function formatDateTimeSeconds(value: string | number | Date | null | undefined): string {
  return value ? dayjs(value).format('D MMM YYYY, HH:mm:ss') : '–';
}

/** 1,250 MT / 40 bags — quantities always carry their unit. */
export function formatQuantity(value: number | null | undefined, unit: string): string {
  if (value === null || value === undefined) return '–';
  return `${value.toLocaleString('en-GB')} ${unit}`;
}

/** A stored code as words: "PAYMENT_INITIATED" → "Payment initiated". */
export function humanize(code: string | null | undefined): string {
  if (!code) return '–';
  const words = code.replace(/[_-]+/g, ' ').trim().toLowerCase()
    .replace(/\b(eft|sms|otp|nrc|pos|id|zmw|ais|ngo|sme|mcc|fisp)\b/g, (w) => w.toUpperCase());
  return words.charAt(0).toUpperCase() + words.slice(1);
}
