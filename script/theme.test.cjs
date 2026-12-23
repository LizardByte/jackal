const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

const script = readFileSync(require.resolve('../assets/jackal/landing/theme.js'), 'utf8');

function loadTheme(elements, rem = 16, globals = {}) {
  const document = Object.assign(new EventTarget(), {
    documentElement: {
      dataset: {},
      style: { setProperty(name, value) { this[name] = value; } },
    },
    querySelector: selector => elements[selector],
    querySelectorAll: () => [],
    getElementById: () => null,
  });
  const window = Object.assign(new EventTarget(), {
    matchMedia: () => new EventTarget(),
    scrollY: 0,
  });
  const localStorage = new Map([['jackal-color-mode', 'dark']]);
  vm.runInNewContext(script, {
    document,
    window,
    localStorage: { getItem: key => localStorage.get(key), setItem: (key, value) => localStorage.set(key, value) },
    getComputedStyle: () => ({ fontSize: `${rem}px` }),
    ...globals,
  });
  document.dispatchEvent(new Event('DOMContentLoaded'));
  return { document, window, localStorage };
}

test('the theme dropdown leaves a custom navbar select with the same class alone', () => {
  const language = Object.assign(new EventTarget(), { value: 'fr' });
  const theme = Object.assign(new EventTarget(), { hidden: true, value: 'system' });
  const { document, localStorage } = loadTheme({ '.theme-select': language, '[data-jackal-theme-select]': theme });
  assert.equal(language.value, 'fr');
  assert.equal(theme.hidden, false);
  assert.equal(theme.value, 'dark');
  language.value = 'en';
  language.dispatchEvent(new Event('change'));
  assert.equal(localStorage.get('jackal-color-mode'), 'dark');
  theme.value = 'light';
  theme.dispatchEvent(new Event('change'));
  assert.equal(document.documentElement.dataset.theme, 'light');
  assert.equal(localStorage.get('jackal-color-mode'), 'light');
  assert.equal(language.value, 'en');
});

test('pinned navigation becomes ready after measurement and tracks height without compacting', () => {
  const header = { dataset: {}, offsetHeight: 220 };
  let resize;
  class ResizeObserver {
    constructor(callback) { resize = callback; }
    observe(target, options) {
      assert.equal(target, header);
      assert.equal(options.box, 'border-box');
    }
  }
  const { document } = loadTheme({ '.site-header[data-pin-navbar]': header }, 16, { ResizeObserver });
  const { style } = document.documentElement;
  assert.equal(style['--jackal-navbar-height'], '220px');
  assert.equal(header.dataset.jackalNavbarReady, '');
  header.offsetHeight = 89;
  resize();
  assert.equal(style['--jackal-navbar-height'], '89px');
});

test('a short page stays compact when shrinking the header reduces its scroll range', () => {
  for (const rem of [16, 20]) {
    const classes = new Set();
    const header = {
      classList: {
        contains: name => classes.has(name),
        toggle: (name, enabled) => enabled ? classes.add(name) : classes.delete(name),
      },
    };
    const { window } = loadTheme({ '[data-compact-on-scroll]': header }, rem);
    function scrollTo(position) {
      window.scrollY = position * rem;
      window.dispatchEvent(new Event('scroll'));
      return classes.has('is-compact');
    }
    assert.equal(scrollTo(4.5), false);
    assert.equal(scrollTo(5), true);
    assert.equal(scrollTo(5 - 1.75), true);
    assert.equal(scrollTo(2.5), false);
    assert.equal(scrollTo(2.5 + 1.75), false);
  }
});
