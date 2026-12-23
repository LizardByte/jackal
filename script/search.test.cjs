const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const { setImmediate } = require('node:timers/promises');
const test = require('node:test');
const vm = require('node:vm');

function searchPage(index) {
  const input = new EventTarget();
  const form = Object.assign(new EventTarget(), {
    dataset: { searchIndex: '/search-index.json' },
    querySelector: () => input,
  });
  const status = {};
  const results = {
    items: [],
    append(item) { this.items.push(item); },
    replaceChildren() { this.items = []; },
  };
  const document = {
    querySelector: () => form,
    getElementById: id => id === 'jackal-search-status' ? status : results,
    createElement: () => ({ append(link) { this.title = link.textContent; } }),
  };
  const location = new URL('https://example.org/search/?lang=en#search');
  const history = { replaceState(state, title, url) { location.href = url.href; } };
  const fetch = async () => ({ ok: true, json: () => index });
  vm.runInNewContext(readFileSync(require.resolve('../assets/jackal/search.js'), 'utf8'), {
    document, location, history, fetch, URL, URLSearchParams,
  });
  function edit(value) {
    input.value = value;
    input.dispatchEvent(new Event('input'));
  }
  const submit = () => form.dispatchEvent(new Event('submit'));
  return { edit, submit, status, results, location };
}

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
  submit();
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
