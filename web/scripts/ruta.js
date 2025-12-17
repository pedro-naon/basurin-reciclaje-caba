// Vista "Recorrido": ubicación, día/hora, cálculo del plan y mapa.
import { api } from './api.js';
import {
  estado, esc, km, hhmm, franja, nombreLindo, claseSubtipo, diaHoy, guardar, recuperar,
  leafletDisponible, enCABA, linkGoogleMaps, icono,
} from './util.js';
import { obtenerBolsa, alCambiarBolsa } from './separar.js';

const $ = sel => document.querySelector(sel);
const OBELISCO = { lat: -34.6037, lon: -58.3816, etiqueta: 'Obelisco (ejemplo)' };

let mapa = null, capaRuta = null, marcadorCasa = null;
let origen = recuperar('origen', null);

export function iniciarRuta() {
  // Día y hora
  const selDia = $('#dia');
  selDia.innerHTML = estado.info.dias.map(d => `<option value="${d.id}">${esc(d.label)}</option>`).join('');
  selDia.value = String(diaHoy());
  const selHora = $('#hora');
  selHora.innerHTML = `<option value="">Cualquier hora</option>` +
    Array.from({ length: 24 }, (_, h) => `<option value="${h}">${String(h).padStart(2, '0')}:00</option>`).join('');
  selHora.value = String(new Date().getHours());
  selDia.addEventListener('change', () => {
    if (Number(selDia.value) !== diaHoy() && selHora.value !== '') selHora.value = '';
  });

  $('#mi-ubicacion').addEventListener('click', usarGeolocalizacion);
  $('#buscar-direccion').addEventListener('click', buscarDireccion);
  $('#direccion').addEventListener('keydown', e => { if (e.key === 'Enter') { e.preventDefault(); buscarDireccion(); } });
  $('#form-ruta').addEventListener('submit', e => { e.preventDefault(); calcular(); });

  const acciones = document.querySelector('.fila-acciones');
  const ejemplo = document.createElement('button');
  ejemplo.type = 'button'; ejemplo.className = 'boton-texto'; ejemplo.textContent = 'Probar desde el Obelisco';
  ejemplo.addEventListener('click', () => fijarOrigen(OBELISCO));
  acciones.append(ejemplo);

  pintarOrigen();
  alCambiarBolsa(() => { $('#resultado-ruta').innerHTML = ''; capaRuta?.clearLayers(); });
}

export function mostrarRuta() {
  if (!mapa) crearMapa();
  else mapa.invalidateSize();
  if (!obtenerBolsa().length) {
    $('#resultado-ruta').innerHTML = `<p class="aviso">Tu bolsa está vacía. <a href="#separar">Agregá lo que querés tirar</a> y volvé para armar el recorrido.</p>`;
  }
}

/* ------------------------------------------------------------ mapa */

function crearMapa() {
  const cont = $('#mapa-ruta');
  if (!leafletDisponible()) {
    cont.innerHTML = `<p class="aviso" style="margin:1rem">No se pudo cargar el mapa (hace falta internet para las imágenes del mapa). Igual podés usar "Probar desde el Obelisco" o tu ubicación, y el recorrido se calcula igual.</p>`;
    return;
  }
  mapa = L.map(cont, { zoomControl: true }).setView([-34.6037, -58.4416], 12);
  capaBase().addTo(mapa);
  capaRuta = L.layerGroup().addTo(mapa);
  mapa.on('click', e => fijarOrigen({ lat: e.latlng.lat, lon: e.latlng.lng, etiqueta: 'Punto elegido en el mapa' }));
  if (origen) pintarCasa();
}

export function capaBase() {
  return L.tileLayer('https://tile.openstreetmap.org/{z}/{x}/{y}.png', {
    maxZoom: 19,
    attribution: '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
  });
}

export function pin(clase, texto) {
  return L.divIcon({
    className: '', iconSize: [30, 30], iconAnchor: [15, 30], popupAnchor: [0, -28],
    html: `<div class="pin ${clase}"><span>${esc(texto)}</span></div>`,
  });
}

function pintarCasa() {
  if (!mapa || !origen) return;
  if (marcadorCasa) marcadorCasa.remove();
  marcadorCasa = L.marker([origen.lat, origen.lon], { icon: pin('casa', '⌂'), keyboard: false, zIndexOffset: 1000 })
    .addTo(mapa).bindPopup(`<h4>Salís desde acá</h4>${esc(origen.etiqueta ?? '')}`);
}

/* ------------------------------------------------------------ origen */

function fijarOrigen(o) {
  origen = o;
  guardar('origen', o);
  pintarOrigen();
  pintarCasa();
  mapa?.setView([o.lat, o.lon], Math.max(mapa.getZoom(), 15));
}

