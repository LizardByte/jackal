(() => {
  const { measurementId, container, beacon, matomo, siteId } = document.currentScript.dataset;

  function load(url) {
    const script = document.createElement('script');
    script.src = url.href;
    script.async = true;
    document.head.append(script);
  }

  if (/^G-[A-Z0-9]+$/u.test(measurementId)) {
    window.dataLayer ??= [];
    function tag() {
      window.dataLayer.push(arguments);
    }
    tag('js', new Date());
    tag('config', measurementId);
    load(new URL('https://www.googletagmanager.com/gtag/js?id=' + measurementId));
  }
  if (/^GTM-[A-Z0-9]+$/u.test(container)) {
    window.dataLayer ??= [];
    window.dataLayer.push({ 'gtm.start': Date.now(), event: 'gtm.js' });
    load(new URL('https://www.googletagmanager.com/gtm.js?id=' + container));
  }
  if (/^[a-f0-9]{32}$/iu.test(beacon)) {
    load(new URL('https://static.cloudflareinsights.com/beacon.min.js?token=' + beacon));
  }
  if (matomo && /^[1-9]\d*$/u.test(siteId)) {
    const address = matomo.includes('://') ? matomo : 'https://' + matomo;
    if (!URL.canParse(address)) return;
    const base = new URL(address);
    if (base.protocol !== 'https:' || base.username || base.password) return;
    if (!base.pathname.endsWith('/')) base.pathname += '/';
    window._paq ??= [];
    window._paq.push(['setTrackerUrl', new URL('matomo.php', base).href]);
    window._paq.push(['setSiteId', siteId]);
    window._paq.push(['trackPageView']);
    window._paq.push(['enableLinkTracking']);
    load(new URL('matomo.js', base));
  }
})();
