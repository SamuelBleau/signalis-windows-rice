// Zone de notification Windows (icônes des applications en arrière-plan).
import { h, render } from '../dom.js';

export function tray(root, { systray }) {
  if (!systray) return;
  const key = systray.icons.map(i => `${i.id}:${i.iconHash}`).join(',');
  render(root, key, () =>
    h('div', { class: 'tray' },
      systray.icons.map(icon =>
        h('button', {
          class: 'tray__icon',
          title: icon.tooltip,
          onclick: () => systray.onLeftClick(icon.id),
          oncontextmenu: e => { e.preventDefault(); systray.onRightClick(icon.id); },
          onmouseenter: () => systray.onHoverEnter(icon.id),
          onmouseleave: () => systray.onHoverLeave(icon.id),
        }, h('img', { src: icon.iconUrl, alt: '' })),
      ),
    ),
  );
}
