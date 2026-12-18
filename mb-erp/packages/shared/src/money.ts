/**
 * Convert rupees to integer paise safely.
 */
export function rupeesToPaise(rupees: number): bigint {
  return BigInt(Math.round(rupees * 100));
}

/**
 * Format integer paise using Indian numbering system (e.g., ₹1,00,000).
 */
export function formatINR(paise: bigint | number, showDecimals = false): string {
  const value = Number(paise) / 100;
  return new Intl.NumberFormat('en-IN', {
    style: 'currency',
    currency: 'INR',
    minimumFractionDigits: showDecimals ? 2 : 0,
    maximumFractionDigits: showDecimals ? 2 : 0,
  }).format(value);
}

/**
 * Compute daily wage in paise: rate * factor (1 for PRESENT, 0.5 for HALF_DAY, 0 otherwise).
 */
export function computeWagePaise(dayRatePaise: bigint, status: string): bigint {
  if (status === 'PRESENT') return dayRatePaise;
  if (status === 'HALF_DAY') return dayRatePaise / 2n;
  return 0n;
}

/**
 * Compute allowance budget in paise: crewSize * plannedDays * ratePaise.
 */
export function computeAllowanceBudgetPaise(
  crewSize: number,
  plannedDays: number,
  ratePaise: bigint,
): bigint {
  return BigInt(crewSize) * BigInt(plannedDays) * ratePaise;
}
