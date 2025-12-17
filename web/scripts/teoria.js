// Vista "Cómo decide": tabla de decisión, AFD, Máquina de Turing y TSP.
import { api } from './api.js';
import { estado, esc, icono, claseColor, km, entero } from './util.js';

const $ = sel => document.querySelector(sel);
const NS = 'http://www.w3.org/2000/svg';

let iniciada = false;
let simbolos = ['r', '1', '2'];
let mtTraza = [], mtPaso = 0, mtTimer = null;

export async function mostrarTeoria() {
  pintarTSP();
  if (iniciada) return;
  iniciada = true;

  const c = estado.info.conteos;
  $('#arq-datos').textContent =
    `${entero(c.contenedores_verdes)} contenedores verdes, ${entero(c.contenedores_negros)} negros, ${c.puntos_verdes} Puntos Verdes, ${c.puntos_verdes_moviles} móviles y ${c.reglas_base + c.reglas_refinamiento} reglas`;
  $('#texto-complejidad').textContent = `${estado.info.complejidad} ${estado.info.np_tsp}`;

  document.querySelector('.teclas').addEventListener('click', e => {
    const b = e.target.closest('button[data-simbolo]');
    if (b && simbolos.length < 8) { simbolos.push(b.dataset.simbolo); simular(); }
  });
  $('#afd-borrar').addEventListener('click', () => { simbolos = []; simular(); });
  $('#afd-n').addEventListener('change', simular);
  $('#mt-adelante').addEventListener('click', () => moverMT(1));
  $('#mt-atras').addEventListener('click', () => moverMT(-1));
  $('#mt-reproducir').addEventListener('click', reproducirMT);

  simular();
  pintarMatriz();
}

/* ------------------------------------------------------------ matriz */

async function pintarMatriz() {
  const t = $('#matriz');
  t.innerHTML = `<tbody><tr><td class="cargando">Calculando todas las combinaciones…</td></tr></tbody>`;
  try {
    const filas = await api.matriz();
    const total = filas.reduce((s, f) => s + f.casos.length, 0);
    t.innerHTML = `
      <caption class="sr">Decisión del motor para cada residuo y combinación de respuestas (${total} casos)</caption>
      <thead><tr><th scope="col">Residuo</th><th scope="col">Preguntas, en orden</th><th scope="col">Respuestas y decisión</th></tr></thead>
      <tbody>${filas.map(f => `
        <tr>
          <th scope="row">${icono(f.clave)} ${esc(f.label)}</th>
          <td><span class="preguntas">${f.preguntas.length ? f.preguntas.map((p, i) => `${i + 1}. ${esc(p.texto)}`).join('<br>') : 'Sin preguntas'}</span></td>
          <td>${f.casos.map(c => `
            <div class="caso">
              <span class="resp">${c.respuestas.length ? c.respuestas.map(r => r === 1 ? 'S' : 'N').join(' ') : '–'}</span>
              <i class="punto ${claseColor(c.color)}" aria-hidden="true"></i>
              <span>${esc(c.titulo)}</span>
            </div>`).join('')}</td>
        </tr>`).join('')}
      </tbody>`;
  } catch (e) {
    t.innerHTML = `<tbody><tr><td class="error">${esc(e.message)}</td></tr></tbody>`;
  }
}

/* ------------------------------------------------------------ AFD */

async function simular() {
  const n = Number($('#afd-n').value);
  $('#afd-cadena').textContent = simbolos.length ? simbolos.join(' ') : '(vacía)';
  try {
    const r = await api.automata(n, simbolos);
    dibujarAFD(n, r.afd);
    const res = $('#afd-resultado');
    const fin = r.afd.estado_final;
    res.className = `sim-resultado ${r.afd.acepta}`;
    res.textContent = {
      OK: 'Aceptada: la cadena llega a OK y Basurín resuelve el residuo.',
      BACK: 'Aceptada: llega a BACK y el diálogo vuelve a la lista de residuos.',
      ERR: 'Rechazada: un símbolo inválido o fuera de lugar lleva al estado ERR.',
    }[fin] ?? `Rechazada: la entrada terminó en ${fin}; faltan respuestas para llegar a un estado final.`;
    iniciarMT(r.mt.traza);
  } catch (e) {
    $('#afd-resultado').textContent = e.message;
  }
}

function svg(tag, attrs = {}, texto) {
  const el = document.createElementNS(NS, tag);
  for (const [k, v] of Object.entries(attrs)) el.setAttribute(k, v);
  if (texto != null) el.textContent = texto;
  return el;
}

