// The count could also come from an API after the page has loaded.
globalThis.jackal.ready.then(() => {
  if (globalThis.jackal.t) {
    document.getElementById('note-count').textContent = globalThis.jackal.t('notes.total', { count: 3 });
  }
});
