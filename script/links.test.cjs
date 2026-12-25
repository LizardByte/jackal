const assert = require('node:assert/strict');
const { readFileSync } = require('node:fs');
const test = require('node:test');
const vm = require('node:vm');

const script = readFileSync(require.resolve('../assets/jackal/links.js'), 'utf8');
const location = new URL('http://localhost:8080/');

class Anchor {
  constructor(href, action = false) {
    this.href = href;
    this.action = action;
    this.dataset = {};
    this.textContent = 'Link';
    const tokens = new Set();
    this.relList = {
      add: token => tokens.add(token),
      contains: token => tokens.has(token),
      remove: token => tokens.delete(token),
    };
    this.tokens = tokens;
  }

  get rel() { return [...this.tokens].join(' '); }
  get hostname() { return new URL(this.href, location).hostname; }
  get protocol() { return new URL(this.href, location).protocol; }
  matches() { return this.action; }
  querySelector() { return null; }
  hasAttribute(name) { return Object.hasOwn(this, name); }
  getAttribute(name) { return this[name]; }
  removeAttribute(name) { delete this[name]; }
  toggleAttribute(name, value) { this[name] = value; }
}

function scan(links, dataset = {}, jackal) {
  let observe;
  class MutationObserver {
    constructor(callback) { observe = callback; }
    observe() {}
  }
  const document = {
    body: { querySelectorAll: selector => selector === 'a[href]' ? links : links.filter(link => link.action) },
    querySelectorAll: () => links,
    querySelector: () => ({ href: 'https://example.org/site/' }),
    currentScript: { dataset },
  };
  vm.runInNewContext(script, {
    document, location, URL, MutationObserver, HTMLAnchorElement: Anchor, HTMLElement: Anchor, jackal,
  });
  return target => observe([{ target, addedNodes: [] }]);
}

test('carry the selected language only to eligible local and participating links', async () => {
  const local = new Anchor('https://example.org/page/?a=3#part');
  const partner = new Anchor('https://partner.test/guide/');
  const excluded = [
    '#heading', 'https://example.org/file.zip', 'https://example.org/file.tar.gz', 'https://example.org/page?lng=de',
    'https://other.test/', 'http://partner.test/', 'mailto:hello@example.org',
  ].map(href => new Anchor(href));
  excluded.push(Object.assign(new Anchor('https://example.org/archive'), { download: '' }));
  const skip = new Anchor('https://example.org/skip');
  skip.dataset.noI18n = '';
  excluded.push(skip);
  const original = excluded.map(link => link.href);
  const jackal = { language: 'pt-BR', ready: Promise.resolve() };
  const update = scan([local, partner, ...excluded], { origins: '["https://partner.test"]' }, jackal);
  await jackal.ready;
  assert.equal(local.href, 'https://example.org/page/?a=3&lng=pt-BR#part');
  assert.equal(partner.href, 'https://partner.test/guide/?lng=pt-BR');
  assert.deepEqual(excluded.map(link => link.href), original);
  const dynamic = new Anchor('http://localhost:8080/new.html');
  update(dynamic);
  update(dynamic);
  assert.equal(dynamic.href, 'http://localhost:8080/new.html?lng=pt-BR');
  for (const path of ['v1.2/guide', 'v1.2/', 'article.en.HTM']) {
    const link = new Anchor('https://example.org/' + path);
    update(link);
    assert.equal(link.href, 'https://example.org/' + path + '?lng=pt-BR');
  }
});

test('new tabs apply to external web links independently of action arrows', () => {
  const prose = new Anchor('https://docs.example.org/');
  const button = new Anchor('//other.example/', true);
  const local = [
    '#part', '/blog/', 'http://example.org:8081/', 'https://localhost/', 'mailto:hi@example.org', 'tel:123',
  ].map(href => new Anchor(href, true));
  scan([prose, button, ...local]);
  assert.equal(prose.target, '_blank');
  assert.equal(prose.rel, 'noopener');
  assert.equal(prose['data-jackal-external'], false);
  assert.equal(button.target, '_blank');
  assert.equal(button['data-jackal-external'], true);
  for (const link of local) {
    assert.equal(link.target, undefined);
    assert.equal(link['data-jackal-external'], false);
  }
});

test('explicit targets, downloads and site preferences take priority', () => {
  const href = 'https://other.example/';
  const explicit = Object.assign(new Anchor(href), { target: '_self' });
  const download = Object.assign(new Anchor(href), { download: '' });
  scan([explicit, download]);
  assert.equal(explicit.target, '_self');
  assert.equal(download.target, undefined);
  const button = new Anchor(href, true);
  scan([button], { externalLinksNewTab: 'false' });
  assert.equal(button.target, undefined);
  assert.equal(button['data-jackal-external'], true);
});

test('reused links lose only the target and rel token added by Jackal', () => {
  const link = new Anchor('/local');
  link.relList.add('nofollow');
  const update = scan([link]);
  link.href = 'https://other.example/';
  update(link);
  assert.equal(link.target, '_blank');
  assert.equal(link.rel, 'nofollow noopener');
  link.href = '#local';
  update(link);
  assert.equal(link.target, undefined);
  assert.equal(link.rel, 'nofollow');
  link.relList.add('noopener');
  link.href = 'https://other.example/';
  update(link);
  link.target = 'viewer';
  update(link);
  assert.equal(link.target, 'viewer');
  assert.equal(link.rel, 'nofollow noopener');
});