function pintarOrigen() {
  const p = $('#ubicacion-elegida');
  if (!origen) { p.textContent = 'Sin ubicación todavía.'; p.classList.remove('ok'); return; }
  const fuera = !enCABA(origen.lat, origen.lon);
  p.classList.toggle('ok', !fuera);
  p.textContent = `${origen.etiqueta ?? 'Ubicación'} (${origen.lat.toFixed(4)}, ${origen.lon.toFixed(4)})` +
    (fuera ? '. Ojo: está fuera de la Ciudad; Basurín sólo conoce los puntos de CABA.' : '');
}

function usarGeolocalizacion() {
  const p = $('#ubicacion-elegida');
  if (!navigator.geolocation) { p.textContent = 'Tu navegador no permite obtener la ubicación. Escribí una dirección o tocá el mapa.'; return; }
  p.textContent = 'Buscando tu ubicación…';
  navigator.geolocation.getCurrentPosition(
    pos => fijarOrigen({ lat: pos.coords.latitude, lon: pos.coords.longitude, etiqueta: 'Tu ubicación' }),
    () => { p.textContent = 'No se pudo obtener tu ubicación. Revisá el permiso del navegador, escribí una dirección o tocá el mapa.'; },
    { enableHighAccuracy: true, timeout: 10000 });
}

async function buscarDireccion() {
  const q = $('#direccion').value.trim();
  const p = $('#ubicacion-elegida');
  if (!q) { $('#direccion').focus(); return; }
  p.textContent = 'Buscando la dirección…';
  const params = new URLSearchParams({
    format: 'jsonv2', limit: '1', countrycodes: 'ar', bounded: '1',
    viewbox: '-58.54,-34.52,-58.33,-34.71', q: `${q}, Ciudad Autónoma de Buenos Aires`,
  });
  try {
    const r = await fetch(`https://nominatim.openstreetmap.org/search?${params}`, { headers: { 'Accept-Language': 'es' } });
    const [hit] = await r.json();
    if (!hit) { p.textContent = `No encontré "${q}" en CABA. Probá con calle y altura, por ejemplo "Av. Rivadavia 5000".`; return; }
    fijarOrigen({ lat: Number(hit.lat), lon: Number(hit.lon), etiqueta: q });
  } catch {
    p.textContent = 'No se pudo usar el buscador de direcciones (hace falta internet). Tocá el mapa o usá tu ubicación.';
  }
}

/* ------------------------------------------------------------ plan */

async function calcular() {
  const res = $('#resultado-ruta');
  const bolsa = obtenerBolsa();
  if (!bolsa.length) {
    res.innerHTML = `<p class="aviso">Tu bolsa está vacía. <a href="#separar">Agregá lo que querés tirar</a> primero.</p>`;
    return;
  }
  if (!origen) {
    res.innerHTML = `<p class="aviso">Falta saber desde dónde salís: escribí una dirección, usá tu ubicación o tocá el mapa.</p>`;
    $('#direccion').focus();
    return;
  }
  const boton = $('#calcular');
  boton.disabled = true; boton.textContent = 'Calculando…';
  const horaTxt = $('#hora').value;
  try {
    const plan = await api.plan({
      items: bolsa.map(b => ({ residuo: b.residuo, respuestas: b.respuestas })),
      lat: origen.lat, lon: origen.lon,
      dia: Number($('#dia').value),
      hora: horaTxt === '' ? null : Number(horaTxt),
    });
    estado.ultimoPlan = plan;
    pintarPlan(plan, bolsa);
    dibujarPlan(plan);
  } catch (e) {
    res.innerHTML = `<p class="error">${esc(e.message)}</p>`;
  } finally {
    boton.disabled = false; boton.textContent = 'Calcular recorrido';
  }
}

function chipHorario(p, hora) {
  if (!p.a_tiempo) return `<span class="chip tarde">Llegarías con el lugar cerrado</span>`;
  if (p.desde === 0 && p.hasta === 24) return `<span class="chip abierto">Abierto las 24 h</span>`;
  if (p.estado === 'abierto') return `<span class="chip abierto">Abierto ahora, hasta las ${p.hasta} h</span>`;
  if (p.estado === 'abre_mas_tarde') return `<span class="chip espera">Abre a las ${p.desde} h</span>`;
  return `<span class="chip">Ese día ${franja(p.desde, p.hasta)}</span>`;
}

