const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

test('tabs support keyboard navigation and synchronize only matching groups', () => {
  const panels = new Map();
  let focused;
  function group(...names) {
    const tabs = names.map(name => {
      const id = panels.size;
      const panel = {};
      panels.set(id, panel);
      return {
        panel,
        dataset: { tabName: name },
        addEventListener(type, callback) { this[type] = callback; },
        setAttribute(key, value) { this[key] = value; },
        getAttribute(key) { assert.equal(key, 'aria-controls'); return id; },
        focus() { focused = this; },
      };
    });
    return { tabs, querySelectorAll: () => tabs };
  }
  const first = group('Linux', 'Mac', 'Windows');
  const matching = group('Linux', 'Mac', 'Windows');
  const other = group('Linux', 'Mac', 'FreeBSD');
  const shorter = group('Linux', 'Mac');
  const document = {
    querySelectorAll: () => [first, matching, other, shorter],
    getElementById: id => panels.get(id),
  };
  vm.runInNewContext(readFileSync(require.resolve('../assets/jackal/tabs.js'), 'utf8'), { document });

  function press(index, key, expected) {
    let prevented = false;
    first.tabs[index].keydown({ key, preventDefault() { prevented = true; } });
    assert.equal(prevented, true);
    assert.equal(focused, first.tabs[expected]);
    for (const set of [first, matching, other, shorter]) {
      const selected = [first, matching].includes(set) ? expected : 0;
      set.tabs.forEach((tab, i) => {
        assert.equal(tab['aria-selected'], String(i === selected));
        assert.equal(tab.tabIndex, i === selected ? 0 : -1);
        assert.equal(tab.panel.hidden, i !== selected);
      });
    }
  }

  assert.equal(first.tabs[1].panel.hidden, true);
  first.tabs[0].keydown({ key: 'Tab' });
  assert.equal(focused, undefined);
  press(0, 'ArrowLeft', 2);
  press(2, 'ArrowRight', 0);
  press(0, 'End', 2);
  press(2, 'Home', 0);
  first.tabs[1].click();
  assert.equal(matching.tabs[1].panel.hidden, false);
  assert.equal(other.tabs[1].panel.hidden, true);
});
