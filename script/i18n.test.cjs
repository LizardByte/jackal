const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

const script = readFileSync(require.resolve('../assets/jackal/i18n.js'), 'utf8');

// Keep this suite offline. The test double records the resources and options passed to i18next.
async function load(query, { library = true, fail, site = true, language = 'pt-BR' } = {}) {
  const location = {
    href: 'https://example.org/project/?item=42' + query + '#download',
    assign(url) { this.href = url.href; },
  };
  const select = Object.assign(new EventTarget(), {
    parentElement: { hidden: true },
    options: [
      { value: 'en' },
      { value: language, dataset: { site: site ? '/project/site.json' : undefined, theme: '/project/theme.json' } },
    ],
  });
  const label = { dataset: { i18n: 'title' }, textContent: 'Original' };
  const unknown = { dataset: { i18n: 'absent' }, textContent: 'Untouched' };
  const control = { getAttribute: () => 'jackal.menu', setAttribute(key, value) { this[key] = value; } };
  const document = {
    documentElement: { lang: 'en', dir: '' },
    currentScript: { dataset: { english: '{"title":"Hikes"}', shared: '{"menu":"Menu"}' } },
    querySelector: () => select,
    querySelectorAll(selector) {
      if (selector === '[data-i18n]') return [label, unknown];
      if (selector === '[data-i18n-aria-label]') return [control];
      return [];
    },
  };
  const calls = [];
  const fetch = async path => {
    calls.push(path);
    if (fail === path) throw new Error('Offline');
    const menu = language === 'ar' ? 'القائمة' : 'Navegação';
    const data = path.includes('site') ? { title: '<em>Trilhas</em>' } : { menu };
    return { ok: true, json: async () => data };
  };
  let config;
  const translator = {
    init(options) { config = options; },
    dir: () => config.lng === 'ar' ? 'rtl' : 'ltr',
    exists: key => key !== 'absent',
    t(key, values) {
      if (key === 'count') return values.count;
      if (key === 'release') return values.replace.version;
      const lookup = lang => key.split('.').reduce((item, part) => item?.[part], config.resources[lang].translation);
      return lookup(config.lng) ?? lookup(config.fallbackLng);
    },
  };
  const context = { URL, document, location, fetch, AbortSignal };
  if (library) context.i18next = { createInstance: () => translator };
  vm.runInNewContext(script, context);
  await context.jackal.ready;
  return { select, label, control, unknown, calls, location, config, jackal: context.jackal, root: document.documentElement };
}

test('query selects an exact regional locale and separates shared messages from site content', async () => {
  const page = await load('&lng=pt-BR');
  assert.deepEqual(page.calls, ['/project/site.json', '/project/theme.json']);
  assert.equal(page.root.lang, 'pt-BR');
  assert.equal(page.root.dir, 'ltr');
  assert.equal(page.select.value, 'pt-BR');
  assert.equal(page.select.parentElement.hidden, false);
  assert.equal(page.label.textContent, '<em>Trilhas</em>');
  assert.equal(page.control['aria-label'], 'Navegação');
  assert.equal(page.unknown.textContent, 'Untouched');
  assert.equal(page.config.returnEmptyString, false);
  assert.equal(page.jackal.t('release', { version: 'v1.2' }), 'v1.2');
  assert.equal(page.jackal.t('count', { count: 0 }), 0);
  page.select.value = 'en';
  page.select.dispatchEvent(new Event('change'));
  assert.equal(page.location.href, 'https://example.org/project/?item=42#download');
});

test('English and unsupported languages never request a file from the query', async () => {
  for (const query of ['', '&lng=en', '&lng=pt', '&lng=../path']) {
    const page = await load(query);
    assert.deepEqual(page.calls, []);
    assert.equal(page.label.textContent, 'Hikes');
    assert.equal(page.select.value, 'en');
    page.select.value = 'pt-BR';
    page.select.dispatchEvent(new Event('change'));
    assert.equal(page.location.href, 'https://example.org/project/?item=42&lng=pt-BR#download');
  }
});

test('an Arabic theme alone preserves the English page language and direction', async () => {
  const page = await load('&lng=ar', { language: 'ar', site: false });
  assert.deepEqual(page.calls, ['/project/theme.json']);
  assert.equal(page.select.value, 'ar');
  assert.equal(page.control['aria-label'], 'القائمة');
  assert.equal(page.label.textContent, 'Hikes');
  assert.deepEqual(page.root, { lang: 'en', dir: '' });
});

test('unavailable translations and library preserve readable content', async () => {
  const shared = await load('&lng=pt-BR', { fail: '/project/theme.json' });
  assert.equal(shared.control['aria-label'], 'Menu');
  assert.equal(shared.root.lang, 'pt-BR');
  const unavailable = await load('&lng=pt-BR', { fail: '/project/site.json' });
  assert.deepEqual(unavailable.root, { lang: 'en', dir: '' });
  assert.equal(unavailable.label.textContent, 'Hikes');
  const offline = await load('&lng=pt-BR', { library: false });
  assert.deepEqual(offline.calls, []);
  assert.equal(offline.label.textContent, 'Original');
  assert.equal(offline.select.parentElement.hidden, true);
});
