(() => {
  const actions = 'a:is(.button, .btn, .header-action, .text-link, .jackal-action, .client-card, [role="button"]), ' +
    '.navigation a, .footer-top > a:not(.brand)';
  // Both the preview and its published hostname count as local, regardless of port or scheme.
  const site = document.querySelector('link[rel="canonical"]')?.href || location.href;
  const localHosts = new Set([location.hostname, new URL(site).hostname]);
  const newTabs = document.currentScript?.dataset.externalLinksNewTab !== 'false';
  const automaticTargets = new WeakMap();
  const origins = document.currentScript?.dataset.origins;
  let language;

  function isPage(pathname) {
    const filename = pathname.slice(pathname.lastIndexOf('/') + 1);
    const dot = filename.indexOf('.');
    return dot === -1 || dot === filename.length - 1 || /\.html?$/i.test(filename);
  }

  function carryLanguage(link) {
    const href = link.getAttribute('href')?.trim();
    if (!href || href.startsWith('#') || link.hasAttribute('download') || Object.hasOwn(link.dataset, 'noI18n') ||
        !['http:', 'https:'].includes(link.protocol)) return;
    const target = new URL(link.href);
    if (!language.origins.has(target.origin) || target.searchParams.has('lng') || !isPage(target.pathname)) return;
    target.searchParams.set('lng', language.code);
    link.href = target.href;
  }

  function needsArrow(link) {
    if (!link.matches(actions) || link.dataset.jackalArrow === 'false') return false;
    const label = link.textContent.trim();
    return label.length > 0 && !/[↗→]$/.test(label) &&
      !link.querySelector('use[href="#external"], use[href="#arrow"]');
  }

  // A catalog can reuse an external link for a local result. Undo only what Jackal added.
  function updateTarget(link, newTab) {
    if (newTab && !link.hasAttribute('target')) {
      automaticTargets.set(link, !link.relList.contains('noopener'));
      link.relList.add('noopener');
      link.target = '_blank';
    } else if (automaticTargets.has(link) && (!newTab || link.target !== '_blank')) {
      if (link.target === '_blank') link.removeAttribute('target');
      if (automaticTargets.get(link)) {
        link.relList.remove('noopener');
        if (!link.rel) link.removeAttribute('rel');
      }
      automaticTargets.delete(link);
    }
  }

  function update(link) {
    if (language) carryLanguage(link);
    const external = ['http:', 'https:'].includes(link.protocol) && !localHosts.has(link.hostname);
    link.toggleAttribute('data-jackal-external', external && needsArrow(link));
    if (newTabs) updateTarget(link, external && !link.hasAttribute('download'));
  }

  function scan(root) {
    if (root instanceof HTMLAnchorElement) update(root);
    else root.querySelectorAll('a[href]').forEach(update);
  }

  scan(document.body);
  if (origins && globalThis.jackal?.ready) {
    globalThis.jackal.ready.then(() => {
      const code = globalThis.jackal.language;
      if (code === 'en') return;
      const extra = JSON.parse(origins) ?? [];
      language = { code, origins: new Set([location.origin, new URL(site).origin, ...extra]) };
      document.querySelectorAll('a[href]').forEach(carryLanguage);
    });
  }
  // Catalogs can insert actions after loading data or reuse a link for another item.
  new MutationObserver(records => {
    for (const record of records) {
      if (record.target instanceof HTMLAnchorElement) update(record.target);
      for (const node of record.addedNodes) {
        if (node instanceof HTMLElement) scan(node);
      }
    }
  }).observe(document.body, {
    subtree: true, childList: true,
    attributeFilter: ['href', 'class', 'role', 'target', 'download', 'data-jackal-arrow'],
  });
})();
