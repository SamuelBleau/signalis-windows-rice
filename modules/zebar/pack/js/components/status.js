// Moniteur de statut : CPU en tracé ECG, RAM en pourcentage. Ambre, rouge au-delà du seuil.
import { h, svg, render } from '../dom.js';
import { config } from '../config.js';

const history = [];
let lastSample = 0;

function ecg(values) {
  const w = 72, hgt = 20, n = config.ecgSamples;
  const step = w / (n - 1);
  const pts = values.map((v, i) => {
    const x = (n - values.length + i) * step;
    const y = hgt - 2 - (v / 100) * (hgt - 4);
    return `${x.toFixed(1)},${y.toFixed(1)}`;
  });
  const line = svg('svg', { viewBox: `0 0 ${w} ${hgt}`, class: 'ecg', 'aria-hidden': 'true' });
  line.append(svg('polyline', { points: pts.join(' ') }));
  return line;
}

export function status(root, { cpu, memory }) {
  // Une mesure toutes les ~2 s, même si d'autres providers déclenchent une mise à jour.
  const now = Date.now();
  if (cpu && now - lastSample >= 1900) {
    lastSample = now;
    // Au démarrage, une ligne plate pour que le tracé soit visible tout de suite.
    if (!history.length) history.push(...Array(config.ecgSamples - 1).fill(cpu.usage));
    history.push(cpu.usage);
    if (history.length > config.ecgSamples) history.shift();
  }
  const cpuPct = Math.round(cpu?.usage ?? 0);
  const ramPct = Math.round(memory?.usage ?? 0);
  const hot = v => (v >= config.thresholds.warn ? ' status--hot' : '');
  render(root, `${history.join(',')}|${ramPct}`, () =>
    h('div', { class: 'status' },
      h('span', { class: `status__item${hot(cpuPct)}`, title: `CPU ${cpuPct}%` },
        h('span', { class: 'tag' }, 'CPU'), ecg(history)),
      h('span', { class: `status__item${hot(ramPct)}` },
        h('span', { class: 'tag' }, 'RAM'), `${ramPct}%`),
    ),
  );
}
