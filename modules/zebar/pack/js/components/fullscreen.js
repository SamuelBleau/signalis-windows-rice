// Plein écran. La barre reste au premier plan (zOrder top_most dans zpack.json),
// sauf quand la fenêtre active est en plein écran ou en plein écran fenêtré :
// elle se cache alors, et revient dès que la fenêtre quitte cet état ou perd le focus.
// Une fenêtre simplement agrandie (bouton « agrandir ») garde la barre.
import * as zebar from 'https://esm.sh/zebar@3.3';

let hidden = false;

export function fullscreen(_root, { glazewm }) {
  const focused = glazewm && glazewm.focusedContainer;
  const full = Boolean(
    focused && focused.type === 'window' && focused.state &&
    focused.state.type === 'fullscreen' && !focused.state.maximized,
  );
  if (full === hidden) return;
  hidden = full;
  const win = zebar.currentWidget().tauriWindow;
  (full ? win.hide() : win.show()).catch(err => console.error('[replika] fullscreen', err));
}
