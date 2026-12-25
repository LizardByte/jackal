(() => {
  const config = document.currentScript.dataset;
  const select = document.querySelector('[data-jackal-language]');
  const url = new URL(location.href);
  const options = Array.from(select.options);
  const requested = options.find(option => option.value === url.searchParams.get('lng'));
  const english = { ...JSON.parse(config.english), jackal: JSON.parse(config.shared) };
  const jackal = globalThis.jackal ??= {};
  jackal.language = 'en';

  // Only published options have URLs. A failed download leaves the English text in place.
  async function load(path) {
    if (!path) return null;
    try {
      const response = await fetch(path, { signal: AbortSignal.timeout(10000) });
      if (response.ok) {
        const data = await response.json();
        if (data && typeof data === 'object' && !Array.isArray(data)) return data;
      }
    } catch {
      // Network errors, timeouts and invalid JSON use the same fallback as missing files.
    }
    return null;
  }

  function translate(i18n) {
    const attributes = ['aria-label', 'alt', 'title', 'placeholder', 'content'];
    for (const node of document.querySelectorAll('[data-i18n]')) {
      const key = node.dataset.i18n;
      if (i18n.exists(key)) node.textContent = jackal.t(key);
    }
    for (const attribute of attributes) {
      const marker = 'data-i18n-' + attribute;
      for (const node of document.querySelectorAll('[' + marker + ']')) {
        const key = node.getAttribute(marker);
        if (i18n.exists(key)) node.setAttribute(attribute, jackal.t(key));
      }
    }
  }

  function setupSelector() {
    for (const option of options) {
      try {
        const names = new Intl.DisplayNames([option.value], { type: 'language' });
        option.textContent = names.of(option.value);
      } catch {
        // Keep the language code when the browser cannot display its native name.
      }
    }
    select.value = jackal.language;
    select.parentElement.hidden = options.length < 2;
    select.addEventListener('change', () => {
      const target = new URL(location.href);
      if (select.value === 'en') target.searchParams.delete('lng');
      else target.searchParams.set('lng', select.value);
      location.assign(target);
    });
  }

  async function initialize() {
    if (!globalThis.i18next) return;
    const resources = { en: { translation: english } };
    if (requested && requested.value !== 'en') {
      const [site, theme] = await Promise.all([load(requested.dataset.site), load(requested.dataset.theme)]);
      if (requested.dataset.site ? site : theme) {
        jackal.language = requested.value;
        resources[jackal.language] = { translation: { ...site, jackal: theme ?? {} } };
      }
    }
    const i18n = globalThis.i18next.createInstance();
    await i18n.init({
      resources, lng: jackal.language, fallbackLng: 'en', load: 'currentOnly',
      returnEmptyString: false, interpolation: { escapeValue: false },
    });
    // Values are plain text, including interpolated application data.
    jackal.t = (key, values = {}) => i18n.t(key, { replace: values, count: values.count });
    if (jackal.language !== 'en' && requested.dataset.site) {
      document.documentElement.lang = jackal.language;
      document.documentElement.dir = i18n.dir();
    }
    translate(i18n);
    setupSelector();
  }

  jackal.ready = initialize();
})();
