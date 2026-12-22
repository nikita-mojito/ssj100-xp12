'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const logic = require('./logic.js');

test('AFM takeoff example: flaps 1+F, 30000 kg, 18% MAC', () => {
  assert.deepEqual(logic.takeoff(30000, 1, 18, 1), { v1: 126, vr: 126, v2: 128, trim: -1.1 });
});

test('AFM takeoff example: flaps 2, 45880 kg, 24% MAC, V1/VR 0.9', () => {
  assert.deepEqual(logic.takeoff(45880, 2, 24, 0.9), { v1: 125, vr: 139, v2: 142, trim: -1.9 });
});

test('AFM landing reference speeds interpolate between mass rows', () => {
  assert.equal(logic.vref(40000, 6), 143);
  assert.equal(logic.vref(41000, 6), 145);
  assert.equal(logic.vref(24000, 1), 152);
});

test('performance calculators reject extrapolation and unavailable trim cells', () => {
  assert.equal(logic.takeoff(23999, 1, 18, 1), null);
  assert.equal(logic.takeoff(45881, 1, 18, 1), null);
  assert.equal(logic.takeoff(40000, 3, 18, 1), null);
  assert.equal(logic.takeoff(24000, 1, 18, 1).trim, null);
  assert.equal(logic.trim(28000, 1, 30), null);
  assert.equal(logic.vref(23999, 6), null);
  assert.equal(logic.vref(46001, 6), null);
  assert.equal(logic.vref(40000, 0), null);
  assert.equal(logic.vref(40000, 7), null);
});

test('AFM vector nomograms reproduce the printed worked examples', () => {
  assert.ok(Math.abs(logic.requiredTakeoff(1, 40000, 15, 8000) - 3600) < 5);
  assert.ok(Math.abs(logic.requiredLanding(5, 40000, 15, 1000, 10, 0, 1.67, .6).distance - 1888) < 5);
  assert.ok(Math.abs(logic.requiredLanding(6, 40000, 20, 0, 10, 0, 1.67, .6).distance - 1816) < 5);
  const corrected = logic.correctedTakeoff({ tora: 1700, clearway: 0, stopway: 0, headwindMs: 0, slope: 0, bleed: 0, friction: .6 });
  assert.ok(Math.abs(corrected.continued - 1700) < .01);
  assert.ok(Math.abs(corrected.rejected - 1700) < .01);
  const balanced = logic.balancedField(1, { ...corrected, continued: 2100 });
  assert.ok(Math.abs(balanced.distance - 1861) < 5);
  assert.ok(Math.abs(balanced.ratio - .90) < .005);
});

test('takeoff corrections have AFM signs and never extrapolate', () => {
  const base = { tora: 2500, clearway: 0, stopway: 0, headwindMs: 0, slope: 0, bleed: 0, friction: .6 };
  const zero = logic.correctedTakeoff(base), head = logic.correctedTakeoff({ ...base, headwindMs: 10 });
  const tail = logic.correctedTakeoff({ ...base, headwindMs: -10 }), uphill = logic.correctedTakeoff({ ...base, slope: 2 });
  assert.ok(head.continued > zero.continued && head.rejected > zero.rejected);
  assert.ok(tail.continued < zero.continued && tail.rejected < zero.rejected);
  assert.ok(uphill.continued < zero.continued && uphill.rejected < zero.rejected);
  assert.equal(logic.correctedTakeoff({ ...base, slope: 3 }), null);
  assert.equal(logic.correctedTakeoff({ ...base, friction: .2 }), null);
  assert.equal(logic.frictionFactor(require('./afm_data.js').frictionTakeoff, .6), 1);
});

test('landing wind, uphill, mass, OAT and PA follow the AFM charts', () => {
  const calm = logic.requiredLanding(6, 40000, 20, 0, 0, 0, 1.67, .6).distance;
  const head = logic.requiredLanding(6, 40000, 20, 0, 10, 0, 1.67, .6).distance;
  const uphill = logic.requiredLanding(6, 40000, 20, 0, 0, 2, 1.67, .6).distance;
  assert.ok(head < calm, 'headwind reduces landing distance');
  assert.ok(uphill < calm, 'AFM uphill landing correction reduces ground roll distance');
  assert.ok(logic.requiredTakeoff(1, 44000, 20, 4000) > logic.requiredTakeoff(1, 40000, 20, 4000));
  assert.ok(logic.requiredTakeoff(1, 40000, 20, 4000) > logic.requiredTakeoff(1, 40000, 0, 4000));
  assert.ok(logic.requiredTakeoff(1, 40000, 20, 6000) > logic.requiredTakeoff(1, 40000, 20, 2000));
  assert.equal(logic.requiredTakeoff(1, 35000, 20, 4000), null);
  assert.equal(logic.requiredLanding(6, 42000, 20, 0, 0, 0, 1.67, .6), null);
});

test('wind geometry, pressure altitude and VAPP corrections are operational', () => {
  const wind = logic.windComponents(90, 90, 20);
  assert.ok(Math.abs(wind.headwindKt - 20) < 1e-8);
  assert.ok(Math.abs(wind.crosswindKt) < 1e-8);
  assert.ok(Math.abs(logic.bearing(0, 0, 0, 1) - 90) < 1e-8);
  assert.ok(Math.abs(logic.pressureAltitude(1000, 1013.25) - 1000) < 1e-8);
  assert.ok(logic.pressureAltitude(1000, 1000) > 1000);
  assert.deepEqual(logic.approachSpeed(40000, 6, 20, true, true), { vref: 143, windCorrection: 6, referenceCorrection: 5, vapp: 154 });
  assert.deepEqual(logic.approachSpeed(40000, 6, 10, false, false), { vref: 143, windCorrection: 0, referenceCorrection: 0, vapp: 143 });
  assert.equal(logic.approachSpeed(40000, 6, 100, false, false).windCorrection, 15);
});

test('balanced V1 changes with runway environment but VR and V2 do not', () => {
  const base = { mass: 40000, cg: 24, flaps: 1, tora: 2500, clearway: 0, stopway: 0, headwindMs: 0, slope: 0, bleed: 0, friction: .6, oat: 20, pressureAltitude: 0 };
  const calm = logic.takeoffPerformance(base), windy = logic.takeoffPerformance({ ...base, headwindMs: 10 });
  assert.equal(calm.speeds.vr, windy.speeds.vr);
  assert.equal(calm.speeds.v2, windy.speeds.v2);
  assert.notEqual(calm.balanced.ratio, windy.balanced.ratio);
});

test('mass summary preserves the FW fuel and payload formulas', () => {
  const state = { emptyWeight: 30723, PW: 7600, CW: 1600, NF: 6566, PF: 768, TF: 5629 };
  assert.deepEqual(logic.masses(state), { zfw: 39923, tow: 45721, ldw: 40092 });
});

test('CG interpolation is bounded by the published envelope vertices', () => {
  assert.equal(logic.interpolate(logic.FWD_CG, 27400), 14.3);
  assert.equal(logic.interpolate(logic.AFT_CG, 45880), 32.1);
  assert.equal(logic.interpolate(logic.AFT_CG, 47000), null);
});
