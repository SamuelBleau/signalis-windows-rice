// Petit utilitaire DOM : pas de framework, pas d'étape de build.

/**
 * Crée un élément : h('div', { class: 'x', onclick: fn }, 'texte', enfant)
 */
export function h(tag, props = {}, ...children) {
  const el = document.createElement(tag);
  for (const [key, value] of Object.entries(props)) {
    if (value == null || value === false) continue;
    if (key.startsWith('on')) el.addEventListener(key.slice(2), value);
    else if (key === 'class') el.className = value;
    else el.setAttribute(key, value === true ? '' : value);
  }
  el.append(...children.flat().filter(c => c != null && c !== false));
  return el;
}

export function svg(tag, attrs = {}) {
  const el = document.createElementNS('http://www.w3.org/2000/svg', tag);
  for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v);
  return el;
}

/** Remplace le contenu d'un conteneur seulement si la « clé » a changé. */
export function render(root, key, build) {
  if (root.dataset.key === key) return;
  root.dataset.key = key;
  root.replaceChildren(build());
}
