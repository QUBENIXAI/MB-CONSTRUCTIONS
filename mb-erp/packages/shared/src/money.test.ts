import assert from 'node:assert/strict';
import test from 'node:test';
import {
  computeAllowanceBudgetPaise,
  computeWagePaise,
  formatINR,
  rupeesToPaise,
} from './money.js';

test('allowance math matches PRD fixtures', () => {
  const rate = rupeesToPaise(200);
  assert.equal(rate, 20000n);

  const budget = computeAllowanceBudgetPaise(20, 25, rate);
  assert.equal(budget, 10000000n); // ₹1,00,000
  assert.equal(formatINR(budget), '₹1,00,000');

  const dayDraw = computeAllowanceBudgetPaise(18, 1, rate);
  assert.equal(dayDraw, 360000n); // ₹3,600
  assert.equal(formatINR(dayDraw), '₹3,600');
});

test('wage math matches Excel =days*540', () => {
  const rate = rupeesToPaise(540);
  assert.equal(computeWagePaise(rate, 'PRESENT'), 54000n);
  assert.equal(computeWagePaise(rate, 'HALF_DAY'), 27000n);
  assert.equal(computeWagePaise(rate, 'ABSENT'), 0n);
});
