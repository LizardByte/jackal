// Keep matching sets in sync so readers only need to pick their platform once.
const groups = new Map();
document.querySelectorAll('.jackal-tabs > [role="tablist"]').forEach((list) => {
  const tabs = Array.from(list.querySelectorAll('[role="tab"]'));
  const key = JSON.stringify(tabs.map(tab => tab.dataset.tabName));
  if (!groups.has(key)) groups.set(key, []);
  const group = groups.get(key);
  const show = index => tabs.forEach((tab, position) => {
    const selected = position === index;
    tab.tabIndex = selected ? 0 : -1;
    tab.setAttribute('aria-selected', String(selected));
    document.getElementById(tab.getAttribute('aria-controls')).hidden = !selected;
  });
  group.push(show);
  show(0);

  tabs.forEach((tab, index) => {
    const select = position => group.forEach(update => update(position));
    tab.addEventListener('click', () => select(index));
    tab.addEventListener('keydown', event => {
      let next;
      switch (event.key) {
        case 'ArrowLeft': next = (index + tabs.length - 1) % tabs.length; break;
        case 'ArrowRight': next = (index + 1) % tabs.length; break;
        case 'Home': next = 0; break;
        case 'End': next = tabs.length - 1; break;
        default: return;
      }
      event.preventDefault();
      select(next);
      tabs[next].focus();
    });
  });
});
