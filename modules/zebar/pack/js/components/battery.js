// Batterie. Marque aussi <body> en mode économe quand le PC n'est pas sur secteur.
import { h, render } from '../dom.js';

export function battery(root, { battery: b }) {
  if (!b) { root.replaceChildren(); return; }
  const onBattery = b.state === 'discharging';
  document.body.classList.toggle('on-battery', onBattery);
  const pct = Math.round(b.chargePercent);
  render(root, `${pct}|${b.state}`, () =>
    h('span', { class: `status__item${pct <= 20 && onBattery ? ' status--hot' : ''}` },
      h('span', { class: 'tag' }, onBattery ? 'AKKU' : 'NETZ'), `${pct}%`),
  );
}
