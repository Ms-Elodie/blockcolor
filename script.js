const tabs = [...document.querySelectorAll('.tab')];
const panels = [...document.querySelectorAll('.feature-panel')];
tabs.forEach(tab => {
  tab.addEventListener('click', () => {
    const target = tab.dataset.tab;
    tabs.forEach(item => {
      const selected = item === tab;
      item.classList.toggle('active', selected);
      item.setAttribute('aria-selected', String(selected));
      item.tabIndex = selected ? 0 : -1;
    });
    panels.forEach(panel => {
      const selected = panel.id === `panel-${target}`;
      panel.hidden = !selected;
      panel.classList.toggle('hidden', !selected);
    });
  });
});
tabs.forEach((tab, index) => {
  tab.addEventListener('keydown', event => {
    if (!['ArrowRight','ArrowLeft','Home','End'].includes(event.key)) return;
    event.preventDefault();
    let next = index;
    if (event.key === 'ArrowRight') next = (index + 1) % tabs.length;
    if (event.key === 'ArrowLeft') next = (index - 1 + tabs.length) % tabs.length;
    if (event.key === 'Home') next = 0;
    if (event.key === 'End') next = tabs.length - 1;
    tabs[next].focus();
    tabs[next].click();
  });
});
let english = false;
document.getElementById('langSwitch').addEventListener('click', () => {
  english = !english;
  document.documentElement.lang = english ? 'en' : 'fr';
  document.getElementById('langSwitch').textContent = english ? 'FR' : 'EN';
  document.querySelectorAll('[data-fr][data-en]').forEach(element => {
    element.innerHTML = english ? element.dataset.en : element.dataset.fr;
  });
});