function pintarPlan(plan, bolsa) {
  const res = $('#resultado-ruta');
  const html = [];
  const casa = { lat: origen.lat, lon: origen.lon };

  if (plan.pasos.length) {
    html.push(`<div class="resumen-ruta">
      <span><span class="cifra">${km(plan.resumen.km_total).replace(' km', '')}<small>km</small></span><span class="cifra-etiqueta">ida y vuelta</span></span>
      <span><span class="cifra">${plan.resumen.minutos_total}<small>min</small></span><span class="cifra-etiqueta">caminando</span></span>
      <span><span class="cifra">${plan.pasos.length}<small>${plan.pasos.length === 1 ? 'parada' : 'paradas'}</small></span><span class="cifra-etiqueta">en el orden óptimo</span></span>
    </div>`);

    if (plan.resumen.variante === 'reciclables_al_punto_verde') {
      html.push(`<p class="aviso reuso">Tus reciclables van al Punto Verde junto con lo demás: también los recibe y así te ahorrás una parada.</p>`);
    }

    const prev = [casa, ...plan.pasos.map(p => ({ lat: p.lat, lon: p.lon }))];
    html.push(`<ol class="pasos">${plan.pasos.map((p, i) => `
      <li class="paso ${claseSubtipo(p.subtipo)}">
        <h3>${esc(nombreLindo(p.nombre))}</h3>
        <p class="meta">${esc(p.tipo_label)}, a ${km(p.tramo_km)} (unos ${p.minutos} min)${p.llegada != null ? `. Llegada estimada: ${hhmm(p.llegada)}` : ''}</p>
        ${chipHorario(p, plan.resumen.hora)}
        <ul>${p.items.map(it => `<li>${esc(it.descripcion)}</li>`).join('')}</ul>
        <a href="${linkGoogleMaps(prev[i], p)}" target="_blank" rel="noopener">Cómo llegar caminando</a>
      </li>`).join('')}</ol>`);
    html.push(`<p><a class="boton" href="${linkGoogleMaps(casa, casa, plan.pasos)}" target="_blank" rel="noopener">Abrir el recorrido completo en Google Maps</a></p>`);
  }

  for (const pe of plan.pendientes) {
    const cuando = pe.proximo
      ? `El próximo día disponible es el ${pe.proximo.dia_label.toLowerCase()}, ${franja(pe.proximo.desde, pe.proximo.hasta)}.`
      : 'No hay instalaciones de ese tipo cargadas.';
    html.push(`<div class="aviso"><h3>Para otro momento: ${esc(pe.tipo_label.toLowerCase())}</h3>
      <p>No hay ${esc(pe.tipo_label.toLowerCase())} disponible ese día${plan.resumen.hora != null ? ' a partir de esa hora' : ''}. ${cuando}</p>
      <ul>${pe.items.map(it => `<li>${esc(it.descripcion)}</li>`).join('')}</ul></div>`);
  }

  if (plan.sin_ruta.length) {
    html.push(`<div class="aviso reuso"><h3>No hace falta llevarlos a un punto público</h3><ul>${
      plan.sin_ruta.map(s => {
        const b = bolsa[s.indice - 1];
        return `<li>${icono(s.clave)} <b>${esc(b?.nombre ?? s.label)}</b>: ${esc(s.titulo.toLowerCase())}. ${esc(s.preparacion)}</li>`;
      }).join('')}</ul></div>`);
  }

  if (!plan.pasos.length && !plan.pendientes.length && !plan.sin_ruta.length) {
    html.push(`<p class="aviso">No hay nada para llevar.</p>`);
  }

  const st = plan.stats;
  if (st.rutas_evaluadas > 0) {
    const mejora = st.km_greedy - plan.resumen.km_total;
    html.push(`<p class="algoritmo">Basurín probó <b>${st.rutas_evaluadas.toLocaleString('es-AR')}</b> recorridos posibles entre las ${st.candidatos_por_destino} instalaciones más cercanas de cada tipo (${st.variantes} ${st.variantes === 1 ? 'variante' : 'variantes'} de agrupamiento) en ${st.ms} ms. Sin esa poda habría que revisar <b>${st.fuerza_bruta.toLocaleString('es-AR')}</b>. ${
      mejora > 0.005
        ? `Ir siempre al punto más cercano habría sumado ${km(st.km_greedy)}: el óptimo ahorra ${km(mejora)}.`
        : mejora < -0.005
          ? `Ir siempre al punto más cercano sumaría ${km(st.km_greedy)}, pero en ese orden llegarías a algún lugar cerrado: este recorrido es el más corto que respeta los horarios.`
          : 'En este caso, ir siempre al punto más cercano da el mismo resultado que el óptimo.'
    } <a href="#como">Cómo funciona</a></p>`);
  }

  res.innerHTML = html.join('');
}

function dibujarPlan(plan) {
  if (!mapa) return;
  capaRuta.clearLayers();
  const puntos = [[origen.lat, origen.lon]];
  plan.pasos.forEach((p, i) => {
    L.marker([p.lat, p.lon], { icon: pin(claseSubtipo(p.subtipo), String(i + 1)) })
      .bindPopup(`<h4>${i + 1}. ${esc(nombreLindo(p.nombre))}</h4>${esc(p.tipo_label)}<br>${franja(p.desde, p.hasta)}<br>${p.items.map(it => esc(it.descripcion)).join(', ')}`)
      .addTo(capaRuta);
    puntos.push([p.lat, p.lon]);
  });
  if (plan.pasos.length) {
    puntos.push([origen.lat, origen.lon]);
    L.polyline(puntos, { color: '#1C2420', weight: 4, opacity: 0.8, dashArray: '8 8' }).addTo(capaRuta);
    mapa.fitBounds(L.latLngBounds(puntos), { padding: [40, 40], maxZoom: 17 });
  }
}
