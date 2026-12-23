(() => {
  const dialog = document.querySelector('.jackal-lightbox');
  if (!dialog?.showModal) return;

  const title = dialog.querySelector('strong');
  const image = dialog.querySelector('img');
  const caption = dialog.querySelector('figcaption');
  const previous = dialog.querySelector('[data-previous]');
  const next = dialog.querySelector('[data-next]');
  const counter = dialog.querySelector('output');
  let links = [];
  let index = 0;

  function show(position) {
    index = (position + links.length) % links.length;
    const link = links[index];
    const dark = document.documentElement.dataset.theme === 'dark';
    image.alt = link.querySelector('img')?.alt || '';
    image.src = dark && link.dataset.darkSrc ? link.dataset.darkSrc : link.href;
    caption.textContent = link.dataset.caption || '';
    caption.hidden = !caption.textContent;
    counter.value = `${index + 1} / ${links.length}`;
  }

  // Read links when opened so asynchronously populated galleries work too.
  document.addEventListener('click', event => {
    if (event.defaultPrevented || event.button || event.metaKey || event.ctrlKey || event.shiftKey || event.altKey) return;
    const link = event.target.closest('[data-jackal-gallery] > a[href]');
    if (!link?.querySelector('img')) return;

    event.preventDefault();
    const gallery = link.parentElement;
    links = Array.from(gallery.querySelectorAll(':scope > a[href]'));
    title.textContent = gallery.dataset.jackalGallery || 'Screenshots';
    previous.hidden = links.length === 1;
    next.hidden = links.length === 1;
    show(links.indexOf(link));
    dialog.showModal();
  });

  previous.addEventListener('click', () => show(index - 1));
  next.addEventListener('click', () => show(index + 1));
  dialog.addEventListener('keydown', event => {
    if (event.key === 'ArrowLeft' || event.key === 'ArrowRight') {
      event.preventDefault();
      show(index + (event.key === 'ArrowRight' ? 1 : -1));
    }
  });
  dialog.addEventListener('click', event => {
    if (event.target !== dialog) return;
    const box = dialog.getBoundingClientRect();
    if (event.clientX < box.left || event.clientX > box.right ||
        event.clientY < box.top || event.clientY > box.bottom) dialog.close();
  });
  dialog.addEventListener('close', () => {
    image.removeAttribute('src');
    links = [];
  });
})();
