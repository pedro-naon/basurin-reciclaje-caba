# Basurín

[![tests](https://github.com/pedro-naon/basurin-reciclaje-caba/actions/workflows/tests.yml/badge.svg)](https://github.com/pedro-naon/basurin-reciclaje-caba/actions/workflows/tests.yml)

Sistema experto en SWI-Prolog que te dice en qué contenedor va cada residuo en la Ciudad de Buenos Aires, te explica por qué y arma el recorrido más corto para llevar todo, respetando los horarios de los contenedores y Puntos Verdes.

Lo hice como trabajo final de **Algorítmica y Lógica Computacional** (Facultad de Ingeniería y Ciencias Agrarias, UCA), con el profesor Antonio Quintero Rincón. Lo entregué el 1 de diciembre de 2025 y después lo seguí mejorando durante ese mes.

![Recorrido calculado desde el Obelisco](docs/img/recorrido.jpg)

## Qué hace

- **Separar.** Buscás un objeto ("caja de pizza", "yerba", "batería de auto") o elegís una de las 16 categorías. Basurín hace una o dos preguntas de sí o no y te dice dónde va, cómo prepararlo y qué reglas usó para decidirlo. Si cambiás una respuesta, la decisión se recalcula al instante.
- **Recorrido.** Con todo lo que pusiste en la bolsa, tu ubicación, el día y la hora, calcula el recorrido óptimo a pie y la hora de llegada a cada parada. Te avisa qué conviene dejar para otro día (por ejemplo, la basura un sábado) y qué no hace falta llevar a ningún lado (ropa para donar, muebles).
- **Mapa.** Puntos Verdes fijos y móviles con su horario del día, y los contenedores de la zona.
- **Cómo decide.** La tabla de decisión completa, un simulador del AFD que valida el diálogo y la máquina de Turing paso a paso, todo calculado en vivo por el motor.

<p>
  <img src="docs/img/veredicto.jpg" width="49%" alt="Veredicto para una caja de pizza con grasa, con la explicación">
  <img src="docs/img/como-decide.jpg" width="49%" alt="Sección Cómo decide, con la tabla de decisión">
</p>

## Cómo correrlo

Sólo necesitás [SWI-Prolog](https://www.swi-prolog.org/download/stable) 9 o posterior.

```bash
# Interfaz web (abre http://localhost:3050)
./iniciar.sh                 # en Windows: doble clic en iniciar.bat

# Versión de consola
swipl -g basurin_cli -t halt prolog/main.pl

# Tests
swipl -g run_tests -t halt prolog/tests.pl
```

La carga de los datos tarda un par de segundos. Para usar otro puerto definí `BASURIN_PUERTO`. El mapa y la búsqueda de direcciones usan OpenStreetMap, así que necesitan internet; el motor y el cálculo del recorrido funcionan sin conexión.

## Cómo funciona

```
residuo + respuestas ──► motor experto ──► tipo de destino ──► planificador ──► recorrido
                         (separador.pl)                        (plan_disposicion.pl)
                                ▲                                      ▲
                                └──── contenedores, Puntos Verdes y horarios (consultas.pl)
```

**Motor experto.** Decide en dos capas. `accion_regla/3` asigna una acción base según el material (si es reciclable, si es peligroso) y `refina_regla/5` la ajusta con las respuestas, guardadas como una lista `atributo-valor`, por ejemplo `[sucio-no, roto-si]`. Cada regla tiene su justificación en texto, y `explicar/4` arma con eso la cadena hechos → regla base → contexto → refinamiento → destino que se ve en la interfaz.

**Planificador.** Para cada tipo de destino toma los 3 lugares más cercanos abiertos ese día (distancia Haversine) y prueba todas las combinaciones y órdenes de visita: como mucho 3⁴ · 4! = 1.944 recorridos. Descarta los recorridos en los que se llegaría con el lugar cerrado y se queda con el más corto. También prueba dejar los reciclables en el Punto Verde si igual hay que ir a uno, para ahorrar una parada. El problema general es un TSP generalizado con ventanas de tiempo, que es NP-difícil; acotar las candidatas es lo que permite resolverlo de forma exacta.

**Autómatas.** El diálogo de preguntas está modelado como un AFD y como una máquina de Turing, los dos ejecutables (`automatas.pl`). Los diagramas de [docs/automatas](docs/automatas) se generan a partir de las transiciones.

El detalle completo está en el [informe](docs/Informe_Basurin.pdf).

## Estructura

```
prolog/
  main.pl                punto de entrada: carga módulos y datos
  separador.pl           motor experto: residuos, preguntas, reglas, explicación, consola
  objetos.pl             51 objetos cotidianos con su residuo y respuestas
  automatas.pl           AFD y máquina de Turing
  consultas.pl           acceso a contenedores y Puntos Verdes, distancias, horarios
  plan_disposicion.pl    planificador del recorrido
  servidor.pl            API JSON y archivos de la interfaz web
  tests.pl               59 tests (plunit)
  *_espacio.pl, horarios_*.pl, datos_geojson.pl    datos
datos/                   GeoJSON del GCBA
web/                     interfaz (HTML, CSS y JS sin build)
docs/
  Informe_Basurin.pdf    informe revisado (fuente LaTeX en docs/informe)
  entrega/               informe y presentación tal como se entregaron
  CAMBIOS.md             qué cambió después de la entrega y por qué
```

## API

El servidor escucha sólo en `localhost`.

| Método | Ruta | Devuelve |
|---|---|---|
| GET | `/api/info` | conteos, enlaces oficiales y días |
| GET | `/api/residuos` | categorías con sus preguntas |
| GET | `/api/objetos` | diccionario de objetos |
| POST | `/api/resolver` | decisión y explicación para `{residuo, respuestas}` |
| POST | `/api/plan` | recorrido para `{items, lat, lon, dia, hora}` |
| GET | `/api/puntos` | Puntos Verdes fijos y móviles con horarios |
| GET | `/api/cercanos?lat&lon&tipo&n` | contenedores más cercanos |
| GET | `/api/automata?n&entrada=r,1,2` | trazas del AFD y de la máquina de Turing |
| GET | `/api/matriz` | decisión para todas las combinaciones de respuestas |

Las respuestas se codifican como `1` = sí y `2` = no; los días, de `1` (lunes) a `7` (domingo).

## Datos

- 4.389 contenedores verdes, 27.776 negros y 19 Puntos Verdes: datasets abiertos de [Buenos Aires Data](https://data.buenosaires.gob.ar/).
- Horario de los contenedores negros (domingo a viernes, de 19 a 21 h): Resolución 91/2020 del Ministerio de Espacio Público e Higiene Urbana.
- Horarios de los Puntos Verdes y qué reciben: [buenosaires.gob.ar/reciclado/puntos-verdes](https://buenosaires.gob.ar/reciclado/puntos-verdes).
- Puntos Verdes Móviles: el cronograma cargado es el de noviembre de 2025. La Ciudad lo cambia todos los meses ([cronograma vigente](https://buenosaires.gob.ar/puntos-verdes-moviles/cronograma-de-puntos-verdes-moviles)).

## Licencia

[MIT](LICENSE). Los datos son del Gobierno de la Ciudad de Buenos Aires y se publican bajo sus propios términos.
