'use strict';

const test = require('node:test');
const assert = require('node:assert/strict');
const fs = require('node:fs');
const vm = require('node:vm');

const context = { window: {} };
vm.runInNewContext(fs.readFileSync(require.resolve('./checklists.js'), 'utf8'), context);
const lists = context.window.EFB_CHECKLISTS;

test('all eleven phases from the supplied two-page checklist are present', () => {
  assert.equal(lists.length, 11);
  assert.deepEqual(Array.from(lists, list => list.title), [
    'COCKPIT CREW CHECK', 'BEFORE START', 'AFTER START', 'BEFORE TAKE OFF',
    'AFTER TAKEOFF', 'DESCENT', 'APPROACH', 'FINAL', 'AFTER LANDING',
    'PARKING', 'LEAVING THE AIRPLANE'
  ]);
  assert.equal(lists.reduce((count, list) => count + list.items.length, 0), 76);
});

test('responses and crew roles are preserved', () => {
  assert.deepEqual(Array.from(lists[0].items[0]), ['COCKPIT PREPARATION', 'COMPLETED', 'PF/PNF']);
  assert.deepEqual(Array.from(lists[3].items[7]), ['AUTO BRAKE', 'RTO', 'PF/PNF', 1]);
  assert.deepEqual(Array.from(lists[4].items[4]), ['ALTIMETERS', 'STD/STD/X-CKD', 'PF/PNF']);
  assert.deepEqual(Array.from(lists[9].items[3]), ['FUEL PUMPS (EXCEPT FOR AUX L)', 'OFF', 'PNF']);
  assert.deepEqual(Array.from(lists[10].items[5]), ['BATTERIES', 'OFF', 'PNF']);
});

test('every checklist row has an item and a response', () => {
  for (const list of lists) {
    for (const item of list.items) {
      assert.ok(item[0].length > 0);
      assert.ok(item[1].length > 0);
      assert.ok(['PF', 'PNF', 'PF/PNF', ''].includes(item[2]));
    }
  }
});
