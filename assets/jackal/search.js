(() => {
  const form = document.querySelector('.jackal-search');
  const input = form.querySelector('input');
  const message = document.getElementById('jackal-search-status');
  const results = document.getElementById('jackal-search-results');
  let entries;
  let searchId = 0;

  function renderResults(index, terms) {
    let count = 0;
    for (const entry of index) {
      const text = [entry.title, entry.description, entry.text].concat(entry.tags ?? []).join(' ').toLowerCase();
      if (!terms.every(term => text.includes(term))) continue;

      const url = new URL(entry.url, location.href);
      if (url.origin !== location.origin || !['http:', 'https:'].includes(url.protocol)) continue;
      const item = document.createElement('li');
      const link = document.createElement('a');
      link.href = url.href;
      link.textContent = entry.title;
      item.append(link);
      if (entry.description) {
        const description = document.createElement('p');
        description.textContent = entry.description;
        item.append(description);
      }
      results.append(item);
      count += 1;
      if (count === 50) break;
    }
    const unit = count === 1 ? 'result' : 'results';
    message.value = count ? `${count} ${unit}` : 'No results found.';
  }

  async function search(query) {
    searchId += 1;
    const id = searchId;
    results.replaceChildren();
    const terms = query.toLowerCase().trim().split(/\s+/u).filter(Boolean);
    if (!terms.length) {
      message.value = 'Enter a search term.';
      return;
    }

    message.value = 'Searching…';
    try {
      entries ??= fetch(form.dataset.searchIndex).then(response => {
        if (!response.ok) throw new Error('Search index unavailable.');
        return response.json();
      });
      const index = await entries;
      if (id !== searchId || query !== input.value) return;
      renderResults(index, terms);
    } catch {
      entries = undefined;
      if (id === searchId && query === input.value) message.value = 'Site search is temporarily unavailable.';
    }
  }

  function setupPreview() {
    let timer;
    input.addEventListener('input', () => {
      clearTimeout(timer);
      const query = input.value;
      if (query.trim()) timer = setTimeout(() => search(query), 200);
    });
    form.addEventListener('submit', () => clearTimeout(timer));
  }

  function setupOverlay() {
    const dialog = form.closest('dialog');
    if (!dialog?.showModal) return;
    setupPreview();
    // In the dialog, Escape dismisses search before the field's clear shortcut runs.
    input.addEventListener('keydown', event => {
      if (event.key !== 'Escape' || event.isComposing || !input.value) return;
      event.preventDefault();
      event.stopImmediatePropagation();
      dialog.close();
    }, { capture: true });
    let trigger;
    dialog.addEventListener('close', () => {
      // A link inside closed details can still report a nonempty client rect.
      const target = trigger?.closest('details:not([open])')?.querySelector('summary') ?? trigger;
      const returnTarget = target?.getClientRects().length ? target : document.querySelector('.menu-toggle');
      returnTarget?.focus({ preventScroll: true });
    });
    for (const link of document.links) {
      if (link.href !== form.action || link.target || link.hasAttribute('download')) continue;
      link.setAttribute('aria-haspopup', 'dialog');
      link.addEventListener('click', event => {
        if (event.defaultPrevented || event.button || event.ctrlKey || event.metaKey || event.shiftKey || event.altKey) return;
        event.preventDefault();
        trigger = link;
        dialog.showModal();
        input.focus();
      });
    }
  }

  const overlay = form.dataset.overlay === 'true';
  if (overlay) {
    setupOverlay();
  } else {
    input.value = new URLSearchParams(location.search).get('q') ?? '';
    if (input.value) void search(input.value);
    form.addEventListener('submit', event => {
      event.preventDefault();
      const url = new URL(location.href);
      url.searchParams.set('q', input.value);
      history.replaceState(null, '', url);
      void search(input.value);
    });
  }
  input.addEventListener('input', () => {
    searchId += 1;
    results.replaceChildren();
    message.value = '';
    if (overlay) return;
    const url = new URL(location.href);
    if (url.searchParams.has('q')) {
      url.searchParams.delete('q');
      history.replaceState(null, '', url);
    }
  });
})();
