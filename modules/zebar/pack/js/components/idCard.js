// Carte d'identité de la Replika. Un clic alterne entre l'identité et le temps de fonctionnement.
import { h, render } from '../dom.js';
import { config } from '../config.js';

let showUptime = false;

function formatUptime(ms) {
  const m = Math.floor(ms / 60000);
  return `${String(Math.floor(m / 60)).padStart(2, '0')}h${String(m % 60).padStart(2, '0')}`;
}

export function idCard(root, { host }) {
  const label = showUptime && host
    ? `LAUFZEIT ${formatUptime(host.uptime)}`
    : config.identity.code;
  render(root, `${label}|${showUptime}`, () =>
    h('button', {
      class: 'id-card',
      title: host?.hostname ?? '',
      onclick: () => { showUptime = !showUptime; idCard(root, { host }); },
    },
      h('span', { class: 'id-card__code' }, label),
      h('span', { class: 'id-card__kanji' }, config.identity.kanji),
    ),
  );
}
