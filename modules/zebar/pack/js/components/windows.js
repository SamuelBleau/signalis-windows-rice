// Fenêtres ouvertes affichées comme des cases d'inventaire.
import { h, render } from '../dom.js';
import { config } from '../config.js';

// Libellé court en allemand pour quelques applications connues, sinon le nom du processus.
const NAMES = {
  windowsterminal: 'TERMINAL', explorer: 'DATEIEN', code: 'CODE',
  firefox: 'BROWSER', chrome: 'BROWSER', msedge: 'BROWSER', opera: 'BROWSER',
  discord: 'FUNK', spotify: 'MUSIK', steam: 'SPIELE', teams: 'FUNK',
};

const label = w => NAMES[w.processName?.toLowerCase()] ?? (w.processName ?? '?').toUpperCase().slice(0, 8);

export function windows(root, { glazewm }) {
  if (!glazewm) return;
  const list = glazewm.allWindows.slice(0, config.maxSlots);
  const key = list.map(w => `${w.id}:${w.hasFocus}`).join(',');
  render(root, key, () => {
    const slots = list.map(w =>
      h('button', {
        class: `slot${w.hasFocus ? ' slot--active' : ''}`,
        title: w.title,
        onclick: () => glazewm.runCommand(`focus --container-id ${w.id}`),
      }, h('span', { class: 'slot__label' }, label(w))),
    );
    const empty = Math.max(0, Math.min(2, config.maxSlots - list.length));
    for (let i = 0; i < empty; i++) slots.push(h('span', { class: 'slot slot--empty', 'aria-hidden': true }));
    return h('div', { class: 'slots' }, slots);
  });
}
