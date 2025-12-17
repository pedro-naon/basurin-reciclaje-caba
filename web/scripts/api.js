// Cliente de la API JSON que expone servidor.pl
async function pedir(ruta, opciones = {}) {
  let resp;
  try {
    resp = await fetch(ruta, opciones);
  } catch (e) {
    throw new Error('No hay conexión con el motor de Basurín. Verificá que el servidor Prolog esté corriendo (iniciar.bat).');
  }
  let datos = null;
  try { datos = await resp.json(); } catch { /* respuesta vacía */ }
  if (!resp.ok) {
    throw new Error(datos?.error ?? `El servidor respondió ${resp.status}.`);
  }
  return datos;
}

const post = (ruta, cuerpo) => pedir(ruta, {
  method: 'POST',
  headers: { 'Content-Type': 'application/json' },
  body: JSON.stringify(cuerpo),
});

export const api = {
  info:     () => pedir('/api/info'),
  residuos: () => pedir('/api/residuos').then(d => d.residuos),
  objetos:  () => pedir('/api/objetos').then(d => d.objetos),
  matriz:   () => pedir('/api/matriz').then(d => d.filas),
  puntos:   () => pedir('/api/puntos'),
  resolver: (residuo, respuestas) => post('/api/resolver', { residuo, respuestas }),
  plan:     (cuerpo) => post('/api/plan', cuerpo),
  cercanos: (lat, lon, tipo, n = 150) =>
    pedir(`/api/cercanos?lat=${lat}&lon=${lon}&tipo=${tipo}&n=${n}`).then(d => d.puntos),
  automata: (n, simbolos) =>
    pedir(`/api/automata?n=${n}&entrada=${encodeURIComponent(simbolos.join(','))}`),
};
