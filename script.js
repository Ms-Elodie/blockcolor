const tabs = [...document.querySelectorAll('.tab')];
const panels = [...document.querySelectorAll('.panel')];
function openTab(name) {
  const tab = tabs.find(item => item.dataset.tab === name);
  if (!tab) return;
  tabs.forEach(item => {
    const selected = item === tab;
    item.classList.toggle('active', selected);
    item.setAttribute('aria-selected', String(selected));
    item.tabIndex = selected ? 0 : -1;
  });
  panels.forEach(panel => { panel.hidden = panel.id !== `panel-${name}`; });
  if (window.matchMedia('(max-width: 600px)').matches) tab.scrollIntoView({block:'nearest',inline:'center',behavior:'smooth'});
}
tabs.forEach((tab, index) => {
  tab.addEventListener('click', () => openTab(tab.dataset.tab));
  tab.addEventListener('keydown', event => {
    if (!['ArrowRight','ArrowLeft','Home','End'].includes(event.key)) return;
    event.preventDefault();
    let next = index;
    if (event.key === 'ArrowRight') next = (index + 1) % tabs.length;
    if (event.key === 'ArrowLeft') next = (index - 1 + tabs.length) % tabs.length;
    if (event.key === 'Home') next = 0;
    if (event.key === 'End') next = tabs.length - 1;
    tabs[next].focus(); openTab(tabs[next].dataset.tab);
  });
});
document.querySelectorAll('[data-open-tab]').forEach(button => button.addEventListener('click', () => {
  openTab(button.dataset.openTab);
  document.querySelector('.explore').scrollIntoView({behavior:'smooth'});
}));

// FR / EN toggle, with translations kept in one small dictionary.
const translations = {
  en: {
    heroKicker:'✦ A LIVING VOXEL UNIVERSE', heroTitle:'A world to<br><em>live and create.</em>', heroText:'Build, explore, customize your character and discover the little activities that bring BlockColor to life.', explore:'What would you like to discover?', guide:'THE WORLD GUIDE', exploreText:'Choose a world to see its screenshots and related features.',
    tabs:['🌸 The world','🐱 Character','📱 Phone','🏡 Village life','🎮 Activities'],
    panels:[
      ['EXPLORATION & BUILDING','A colorful village','Discover a village made of pastel houses, decorated streets and vehicles on the move. The scenery stretches beneath a bright blue sky, with a sun and little clouds.',['Voxel village','Pastel houses','Roads & cars','Animated sky']],
      ['CUSTOMIZATION','Create a character of your own','The editor lets you browse several customization categories: hairstyle, hat, glasses, ears and tail. The settings are presented directly in the game interface.',['Hairstyle','Hats','Glasses','Ears & tail']],
      ['EVERYDAY TOOLS','The phone at the heart of the game','An in-game phone brings apps and shortcuts together. The screenshot shows palettes, messages, contacts, GPS, maps, appearance, vehicles, animals, building, decorations, letters, weather, settings, music and mini-games.',['Apps','Customization','Navigation','Mini-games']],
      ['RESIDENTS & COMPANIONS','A village full of residents','Meet the villagers and the mayor, then find the animals sharing their environment. The screenshots show several characters, as well as dogs and cats in the village streets.',['Villagers','Mayor','Dogs','Cats']],
      ['GAMES & EXPRESSIONS','Activities to enjoy','Express yourself with sprays and dances, or start a game of Tetris from the phone. The screenshots reveal expressive icons, dancing characters and the mini-game interface.',['Sprays','Dances','Emotions','Tetris']]
    ],
    galleryKicker:'IN PICTURES',galleryTitle:'A glimpse of BlockColor',galleryText:'Explore all eight screenshots showing different sides of the project.',closeKicker:'FOLLOW THE PROJECT',closeTitle:'BlockColor keeps growing.',closeText:'Find the source code and project updates on GitHub.',closeLink:'Open GitHub repository ↗',footer:'A voxel universe to explore, build and share.'
  }
};
let english = false;
document.getElementById('langSwitch').addEventListener('click', () => {
  english = !english;
  document.documentElement.lang = english ? 'en' : 'fr';
  document.getElementById('langSwitch').textContent = english ? 'FR' : 'EN';
  if (!english) { location.reload(); return; }
  const t = translations.en;
  document.querySelector('.hero .kicker').innerHTML = t.heroKicker;
  document.querySelector('.hero h1').innerHTML = t.heroTitle;
  document.querySelector('.hero-copy>p').textContent = t.heroText;
  document.querySelector('.section-heading .kicker').textContent = t.guide;
  document.querySelector('#explore-title').textContent = t.explore;
  document.querySelector('.explore .section-heading>p').textContent = t.exploreText;
  tabs.forEach((tab,i) => tab.textContent = t.tabs[i]);
  panels.forEach((panel,i) => {
    const d=t.panels[i], copy=panel.querySelector('.panel-copy');
    copy.querySelector('.eyebrow').textContent=d[0]; copy.querySelector('h3').textContent=d[1]; copy.querySelector('p').textContent=d[2];
    copy.querySelector('.chips').innerHTML=d[3].map(x=>`<span>${x}</span>`).join('');
  });
  const headings=document.querySelectorAll('.gallery-section .section-heading');
  headings[0].querySelector('.kicker').textContent=t.galleryKicker; headings[0].querySelector('h2').textContent=t.galleryTitle; headings[0].querySelector('p').textContent=t.galleryText;
  document.querySelector('.closing .kicker').textContent=t.closeKicker; document.querySelector('.closing h2').textContent=t.closeTitle; document.querySelector('.closing p').textContent=t.closeText; document.querySelector('.closing>a').textContent=t.closeLink;
  document.querySelector('footer span:nth-child(2)').textContent=t.footer;
});

const dialog = document.getElementById('lightbox');
const lightboxImage = document.getElementById('lightboxImage');
document.querySelectorAll('.gallery-card').forEach(card => card.addEventListener('click', () => {
  lightboxImage.src = `./assets/${card.dataset.image}`;
  lightboxImage.alt = card.querySelector('img').alt;
  document.getElementById('lightboxCaption').textContent = card.dataset.caption;
  dialog.showModal();
}));
document.querySelector('.close-lightbox').addEventListener('click', () => dialog.close());
dialog.addEventListener('click', event => { if (event.target === dialog) dialog.close(); });
