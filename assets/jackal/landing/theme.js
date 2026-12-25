(() => {
  const root = document.documentElement;
  const system = window.matchMedia('(prefers-color-scheme: dark)');
  const storageKey = 'jackal-color-mode';
  const modeOrder = ['system', 'light', 'dark'];
  const modes = new Set(modeOrder);
  const modeLabels = { system: 'System', light: 'Light', dark: 'Dark' };
  const configured = document.currentScript?.dataset.defaultTheme;
  let mode = modes.has(configured) ? configured : 'system';

  try {
    const saved = localStorage.getItem(storageKey);
    if (modes.has(saved)) mode = saved;
  } catch {
    // The controls also work in this page when storage is unavailable.
  }

  function applyTheme() {
    const dark = mode === 'dark' || (mode === 'system' && system.matches);
    root.dataset.theme = dark ? 'dark' : 'light';
    for (const image of document.querySelectorAll('source[data-jackal-dark-image]')) {
      image.media = dark ? 'all' : 'not all';
    }
  }

  function nextMode() {
    return modeOrder[(modeOrder.indexOf(mode) + 1) % modeOrder.length];
  }

  function updateControls() {
    const select = document.querySelector('[data-jackal-theme-select]');
    if (select) select.value = mode;
    const toggle = document.querySelector('.theme-toggle');
    if (toggle) {
      const t = document.querySelector('[data-jackal-language]') && globalThis.jackal?.t;
      const label = t ? t('jackal.theme.toggle', {
        current: t('jackal.theme.' + mode),
        next: t('jackal.theme.' + nextMode()),
      }) : `Color theme: ${modeLabels[mode]}. Switch to ${modeLabels[nextMode()]}.`;
      toggle.dataset.mode = mode;
      toggle.querySelector('[data-theme-label]').textContent = label;
      toggle.title = label;
    }
  }

  function saveMode(selection) {
    mode = selection;
    try {
      localStorage.setItem(storageKey, mode);
    } catch {
      // Retain the selection for the current page.
    }
    applyTheme();
    updateControls();
  }

  function setupMenu() {
    const toggle = document.querySelector('.menu-toggle');
    const nav = document.getElementById('navigation');
    if (!toggle || !nav) return;

    const groups = nav.querySelectorAll('.navigation-group');
    const closeGroups = except => {
      for (const group of groups) {
        if (group !== except) group.open = false;
      }
    };

    function setOpen(open) {
      nav.classList.toggle('is-open', open);
      toggle.setAttribute('aria-expanded', String(open));
      if (!open) closeGroups();
    }

    toggle.hidden = false;
    toggle.addEventListener('click', () => setOpen(!nav.classList.contains('is-open')));
    function dismiss(event) {
      if (toggle.contains(event.target)) return;
      if (!nav.contains(event.target) || (event.type === 'click' && event.target.closest('a'))) {
        setOpen(false);
      } else {
        closeGroups(event.target.closest('.navigation-group'));
      }
    }

    document.addEventListener('click', dismiss);
    document.addEventListener('focusin', dismiss);
    document.addEventListener('keydown', event => {
      if (event.key !== 'Escape') return;
      const expanded = nav.querySelector('.navigation-group[open]');
      if (expanded) {
        expanded.open = false;
        expanded.querySelector('summary').focus();
      } else if (nav.classList.contains('is-open')) {
        setOpen(false);
        toggle.focus();
      }
    });
    window.matchMedia('(max-width: 64rem)').addEventListener('change', () => setOpen(false));
  }

  function setupDialogDismissal() {
    for (const dialog of document.querySelectorAll('dialog[closedby="any"]')) {
      if ('closedBy' in dialog) continue;
      dialog.addEventListener('click', event => {
        if (event.target !== dialog) return;
        const box = dialog.getBoundingClientRect();
        if (event.clientX < box.left || event.clientX > box.right ||
            event.clientY < box.top || event.clientY > box.bottom) dialog.close();
      });
    }
  }

  function setupPinnedHeader() {
    const header = document.querySelector('.site-header[data-pin-navbar]');
    if (!header) return;
    function updateHeight() {
      root.style.setProperty('--jackal-navbar-height', `${header.offsetHeight}px`);
    }
    updateHeight();
    header.dataset.jackalNavbarReady = '';
    if (typeof ResizeObserver === 'function') {
      new ResizeObserver(updateHeight).observe(header, { box: 'border-box' });
    }
  }

  function setupCompactHeader() {
    const header = document.querySelector('[data-compact-on-scroll]');
    if (!header) return;
    const rootStyle = getComputedStyle(root);
    function update() {
      // Keep the gap larger than the 1.75rem lost from the scroll range when the header shrinks.
      const compact = header.classList.contains('is-compact');
      const threshold = (compact ? 2.5 : 4.5) * Number.parseFloat(rootStyle.fontSize);
      header.classList.toggle('is-compact', window.scrollY > threshold);
    }
    update();
    window.addEventListener('scroll', update, { passive: true });
  }

  applyTheme();
  document.addEventListener('DOMContentLoaded', () => {
    const select = document.querySelector('[data-jackal-theme-select]');
    if (select) {
      select.addEventListener('change', () => saveMode(select.value));
      select.hidden = false;
    }
    const toggle = document.querySelector('.theme-toggle');
    if (toggle) {
      toggle.addEventListener('click', () => saveMode(nextMode()));
      toggle.hidden = false;
    }
    applyTheme();
    updateControls();
    if (document.querySelector('[data-jackal-language]')) globalThis.jackal?.ready?.then(updateControls);
    system.addEventListener('change', applyTheme);
    setupMenu();
    setupDialogDismissal();
    setupCompactHeader();
    setupPinnedHeader();
  });
})();
