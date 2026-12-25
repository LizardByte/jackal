// The count could also come from an API after the page has loaded.
await globalThis.jackal.ready;
if (globalThis.jackal.t) {
  document.getElementById('note-count').textContent = globalThis.jackal.t('notes.total', { count: 3 });
}