function dibujarAFD(n, afd) {
  const s = $('#afd-svg');
  s.querySelectorAll(':not(desc)').forEach(x => x.remove());
  const defs = svg('defs');
  for (const [id, color] of [['flecha', '#B9C1BA'], ['flecha-usada', '#1B7343']]) {
    const m = svg('marker', { id, viewBox: '0 0 10 10', refX: 9, refY: 5, markerWidth: 7, markerHeight: 7, orient: 'auto-start-reverse' });
    m.append(svg('path', { d: 'M0,0 L10,5 L0,10 z', fill: color }));
    defs.append(m);
  }
  s.append(defs);

  const linea = ['S0', ...Array.from({ length: n }, (_, i) => `Q${i + 1}`), 'OK'];
  const pos = {};
  const x0 = 60, x1 = 700;
  linea.forEach((q, i) => { pos[q] = { x: x0 + (x1 - x0) * i / (linea.length - 1), y: 125 }; });
  pos.ERR = { x: 380, y: 32 };
  pos.BACK = { x: 380, y: 220 };
  if (n === 0) pos.BACK = { x: 560, y: 220 };

  const arcos = [['S0', n ? 'Q1' : 'OK', 'r'], ['S0', 'ERR', 'x']];
  for (let i = 1; i <= n; i++) {
    arcos.push([`Q${i}`, i < n ? `Q${i + 1}` : 'OK', '1, 2'], [`Q${i}`, 'BACK', '0'], [`Q${i}`, 'ERR', 'x']);
  }
  const usados = new Set(afd.traza.map(t => `${t.desde}>${t.hacia}`));
  const visitados = new Set(['S0', ...afd.traza.map(t => t.hacia)]);
  const actual = afd.estado_final;
  const R = 24;

  for (const [a, b, et] of arcos) {
    const p = pos[a], q = pos[b];
    const dx = q.x - p.x, dy = q.y - p.y, d = Math.hypot(dx, dy);
    const ux = dx / d, uy = dy / d;
    const usado = usados.has(`${a}>${b}`);
    s.append(svg('line', {
      x1: p.x + ux * R, y1: p.y + uy * R, x2: q.x - ux * (R + 2), y2: q.y - uy * (R + 2),
      class: `arco${usado ? ' usado' : ''}`, 'marker-end': `url(#${usado ? 'flecha-usada' : 'flecha'})`,
    }));
    const lx = p.x + dx * 0.5 + (Math.abs(uy) > 0.3 ? 12 * Math.sign(ux || 1) : 0);
    const ly = p.y + dy * 0.5 - (Math.abs(uy) > 0.3 ? 0 : 8);
    s.append(svg('text', { x: lx, y: ly, class: 'etiqueta' }, et));
  }

  const inicio = pos.S0;
  s.append(svg('line', { x1: inicio.x - 52, y1: inicio.y, x2: inicio.x - R - 2, y2: inicio.y, class: 'arco usado', 'marker-end': 'url(#flecha-usada)' }));

  for (const q of [...linea, 'ERR', 'BACK']) {
    const { x, y } = pos[q];
    const final = q === 'OK' || q === 'BACK';
    const g = svg('g', { class: `estado${final ? ' final' : ''}${visitados.has(q) ? ' visitado' : ''}${q === actual ? ' actual' : ''}${q === 'ERR' ? ' error' : ''}` });
    g.append(svg('circle', { cx: x, cy: y, r: R }));
    if (final) g.append(svg('circle', { cx: x, cy: y, r: R - 5, class: 'interior' }));
    g.append(svg('text', { x, y }, q));
    s.append(g);
  }
}

/* ------------------------------------------------------------ Máquina de Turing */

function iniciarMT(traza) {
  clearInterval(mtTimer); mtTimer = null;
  $('#mt-reproducir').textContent = 'Reproducir';
  mtTraza = traza; mtPaso = 0;
  pintarMT();
}

function moverMT(d) {
  mtPaso = Math.min(Math.max(mtPaso + d, 0), mtTraza.length - 1);
  pintarMT();
}

function reproducirMT() {
  if (mtTimer) { clearInterval(mtTimer); mtTimer = null; $('#mt-reproducir').textContent = 'Reproducir'; return; }
  if (mtPaso >= mtTraza.length - 1) mtPaso = 0;
  $('#mt-reproducir').textContent = 'Pausar';
  pintarMT();
  mtTimer = setInterval(() => {
    if (mtPaso >= mtTraza.length - 1) { clearInterval(mtTimer); mtTimer = null; $('#mt-reproducir').textContent = 'Reproducir'; return; }
    moverMT(1);
  }, 750);
}

function pintarMT() {
  const conf = mtTraza[mtPaso];
  if (!conf) return;
  $('#mt-cinta').innerHTML = conf.cinta.map((c, i) =>
    `<span class="celda${i === conf.cabezal ? ' cabezal' : ''}" aria-label="celda ${i + 1}: ${c}${i === conf.cabezal ? ', bajo el cabezal' : ''}">${c === 'b' ? '␣' : esc(c)}</span>`).join('');
  $('#mt-estado').textContent = `Paso ${mtPaso + 1} de ${mtTraza.length}: estado ${conf.estado.toUpperCase()}`;
  $('#mt-atras').disabled = mtPaso === 0;
  $('#mt-adelante').disabled = mtPaso === mtTraza.length - 1;
}

/* ------------------------------------------------------------ TSP */

const fact = n => (n <= 1 ? 1n : BigInt(n) * fact(n - 1));

function pintarTSP() {
  const c = estado.info.conteos;
  // Tipos ordenados de más a menos instalaciones: negros, verdes, Puntos Verdes (fijos + móviles), móviles
  const tamanos = [c.contenedores_negros, c.contenedores_verdes, c.puntos_verdes + c.puntos_verdes_moviles, c.puntos_verdes_moviles];
  $('#tabla-tsp').innerHTML = [1, 2, 3, 4].map(d => {
    const f = fact(d);
    const poda = (3n ** BigInt(d)) * f;
    const sin = tamanos.slice(0, d).reduce((p, x) => p * BigInt(x), 1n) * f;
    return `<tr><td>${d}</td><td>${f.toLocaleString('es-AR')}</td><td>${poda.toLocaleString('es-AR')}</td><td>${sin.toLocaleString('es-AR')}</td></tr>`;
  }).join('');

  const p = estado.ultimoPlan;
  $('#tsp-ultimo').innerHTML = p && p.stats.rutas_evaluadas
    ? `<p class="aviso reuso">En tu último recorrido Basurín evaluó ${entero(p.stats.rutas_evaluadas)} rutas en ${p.stats.ms} ms (sin poda serían ${entero(p.stats.fuerza_bruta)}). El óptimo respetando horarios fue de ${km(p.resumen.km_total)}; ir siempre al más cercano, sin mirar horarios, ${km(p.stats.km_greedy)}.</p>`
    : '';
}
