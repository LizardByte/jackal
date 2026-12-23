(() => {
  const selector = 'input[type="search"]:not([readonly], [data-no-clear])';

  function prepare(input) {
    if (!input.matches?.(selector) || input.closest('.jackal-search-field')) return;
    const focused = document.activeElement === input;
    const field = document.createElement('span');
    field.className = 'jackal-search-field';
    const button = document.createElement('button');
    button.type = 'button';
    button.className = 'jackal-clear-search';
    button.setAttribute('aria-label', 'Clear search');
    button.textContent = '×';
    input.before(field);
    field.append(input, button);
    if (focused) input.focus({ preventScroll: true });

    function update() {
      button.hidden = !input.value || input.disabled;
    }
    function clear() {
      input.value = '';
      input.focus({ preventScroll: true });
      input.dispatchEvent(new Event('input', { bubbles: true }));
    }
    input.addEventListener('input', update);
    input.addEventListener('focus', update);
    input.addEventListener('keydown', event => {
      if (event.key !== 'Escape' || !input.value || event.isComposing) return;
      event.preventDefault();
      clear();
    });
    button.addEventListener('click', clear);
    input.form?.addEventListener('reset', () => requestAnimationFrame(update));
    update();
  }

  // Enhance filters created later by table widgets as well as server-rendered fields.
  document.querySelectorAll(selector).forEach(prepare);
  document.addEventListener('focusin', event => prepare(event.target));
  document.addEventListener('input', event => prepare(event.target));
})();
