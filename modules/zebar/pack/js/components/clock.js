// Horloge CRT : heure en grand, date en allemand.
import { h, render } from '../dom.js';

export function clock(root, { date }) {
  if (!date) return;
  const d = date.new;
  const time = d.toLocaleTimeString('fr-FR', { hour: '2-digit', minute: '2-digit' });
  const day = d.toLocaleDateString('de-DE', { weekday: 'short', day: '2-digit', month: '2-digit' }).toUpperCase()
    .replace(/^(\p{L}+)\.,?\s*/u, '$1 · ')
    .replace(/\.$/, '');
  render(root, `${time}|${day}`, () =>
    h('div', { class: 'clock' },
      h('span', { class: 'clock__time' }, time),
      h('span', { class: 'clock__date' }, day),
    ),
  );
}
