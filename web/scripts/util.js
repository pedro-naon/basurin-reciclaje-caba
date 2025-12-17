// Utilidades compartidas por las vistas

export const estado = {
  info: null,
  residuos: [],
  residuoPorId: new Map(),
  objetos: [],
  ultimoPlan: null,
};

export const ICONOS = {
  plastico: '🧴', vidrio: '🍾', papel: '📄', carton: '📦', metal: '🥫',
  organico: '🍎', raee: '📱', pilas: '🔋', textil: '👕', madera: '🪑',
  caucho: '🚗', ceramica: '🍽️', compuesto: '🧃', aceite: '🍳',
  telgopor: '🥡', no_reciclable: '🗑️',
};
export const icono = clave => ICONOS[clave] ?? '♻️';

// color (decidido por el motor) -> clase CSS
export const claseColor = color => `c-${color ?? 'verde'}`;

// subtipo de instalación -> clase CSS
export const claseSubtipo = sub => ({
  contenedor_verde: 'c-verde',
  contenedor_negro: 'c-negro',
  punto_verde_fijo: 'c-punto',
  punto_verde_movil: 'c-movil',
}[sub] ?? 'c-verde');

export function esc(s) {
  return String(s ?? '').replace(/[&<>"']/g, c => ({
    '&': '&amp;', '<': '&lt;', '>': '&gt;', '"': '&quot;', "'": '&#39;',
  }[c]));
}

export const normalizar = s => String(s ?? '')
  .normalize('NFD').replace(/\p{Diacritic}/gu, '').toLowerCase().trim();

const MENORES = new Set(['de', 'del', 'la', 'las', 'los', 'y', 'e', 'el', 'en', 'a']);
// "PLAZA 1º DE MAYO" -> "Plaza 1º de Mayo"
export function nombreLindo(s) {
  return String(s ?? '').toLowerCase().split(/(\s+)/)
    .map((w, i) => (i > 0 && MENORES.has(w)) ? w : w.replace(/^(\p{L})/u, c => c.toUpperCase()))
    .join('');
}

const fmtNum = (x, dec = 1) => Number(x).toLocaleString('es-AR', { maximumFractionDigits: dec, minimumFractionDigits: 0 });
export const km = x => `${fmtNum(x, x < 10 ? 2 : 1)} km`;
export const entero = x => Number(x).toLocaleString('es-AR');
export const hhmm = minutos => {
  const h = Math.floor(minutos / 60) % 24, m = Math.round(minutos % 60);
  return `${String(h).padStart(2, '0')}:${String(m).padStart(2, '0')}`;
};
export const franja = (desde, hasta) =>
  (desde === 0 && hasta === 24) ? 'las 24 h' : `de ${desde} a ${hasta} h`;

// JS: 0 = domingo; Prolog: 1 = lunes ... 7 = domingo
export const diaHoy = () => ((new Date().getDay() + 6) % 7) + 1;

export const guardar = (clave, valor) => {
  try { localStorage.setItem(`basurin.${clave}`, JSON.stringify(valor)); } catch { /* modo privado */ }
};
export const recuperar = (clave, defecto) => {
  try { return JSON.parse(localStorage.getItem(`basurin.${clave}`)) ?? defecto; } catch { return defecto; }
};

export const leafletDisponible = () => typeof window.L !== 'undefined';

// Límites aproximados de CABA
export const enCABA = (lat, lon) => lat > -34.71 && lat < -34.52 && lon > -58.54 && lon < -58.33;

export function linkGoogleMaps(origen, destino, intermedios = []) {
  const p = new URLSearchParams({
    api: '1',
    origin: `${origen.lat},${origen.lon}`,
    destination: `${destino.lat},${destino.lon}`,
    travelmode: 'walking',
  });
  if (intermedios.length) p.set('waypoints', intermedios.map(w => `${w.lat},${w.lon}`).join('|'));
  return `https://www.google.com/maps/dir/?${p}`;
}
