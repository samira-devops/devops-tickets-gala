'use strict';
// API checks: a real box office over HTTP, with its own SQLite file. See SPEC.md and office.js.
const test = require('node:test');
const assert = require('node:assert/strict');
const { startOffice } = require('./office');
const { eventFor } = require('../src/event');

const event = eventFor(process.env.OFFICE_ID || 'T-0000');

test('R1: every purchase gets the next number', async (t) => {
  const office = await startOffice(t);
  const a = await office.buy('ann');
  const b = await office.buy('ben');
  assert.equal(a.status, 200);
  assert.equal(b.body.ticket, a.body.ticket + 1);
});

// The checks below are written for you. Where a line has ___ , write in its place the value the rule promises
// (a number). A check whose ___ is still there fails.

// R3 in SPEC.md: an unknown kind gets an error status, and no ticket is sold. Write that status in place of ___ .
test('R3: an unknown kind gets an error, and nothing is sold', async (t) => {
  const office = await startOffice(t);
  const r = await office.buy('gil', { kind: 'gold' });
  assert.equal(r.status, 400);
  assert.equal((await office.get('/stats')).body.sold, 0);
});

// R4 in SPEC.md: a code that isn't the concert's takes nothing off. This check is complete: nothing to fill in.
test('R4: another code takes nothing off', async (t) => {
  const office = await startOffice(t);
  const r = await office.buy('dov', { kind: 'vip', promo: 'NOT-A-CODE' });
  assert.equal(r.body.price, 250);
});

// R5 in SPEC.md: after a restart, the same tickets sold, the same last ticket, the same revenue.
// Two tickets are bought before the restart: a regular one, and a vip one with the concert's code.
// Write the revenue they make together in place of ___ .
test('R5: a restart keeps the tickets, the last number and the revenue', async (t) => {
  const office = await startOffice(t);
  await office.buy('ann');
  await office.buy('ben', { kind: 'vip', promo: event.promo });
  const before = (await office.get('/stats')).body;
  await office.restart();
  const after = (await office.get('/stats')).body;
  assert.deepEqual([after.sold, after.last, after.revenue], [before.sold, before.last, before.revenue]);
  assert.equal(after.revenue, 290);
});
