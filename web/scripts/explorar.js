// Vista "Mapa": Puntos Verdes fijos y móviles con horarios, y contenedores cercanos.
import { api } from './api.js';
import { estado, esc, nombreLindo, franja, diaHoy, leafletDisponible } from './util.js';
import { capaBase } from './ruta.js';

const $ = sel => document.querySelector(sel);
const ZOOM_CONTENEDORES = 15;

let mapa = null, puntos = null;
const capas = {};
const marcadorPorClave = new Map();

export async function mostrarExplorar() {
  if (mapa) { mapa.invalidateSize(); return; }
  const selDia = $('#dia-explorar');
  selDia.innerHTML = estado.info.dias.map(d => `<option value="${d.id}">${esc(d.label)}${d.id === diaHoy() ? ' (hoy)' : ''}</option>`).join('');
  selDia.value = String(diaHoy());
  selDia.addEventListener('change', pintarLista);

  try {
    puntos = await api.puntos();
  } catch (e) {
    $('#lista-puntos').innerHTML = `<li class="error">${esc(e.message)}</li>`;
    return;
  }
  pintarLista();

  if (!leafletDisponible()) {
    $('#mapa-explorar').innerHTML = `<p class="aviso" style="margin:1rem">No se pudo cargar el mapa (hace falta internet). La lista de la izquierda igual muestra los horarios.</p>`;
    return;
  }

  mapa = L.map('mapa-explorar').setView([-34.6118, -58.4473], 12);
  capaBase().addTo(mapa);
  for (const k of ['fijos', 'moviles', 'verde', 'negro']) capas[k] = L.layerGroup();

  for (const p of puntos.fijos) agregarPunto(p, 'fijos', '#E8B100', 'Punto Verde');
  for (const p of puntos.moviles) agregarPunto(p, 'moviles', '#C47A00', `Punto Verde Móvil (comuna ${p.comuna})`);

  $('#capas').addEventListener('change', aplicarCapas);
  aplicarCapas();
  let t = null;
  mapa.on('moveend', () => { clearTimeout(t); t = setTimeout(cargarContenedores, 250); });
}

function agregarPunto(p, capa, color, tipo) {
  const m = L.circleMarker([p.lat, p.lon], {
    radius: 9, color: '#1C2420', weight: 2, fillColor: color, fillOpacity: 1,
  }).bindPopup(popupPunto(p, tipo));
  m.addTo(capas[capa]);
  marcadorPorClave.set(`${capa}:${p.nombre}`, m);
}

function popupPunto(p, tipo) {
  const filas = p.horarios
    .sort((a, b) => a.num - b.num)
    .map(h => `${esc(h.dia_label)}: ${franja(h.desde, h.hasta)}`).join('<br>');
  return `<h4>${esc(nombreLindo(p.nombre))}</h4><em>${esc(tipo)}</em><br>${filas || 'Sin horario cargado'}`;
}

function aplicarCapas() {
  document.querySelectorAll('#capas input').forEach(i => {
    const c = capas[i.value];
    if (i.checked) c.addTo(mapa); else c.remove();
  });
  cargarContenedores();
}

async function cargarContenedores() {
  if (!mapa) return;
  const zoomOk = mapa.getZoom() >= ZOOM_CONTENEDORES;
  $('#nota-zoom').hidden = zoomOk;
  for (const tipo of ['verde', 'negro']) {
    capas[tipo].clearLayers();
    const activo = document.querySelector(`#capas input[value="${tipo}"]`).checked;
    if (!zoomOk || !activo) continue;
    const c = mapa.getCenter();
    try {
      const lista = await api.cercanos(c.lat, c.lng, tipo, 200);
      const color = tipo === 'verde' ? '#1B7343' : '#2A2F33';
      for (const p of lista) {
        L.circleMarker([p.lat, p.lon], { radius: 5, color: '#fff', weight: 1.5, fillColor: color, fillOpacity: 1 })
          .bindPopup(`<h4>${esc(nombreLindo(p.nombre))}</h4>Contenedor ${tipo === 'verde' ? 'verde: reciclables, las 24 h' : 'negro: húmedos, de domingo a viernes de 19 a 21 h'}`)
          .addTo(capas[tipo]);
      }
    } catch { /* el aviso general ya informa si el servidor no responde */ }
  }
}

function pintarLista() {
  if (!puntos) return;
  const dia = Number($('#dia-explorar').value);
  const ahora = new Date().getHours();
  const filas = [
    ...puntos.fijos.map(p => ({ p, capa: 'fijos', clase: 'c-punto', tipo: 'Punto Verde' })),
    ...puntos.moviles.map(p => ({ p, capa: 'moviles', clase: 'c-movil', tipo: 'Punto Verde Móvil' })),
  ].map(f => ({ ...f, h: f.p.horarios.find(h => h.num === dia) }))
    .sort((a, b) => (!!b.h - !!a.h) || a.p.nombre.localeCompare(b.p.nombre, 'es'));

  $('#lista-puntos').innerHTML = filas.map(({ p, capa, clase, tipo, h }) => {
    const abiertoAhora = h && dia === diaHoy() && h.desde <= ahora && ahora < h.hasta;
    return `<li><button type="button" class="${h ? '' : 'cerrado'}" data-clave="${esc(`${capa}:${p.nombre}`)}">
      <i class="punto ${clase}" aria-hidden="true"></i>
      <span><span class="nombre">${esc(nombreLindo(p.nombre))}</span><span class="sr">, ${tipo}</span></span>
      <span class="franja">${h ? `${abiertoAhora ? 'Abierto, ' : ''}${h.desde} a ${h.hasta} h` : 'Cerrado'}</span>
    </button></li>`;
  }).join('');
  $('#lista-puntos').onclick = e => {
    const b = e.target.closest('button[data-clave]');
    const m = b && marcadorPorClave.get(b.dataset.clave);
    if (!m || !mapa) return;
    const capa = b.dataset.clave.split(':')[0];
    if (!mapa.hasLayer(capas[capa])) {
      document.querySelector(`#capas input[value="${capa}"]`).checked = true;
      capas[capa].addTo(mapa);
    }
    mapa.flyTo(m.getLatLng(), 16, { duration: matchMedia('(prefers-reduced-motion: reduce)').matches ? 0 : 0.8 });
    m.openPopup();
  };
}
