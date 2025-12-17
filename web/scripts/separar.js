// Vista "Separar": búsqueda, categorías, preguntas, veredicto y bolsa.
import { api } from './api.js';
import { estado, icono, claseColor, esc, normalizar, guardar, recuperar } from './util.js';

const $ = sel => document.querySelector(sel);

let bolsa = recuperar('bolsa', []);
let consulta = null;   // { residuo, nombre, respuestas: [], indice }
const oyentesBolsa = new Set();

export const obtenerBolsa = () => bolsa;
export const alCambiarBolsa = fn => oyentesBolsa.add(fn);

/* ------------------------------------------------------------ init */

export function iniciarSeparar() {
  pintarCategorias();
  iniciarBuscador();
  pintarBolsa();
  $('#vaciar-bolsa').addEventListener('click', () => {
    bolsa = [];
    cambioBolsa();
  });
}

function pintarCategorias() {
  const cont = $('#categorias');
  cont.innerHTML = estado.residuos.map(r => `
    <button class="categoria" type="button" role="listitem" data-id="${r.id}" aria-pressed="false">
      <span class="emoji" aria-hidden="true">${icono(r.clave)}</span>
      <span>${esc(r.label)}</span>
    </button>`).join('');
  cont.addEventListener('click', e => {
    const b = e.target.closest('.categoria');
    if (b) abrirCategoria(Number(b.dataset.id));
  });
}

function marcarCategoria(id) {
  document.querySelectorAll('.categoria').forEach(b =>
    b.setAttribute('aria-pressed', String(Number(b.dataset.id) === id)));
}

/* ------------------------------------------------------------ buscador */

function candidatos(texto) {
  const q = normalizar(texto);
  if (q.length < 2) return [];
  const palabras = q.split(/\s+/);
  const puntuar = (nombre, extra) => {
    const n = normalizar(nombre), x = normalizar(extra);
    if (n.startsWith(q)) return 3;
    if (n.includes(q)) return 2;
    if (palabras.every(p => n.includes(p) || x.includes(p))) return 1;
    return 0;
  };
  const res = [];
  for (const o of estado.objetos) {
    const s = puntuar(o.nombre, o.sinonimos);
    if (s) res.push({ s: s + 0.5, tipo: 'objeto', o });
  }
  for (const r of estado.residuos) {
    const s = puntuar(r.label, r.clave);
    if (s) res.push({ s, tipo: 'categoria', r });
  }
  return res.sort((a, b) => b.s - a.s).slice(0, 8);
}

function iniciarBuscador() {
  const input = $('#buscar'), lista = $('#sugerencias'), caja = $('#buscador');
  let actuales = [], activo = -1;

  const cerrar = () => { lista.hidden = true; caja.setAttribute('aria-expanded', 'false'); activo = -1; };
  const elegir = c => {
    cerrar();
    input.value = '';
    if (c.tipo === 'objeto') abrirObjeto(c.o); else abrirCategoria(c.r.id);
  };
  const pintar = () => {
    if (!input.value.trim()) { cerrar(); return; }
    lista.innerHTML = actuales.length
      ? actuales.map((c, i) => {
          const clave = c.tipo === 'objeto' ? c.o.clave : c.r.clave;
          const nombre = c.tipo === 'objeto' ? c.o.nombre : c.r.label;
          return `<li role="option" id="sug-${i}" aria-selected="${i === activo}" data-i="${i}">
            <span class="emoji" aria-hidden="true">${icono(clave)}</span>
            <span>${esc(nombre)}</span>
            <span class="tipo">${c.tipo === 'objeto' ? estado.residuoPorId.get(c.o.residuo)?.label ?? '' : 'categoría'}</span>
          </li>`;
        }).join('')
      : `<li class="sin-resultados" role="option" aria-disabled="true">No lo encontré. Probá con otra palabra o elegí una categoría.</li>`;
    lista.hidden = false;
    caja.setAttribute('aria-expanded', 'true');
    input.setAttribute('aria-activedescendant', activo >= 0 ? `sug-${activo}` : '');
  };

  input.addEventListener('input', () => { actuales = candidatos(input.value); activo = -1; pintar(); });
  input.addEventListener('keydown', e => {
    if (e.key === 'ArrowDown' && actuales.length) { activo = (activo + 1) % actuales.length; pintar(); e.preventDefault(); }
    else if (e.key === 'ArrowUp' && actuales.length) { activo = (activo - 1 + actuales.length) % actuales.length; pintar(); e.preventDefault(); }
    else if (e.key === 'Enter' && actuales.length) { elegir(actuales[Math.max(activo, 0)]); e.preventDefault(); }
    else if (e.key === 'Escape') cerrar();
  });
  lista.addEventListener('mousedown', e => {
    const li = e.target.closest('li[data-i]');
    if (li) { e.preventDefault(); elegir(actuales[Number(li.dataset.i)]); }
  });
  // Cerrar sólo si el foco realmente quedó afuera: evita que un blur viejo
  // cierre las sugerencias si la persona vuelve a escribir enseguida.
  input.addEventListener('blur', () => setTimeout(() => {
    if (document.activeElement !== input) cerrar();
  }, 120));
}

