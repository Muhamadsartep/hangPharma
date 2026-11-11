/** Exact decimal string accepted by the API for numeric(15,2) columns. */
export const DECIMAL_15_2 = /^(0|[1-9]\d{0,12})(\.\d{1,2})?$/

/**
 * Formats a server decimal string with thousands separators WITHOUT converting to a JS number,
 * so values beyond 2^53 or with cents never lose precision. "1250000.50" -> "1,250,000.50".
 */
export function formatDecimal(value: string): string {
  const match = /^(-?)(\d+)(?:\.(\d+))?$/.exec(value)
  if (!match) return value
  const [, sign = '', integer = '0', fraction] = match
  const grouped = integer.replace(/\B(?=(\d{3})+(?!\d))/g, ',')
  const cents = fraction && /[1-9]/.test(fraction) ? `.${fraction.padEnd(2, '0')}` : ''
  return `${sign}${grouped}${cents}`
}
