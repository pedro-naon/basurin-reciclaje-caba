// Punto de entrada del front de Basurín.
import { api } from './api.js';
import { estado, esc, entero } from './util.js';
import { iniciarSeparar } from './separar.js';
import { iniciarRuta, mostrarRuta } from './ruta.js';
import { mostrarExplorar } from './explorar.js';
import { mostrarTeoria } from './teoria.js';

const VISTAS = ['separar', 'ruta', 'mapa', 'como', 'guia'];
const TITULOS = {
  separar: 'Separar', ruta: 'Tu recorrido', mapa: 'Puntos de reciclaje',
  como: 'Cómo decide', guia: 'Guía de la Ciudad',
};
const alMostrar = { ruta: mostrarRuta, mapa: mostrarExplorar, como: mostrarTeoria };

async function arrancar() {
  try {
    const [info, residuos, objetos] = await Promise.all([api.info(), api.residuos(), api.objetos()]);
    estado.info = info;
    estado.residuos = residuos;
    estado.residuoPorId = new Map(residuos.map(r => [r.id, r]));
    estado.objetos = objetos;
  } catch (e) {
    document.querySelector('#estado-servidor').textContent = 'Motor desconectado';
    document.querySelector('#vista-separar .separar-principal').insertAdjacentHTML('beforeend',
      `<p class="error">${esc(e.message)}</p>`);
    return;
  }

  iniciarSeparar();
  iniciarRuta();
  pintarGuia();

  window.addEventListener('hashchange', navegar);
  navegar();
}

function navegar() {
  let vista = location.hash.replace('#', '');
  if (!VISTAS.includes(vista)) vista = 'separar';
  for (const v of VISTAS) {
    document.querySelector(`#vista-${v}`).hidden = v !== vista;
    const a = document.querySelector(`.pestanas a[data-vista="${v}"]`);
    if (v === vista) a.setAttribute('aria-current', 'page'); else a.removeAttribute('aria-current');
  }
  document.title = `${TITULOS[vista]} · Basurín`;
  window.scrollTo(0, 0);
  alMostrar[vista]?.();
}

function pintarGuia() {
  const c = estado.info.conteos;
  const numeros = [
    ['Contenedores verdes', c.contenedores_verdes],
    ['Contenedores negros y grises', c.contenedores_negros],
    ['Puntos Verdes', c.puntos_verdes],
    ['Puntos Verdes Móviles', c.puntos_verdes_moviles],
    ['Tipos de residuo', c.residuos],
    ['Objetos cotidianos reconocidos', c.objetos],
    ['Reglas de decisión', c.reglas_base + c.reglas_refinamiento],
  ];
  document.querySelector('#numeros').innerHTML = numeros
    .map(([t, n]) => `<div><dt>${esc(t)}</dt><dd>${entero(n)}</dd></div>`).join('');
  document.querySelector('#enlaces').innerHTML = estado.info.links
    .map(l => `<li><a href="${esc(l.url)}" target="_blank" rel="noopener">${esc(l.texto)}</a></li>`).join('');
}

arrancar();