/* ------------------------------------------------------------ consulta */

function panel() { return $('#consulta'); }

function mostrarPanel(html) {
  const p = panel();
  p.innerHTML = html;
  p.hidden = false;
  return p;
}

function enfocarPanel() {
  const p = panel();
  p.focus({ preventScroll: true });
  p.scrollIntoView({ behavior: matchMedia('(prefers-reduced-motion: reduce)').matches ? 'auto' : 'smooth', block: 'start' });
}

export function abrirCategoria(id) {
  const r = estado.residuoPorId.get(id);
  if (!r) return;
  marcarCategoria(id);
  consulta = { residuo: id, nombre: r.label, respuestas: [], indice: 0 };
  if (r.preguntas.length === 0) resolver(); else pintarPregunta();
  enfocarPanel();
}

function abrirObjeto(o) {
  marcarCategoria(o.residuo);
  consulta = { residuo: o.residuo, nombre: o.nombre, respuestas: [...o.respuestas], indice: o.respuestas.length };
  resolver();
  enfocarPanel();
}

function pintarPregunta() {
  const r = estado.residuoPorId.get(consulta.residuo);
  const p = r.preguntas[consulta.indice];
  const total = r.preguntas.length;
  mostrarPanel(`
    <div class="pregunta-caja">
      <p class="progreso">${icono(r.clave)} ${esc(consulta.nombre)}: pregunta ${consulta.indice + 1} de ${total}</p>
      <h3 id="pregunta-actual">${esc(p.texto)}</h3>
      ${p.ayuda ? `<p class="ayuda">${esc(p.ayuda)}</p>` : ''}
      <div class="respuestas" role="group" aria-labelledby="pregunta-actual">
        <button class="boton primario" type="button" data-r="1">Sí</button>
        <button class="boton" type="button" data-r="2">No</button>
        <button class="boton-texto" type="button" data-r="0">Volver a las categorías</button>
      </div>
    </div>`);
  panel().querySelector('.respuestas').addEventListener('click', e => {
    const b = e.target.closest('button[data-r]');
    if (!b) return;
    const v = Number(b.dataset.r);
    if (v === 0) { cerrarConsulta(); return; }           // transición a BACK del AFD
    consulta.respuestas.push(v);
    consulta.indice += 1;
    if (consulta.indice < total) pintarPregunta(); else resolver();
  });
  panel().querySelector('button[data-r="1"]').focus({ preventScroll: true });
}

function cerrarConsulta() {
  consulta = null;
  panel().hidden = true;
  panel().innerHTML = '';
  marcarCategoria(-1);
  $('#buscar').focus();
}

async function resolver() {
  mostrarPanel(`<p class="cargando">Consultando al motor experto…</p>`);
  try {
    const v = await api.resolver(consulta.residuo, consulta.respuestas);
    pintarVeredicto(v);
  } catch (e) {
    mostrarPanel(`<p class="error">${esc(e.message)}</p>`);
  }
}

