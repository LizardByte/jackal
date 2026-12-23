const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

test('a dynamically created filter clears by click and Escape and retains focus', () => {
  const handlers = {};
  const document = {
    querySelectorAll: () => [],
    addEventListener(type, callback) { handlers[type] = callback; },
    createElement() {
      return Object.assign(new EventTarget(), {
        setAttribute(key, value) { this[key] = value; },
        append(input, button) { this.button = button; },
      });
    },
  };
  vm.runInNewContext(readFileSync(require.resolve('../assets/jackal/clear-search.js'), 'utf8'), { document, Event });

  const input = Object.assign(new EventTarget(), {
    value: '',
    disabled: false,
    matches: () => true,
    closest() { return this.field; },
    before(field) { this.field = field; },
    focus() { document.activeElement = this; },
  });
  handlers.focusin({ target: input });
  const button = input.field.button;
  assert.equal(button.hidden, true);
  assert.equal(button.type, 'button');
  assert.equal(button['aria-label'], 'Clear search');
  const cleared = [];
  input.addEventListener('input', event => {
    if (!input.value) cleared.push(event.bubbles);
  });

  for (const action of ['click', 'Escape']) {
    input.value = 'example';
    input.dispatchEvent(new Event('input'));
    handlers.input({ target: input });
    assert.equal(input.field.button, button);
    assert.equal(button.hidden, false);
    if (action === 'click') button.dispatchEvent(new Event('click'));
    else input.dispatchEvent(Object.assign(new Event('keydown'), { key: action }));
    assert.equal(input.value, '');
    assert.equal(document.activeElement, input);
    assert.equal(button.hidden, true);
  }
  assert.deepEqual(cleared, [true, true]);
});
