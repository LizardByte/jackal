const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { setImmediate } = require('node:timers/promises');
const test = require('node:test');
const vm = require('node:vm');

const searchRoute = 'https://example.org/docs/find/';

function searchPage(index, overlay) {
  const input = Object.assign(new EventTarget(), { focus() {} });
  const form = Object.assign(new EventTarget(), {
    action: searchRoute,
    dataset: { searchIndex: '/search-index.json', overlay: String(Boolean(overlay)) },
    closest: () => overlay?.dialog,
    querySelector: () => input,
  });
  const status = {};
  const results = {
    items: [],
    append(item) { this.items.push(item); },
    replaceChildren() { this.items = []; },
  };
  const document = {
    links: overlay?.links,
    querySelector: selector => selector === '.menu-toggle' ? overlay.menu : form,
    getElementById: id => id === 'jackal-search-status' ? status : results,
    createElement: () => ({ append(link) { this.title = link.textContent; } }),
  };
  const location = new URL(overlay ? 'https://example.org/docs/?q=host&lang=en#top' : searchRoute + '?lang=en#search');
  const history = { replaceState(state, title, url) { location.href = url.href; } };
  const fetch = async () => ({ ok: true, json: () => index });
  vm.runInNewContext(readFileSync(require.resolve('../assets/jackal/search.js'), 'utf8'), {
    document, location, history, fetch, URL, URLSearchParams, setTimeout, clearTimeout,
  });
  function edit(value) {
    input.value = value;
    input.dispatchEvent(new Event('input'));
  }
  const submit = () => form.dispatchEvent(new Event('submit', { cancelable: true }));
  return { input, edit, submit, status, results, location };
}

function searchOverlay(index, links = [], menu) {
  const dialog = Object.assign(new EventTarget(), { showModal() {} });
  return { ...searchPage(index, { dialog, links, menu }), dialog };
}

test('one Escape closes a populated overlay before the field can clear the search', async t => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const { dialog, input, edit, results } = searchOverlay([{ title: 'Docs', url: '/docs/' }]);
  const close = t.mock.fn();
  dialog.close = close;
  input.addEventListener('keydown', event => {
    if (event.key === 'Escape' && !event.isComposing && input.value) edit('');
  });
  const escape = isComposing => input.dispatchEvent(Object.assign(new Event('keydown', { cancelable: true }), {
    key: 'Escape', isComposing,
  }));
  edit('docs');
  t.mock.timers.tick(200);
  await setImmediate();
  assert.equal(escape(true), true);
  assert.equal(close.mock.callCount(), 0);
  assert.equal(escape(false), false);
  assert.equal(close.mock.callCount(), 1);
  assert.equal(input.value, 'docs');
  assert.equal(results.items.length, 1);
});

test('overlay debounces edits and previews results without changing the host URL', async t => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const query = 'C++ & café #1';
  const { edit, results, status, location } = searchOverlay([{ title: query, url: '/cpp/' }]);
  const original = location.href;
  edit('C');
  t.mock.timers.tick(150);
  edit(query);
  t.mock.timers.tick(100);
  assert.equal(status.value, '');
  t.mock.timers.tick(100);
  await setImmediate();
  assert.equal(status.value, '1 result');
  assert.deepEqual(results.items.map(item => item.title), [query]);
  edit('');
  assert.equal(results.items.length, 0);
  assert.equal(status.value, '');
  assert.equal(location.href, original);
});

test('overlay lets the browser submit to the results page and cancels pending previews', t => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const { edit, submit, status } = searchOverlay([]);
  edit('docs');
  assert.equal(submit(), true);
  t.mock.timers.runAll();
  assert.equal(status.value, '');
});

test('clearing the overlay cancels delayed and in-flight results', async t => {
  t.mock.timers.enable({ apis: ['setTimeout'] });
  const index = Promise.withResolvers();
  const { edit, results, status, location } = searchOverlay(index.promise);
  const original = location.href;
  edit('docs');
  t.mock.timers.tick(200);
  assert.equal(status.value, 'Searching…');
  edit('doc');
  edit('  ');
  t.mock.timers.runAll();
  index.resolve([{ title: 'Docs', url: '/docs/' }]);
  await setImmediate();
  assert.equal(results.items.length, 0);
  assert.equal(status.value, '');
  assert.equal(location.href, original);
});

test('closing search restores focus to the link, closed dropdown summary or collapsed menu button', () => {
  let focused;
  function control() {
    return Object.assign(new EventTarget(), {
      getClientRects() { return this.hidden ? [] : [{}]; },
      focus() { focused = this; },
    });
  }
  const menu = control();
  const summary = control();
  const link = Object.assign(control(), {
    href: searchRoute, hasAttribute: () => false, setAttribute() {},
    closest: selector => selector === 'details:not([open])' && link.inClosedGroup
      ? { querySelector: () => summary } : null,
  });
  const { dialog } = searchOverlay([], [link], menu);
  function openAndClose() {
    focused = null;
    link.dispatchEvent(new Event('click'));
    dialog.dispatchEvent(new Event('close'));
  }
  openAndClose();
  assert.equal(focused, link);
  link.inClosedGroup = true;
  openAndClose();
  assert.equal(focused, summary);
  summary.hidden = true;
  openAndClose();
  assert.equal(focused, menu);
});

test('search accepts scalar, numeric, array, null and missing page tags', async () => {
  const { edit, submit, results, status } = searchPage([
    { title: 'Apps', url: '/apps/', tags: 'software' },
    { title: 'Annual', url: '/annual/', tags: 2026 },
    { title: 'Books', url: '/books/', tags: ['reading', 'library'] },
    { title: 'News', url: '/news/', tags: null },
    { title: 'About', url: '/about/' },
  ]);
  for (const [term, title] of Object.entries({
    software: 'Apps', 2026: 'Annual', library: 'Books', news: 'News', about: 'About',
  })) {
    edit(term);
    submit();
    await setImmediate();
    assert.equal(status.value, '1 result', term);
    assert.deepEqual(results.items.map(item => item.title), [title]);
  }
});

test('editing a pending or completed search clears results and only the query parameter', async () => {
  const index = Promise.withResolvers();
  const { edit, submit, results, status, location } = searchPage(index.promise);
  const original = location.href;
  edit('old');
  assert.equal(submit(), false);
  assert.equal(status.value, 'Searching…');
  assert.equal(location.searchParams.get('q'), 'old');
  edit('new');
  assert.equal(status.value, '');
  assert.equal(location.href, original);
  index.resolve([{ title: 'Old', url: '/old/' }, { title: 'New', url: '/new/' }]);
  await setImmediate();
  assert.equal(status.value, '');
  assert.equal(results.items.length, 0);
  submit();
  await setImmediate();
  assert.equal(location.searchParams.get('q'), 'new');
  assert.deepEqual(results.items.map(item => item.title), ['New']);
  edit('another');
  assert.equal(results.items.length, 0);
  assert.equal(status.value, '');
  assert.equal(location.href, original);
});
