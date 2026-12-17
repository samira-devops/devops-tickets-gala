'use strict';
// Prices of version 2. See SPEC.md, rules R2 and R4.
const PRICES = { regular: 90, vip: 250 };

function price(kind, promo, event) {
  const base = PRICES[kind];
  // 20% off with the concert's promo code
  if (promo == event.promo) return Math.round(base * 0.8);
  return base;
}

module.exports = { PRICES, price };
