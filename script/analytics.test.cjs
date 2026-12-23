const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

function analytics(dataset) {
  const scripts = [];
  const window = {};
  const document = {
    currentScript: { dataset },
    createElement: () => ({}),
    head: { append: script => scripts.push(script.src) },
  };
  vm.runInNewContext(readFileSync(require.resolve('../assets/jackal/analytics.js'), 'utf8'), { document, window, URL });
  return { scripts, window };
}

test('configured providers keep independent settings and Matomo subpaths', () => {
  const beacon = 'a'.repeat(32);
  const { scripts, window } = analytics({
    measurementId: 'G-123', container: 'GTM-456', beacon, matomo: 'stats.example.org/sub', siteId: '7',
  });
  assert.deepEqual(scripts, [
    'https://www.googletagmanager.com/gtag/js?id=G-123',
    'https://www.googletagmanager.com/gtm.js?id=GTM-456',
    'https://static.cloudflareinsights.com/beacon.min.js?token=' + beacon,
    'https://stats.example.org/sub/matomo.js',
  ]);
  assert.equal(window.dataLayer[1][1], 'G-123');
  assert.equal(window.dataLayer[2].event, 'gtm.js');
  assert.equal(window._paq[0][1], 'https://stats.example.org/sub/matomo.php');
  assert.equal(window._paq[1][1], '7');
});

test('disabled or invalid providers do not load scripts', () => {
  assert.deepEqual(analytics({}).scripts, []);
  assert.deepEqual(analytics({
    measurementId: 'UA-123', container: 'bad', beacon: 'bad', matomo: 'http://example.org', siteId: '1',
  }).scripts, []);
});
