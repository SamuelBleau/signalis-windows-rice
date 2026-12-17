// Point d'entrée de la barre. Chaque composant reçoit les données des providers Zebar
// et ne redessine que ce qui a changé.
import * as zebar from 'https://esm.sh/zebar@3.3';

import { idCard } from './components/idCard.js';
import { windows } from './components/windows.js';
import { clock } from './components/clock.js';
import { status } from './components/status.js';
import { battery } from './components/battery.js';
import { tray } from './components/tray.js';
import { fullscreen } from './components/fullscreen.js';

const providers = zebar.createProviderGroup({
  glazewm: { type: 'glazewm' },
  date: { type: 'date', refreshInterval: 1000 },
  cpu: { type: 'cpu', refreshInterval: 2000 },
  memory: { type: 'memory', refreshInterval: 5000 },
  battery: { type: 'battery', refreshInterval: 30000 },
  host: { type: 'host', refreshInterval: 60000 },
  systray: { type: 'systray' },
});

// Composant -> conteneur dans bar.html. Ajouter un composant = une ligne ici + un fichier.
const components = [
  [idCard, 'id-card'],
  [windows, 'windows'],
  [clock, 'clock'],
  [status, 'status'],
  [battery, 'battery'],
  [tray, 'tray'],
  [fullscreen, null], // pas d'élément : affiche ou cache toute la barre
];

function update() {
  const out = providers.outputMap;
  for (const [component, id] of components) {
    try {
      component(id && document.getElementById(id), out);
    } catch (err) {
      console.error(`[replika] ${id}`, err);
    }
  }
}

providers.onOutput(update);
update();
