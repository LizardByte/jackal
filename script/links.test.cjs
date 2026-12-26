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
  removeAttribute(name) { delete this[name]; }
  toggleAttribute(name, value) { this[name] = value; }
}

function scan(links, dataset = {}) {
  let observe;
  class MutationObserver {
    constructor(callback) { observe = callback; }
    observe() {}
  }
  const document = {
    body: { querySelectorAll: selector => selector === 'a[href]' ? links : links.filter(link => link.action) },
    querySelector: () => ({ href: 'https://example.org/site/' }),
    currentScript: { dataset },
  };
  vm.runInNewContext(script, {
    document, location, URL, MutationObserver, HTMLAnchorElement: Anchor, HTMLElement: Anchor,
  });
  return target => observe([{ target, addedNodes: [] }]);
}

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