function pintarVeredicto(v) {
  const r = estado.residuoPorId.get(consulta.residuo);
  const pasos = v.explicacion.map(p => {
    const cambio = p.etapa === 'refinamiento' && !p.texto.includes('sin cambios');
    return `<li class="${cambio ? 'cambio' : ''}"><span class="etapa">${esc(etiquetaEtapa(p.etapa))}</span>${formatearRegla(p.texto)}</li>`;
  }).join('');

  const interruptores = r.preguntas.map((p, i) => {
    const val = consulta.respuestas[i] ?? 2;
    return `<div class="interruptor">
      <span>${esc(p.texto)}</span>
      <span class="segmentado" role="group" aria-label="${esc(p.texto)}">
        <button type="button" data-i="${i}" data-v="1" aria-pressed="${val === 1}">Sí</button>
        <button type="button" data-i="${i}" data-v="2" aria-pressed="${val === 2}">No</button>
      </span>
    </div>`;
  }).join('');

  mostrarPanel(`
    <article class="veredicto" aria-labelledby="veredicto-titulo">
      <header class="tapa ${claseColor(v.color)}">
        <p class="objeto">${icono(v.clave)} ${esc(consulta.nombre)}</p>
        <h3 id="veredicto-titulo">${esc(v.titulo)}</h3>
      </header>
      <div class="veredicto-cuerpo">
        ${v.preparacion ? `<p class="prep">${esc(v.preparacion)}</p>` : ''}
        <p>${esc(v.recomendacion)}</p>
        ${r.preguntas.length ? `<div class="interruptores"><h4>Tus respuestas. Cambialas y mirá cómo cambia la decisión.</h4>${interruptores}</div>` : ''}
        <details class="porque">
          <summary><h4>Por qué lo decidió así</h4></summary>
          <ol>${pasos}</ol>
        </details>
        <p class="dato">${esc(v.dato)} Si termina en el ambiente, tarda en degradarse ${esc(v.degradacion)}.</p>
        ${v.links.length ? `<p class="links-veredicto">${v.links.map(l => `<a href="${esc(l.url)}" target="_blank" rel="noopener">${esc(l.texto)}</a>`).join('')}</p>` : ''}
        <div class="acciones-veredicto">
          <button class="boton primario" type="button" id="agregar">Agregar a mi bolsa</button>
          <button class="boton-texto" type="button" id="cerrar-consulta">Descartar</button>
        </div>
      </div>
    </article>`);

  const p = panel();
  p.querySelector('.interruptores')?.addEventListener('click', e => {
    const b = e.target.closest('button[data-i]');
    if (!b) return;
    const i = Number(b.dataset.i), val = Number(b.dataset.v);
    while (consulta.respuestas.length < r.preguntas.length) consulta.respuestas.push(2);
    if (consulta.respuestas[i] === val) return;
    consulta.respuestas[i] = val;
    resolver();
  });
  p.querySelector('#agregar').addEventListener('click', () => agregarABolsa(v));
  p.querySelector('#cerrar-consulta').addEventListener('click', cerrarConsulta);
}

const etiquetaEtapa = e => ({
  hechos: 'Hechos de la base de conocimiento',
  regla_base: 'Regla base',
  contexto: 'Contexto',
  refinamiento: 'Refinamiento',
  destino: 'Destino físico',
}[e] ?? e);

// Resalta términos Prolog (átomos con guion bajo o llamadas) como código
function formatearRegla(t) {
  return esc(t).replace(/\b([a-z]+(?:_[a-z]+)+(?:\([^)]*\))?|accion\([^)]*\))/g, '<code>$1</code>');
}

/* ------------------------------------------------------------ bolsa */

function agregarABolsa(v) {
  bolsa.push({
    uid: crypto.randomUUID?.() ?? String(Date.now() + Math.random()),
    residuo: consulta.residuo,
    clave: v.clave,
    nombre: consulta.nombre,
    respuestas: [...consulta.respuestas],
    accion: v.accion,
    titulo: v.titulo,
    color: v.color,
    descripcion: v.descripcion,
    tipo_destino: v.tipo_destino,
  });
  cambioBolsa();
  const p = panel();
  p.innerHTML = `<p class="aviso reuso" role="status"><b>${esc(consulta.nombre)}</b> quedó en tu bolsa. Seguí con otro residuo o <a href="#ruta">armá el recorrido</a>.</p>`;
  consulta = null;
  marcarCategoria(-1);
  $('#buscar').focus({ preventScroll: true });
}

function cambioBolsa() {
  guardar('bolsa', bolsa);
  pintarBolsa();
  oyentesBolsa.forEach(fn => fn(bolsa));
}

function pintarBolsa() {
  const lista = $('#bolsa-lista');
  lista.innerHTML = bolsa.map(b => `
    <li>
      <span class="emoji" aria-hidden="true">${icono(b.clave)}</span>
      <span>
        <span class="que">${esc(b.nombre)}</span>
        <span class="adonde"><i class="punto ${claseColor(b.color)}" aria-hidden="true"></i>${esc(b.titulo)}</span>
      </span>
      <button class="quitar" type="button" data-uid="${b.uid}" aria-label="Quitar ${esc(b.nombre)}">×</button>
    </li>`).join('');
  lista.onclick = e => {
    const b = e.target.closest('.quitar');
    if (!b) return;
    bolsa = bolsa.filter(x => x.uid !== b.dataset.uid);
    cambioBolsa();
  };
  const hay = bolsa.length > 0;
  $('#bolsa-vacia').hidden = hay;
  $('#ir-a-ruta').hidden = !hay;
  $('#vaciar-bolsa').hidden = !hay;
  const c = $('#contador-bolsa');
  c.hidden = !hay;
  c.textContent = bolsa.length;
}
