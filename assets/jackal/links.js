(() => {
  const actions = 'a:is(.button, .btn, .header-action, .text-link, .jackal-action, .client-card, [role="button"]), ' +
    '.navigation a, .footer-top > a:not(.brand)';
  // Both the preview and its published hostname count as local, regardless of port or scheme.
  const site = document.querySelector('link[rel="canonical"]')?.href || location.href;
  const localHosts = new Set([location.hostname, new URL(site).hostname]);

  function needsArrow(link) {
    if (!link.matches(actions) || link.dataset.jackalArrow === 'false') return false;
    if (!['http:', 'https:'].includes(link.protocol) || localHosts.has(link.hostname)) return false;
    const label = link.textContent.trim();
    return label.length > 0 && !/[↗→]$/.test(label) &&
      !link.querySelector('use[href="#external"], use[href="#arrow"]');
  }

  function update(link) {
    link.toggleAttribute('data-jackal-external', needsArrow(link));
  }

  function scan(root) {
    if (root instanceof HTMLAnchorElement) update(root);
    else root.querySelectorAll(actions).forEach(update);
  }

  scan(document.body);
  // Catalogs can insert actions after loading data or reuse a link for another item.
  new MutationObserver(records => {
    for (const record of records) {
      if (record.target instanceof HTMLAnchorElement) update(record.target);
      for (const node of record.addedNodes) {
        if (node instanceof HTMLElement) scan(node);
      }
    }
  }).observe(document.body, {
    subtree: true, childList: true, attributeFilter: ['href', 'class', 'role', 'data-jackal-arrow'],
  });
})();
