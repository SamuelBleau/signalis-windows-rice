// Faux Zebar pour prévisualiser la barre dans un navigateur, sans Windows ni Zebar.
// Utilisé uniquement par preview.html (jamais installé).
const now = () => new Date();
let cpuUsage = 18;

const windows = [
  { id: 'a', processName: 'WindowsTerminal', title: 'elster@penrose: ~', hasFocus: true },
  { id: 'b', processName: 'explorer', title: 'Dokumente', hasFocus: false },
  { id: 'c', processName: 'firefox', title: 'Signalis wiki', hasFocus: false },
  { id: 'd', processName: 'Discord', title: 'Discord', hasFocus: false },
];

const dot = c => `data:image/svg+xml,${encodeURIComponent(`<svg xmlns="http://www.w3.org/2000/svg" viewBox="0 0 16 16"><rect x="3" y="3" width="10" height="10" fill="${c}"/></svg>`)}`;

function snapshot() {
  return {
    glazewm: {
      allWindows: windows,
      // ?fullscreen dans l'URL simule une fenêtre active en plein écran.
      focusedContainer: {
        ...windows.find(w => w.hasFocus), type: 'window',
        state: { type: new URLSearchParams(location.search).has('fullscreen') ? 'fullscreen' : 'floating', maximized: false },
      },
      runCommand: async cmd => {
        const id = cmd.split(' ').pop();
        windows.forEach(w => (w.hasFocus = w.id === id));
        emit();
      },
    },
    date: { new: now() },
    cpu: { usage: cpuUsage },
    memory: { usage: 47 },
    battery: { chargePercent: 86, state: new URLSearchParams(location.search).has('battery') ? 'discharging' : 'charging' },
    host: { hostname: 'PENROSE-512', uptime: 4 * 3600e3 + 17 * 60e3 },
    systray: {
      icons: [
        { id: '1', iconHash: '1', iconUrl: dot('#A89C86'), tooltip: 'Volume' },
        { id: '2', iconHash: '2', iconUrl: dot('#6B6052'), tooltip: 'Réseau' },
      ],
      onLeftClick: async () => {}, onRightClick: async () => {},
      onHoverEnter: async () => {}, onHoverLeave: async () => {},
    },
  };
}

const listeners = [];
let output = snapshot();
function emit() { output = snapshot(); listeners.forEach(l => l()); }

setInterval(() => {
  cpuUsage = Math.max(3, Math.min(97, cpuUsage + (Math.random() - 0.45) * 30));
  emit();
}, 2000);

export function createProviderGroup() {
  return {
    get outputMap() { return output; },
    onOutput: fn => listeners.push(fn),
  };
}

// Fenêtre du widget : en aperçu, cacher = masquer le corps de la page.
export function currentWidget() {
  return {
    tauriWindow: {
      hide: async () => { document.body.style.visibility = 'hidden'; },
      show: async () => { document.body.style.visibility = ''; },
    },
  };
}
