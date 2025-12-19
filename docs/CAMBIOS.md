# Cambios respecto de la entrega del 1/12/2025

La versión entregada quedó marcada en el historial con el tag `entrega`. El informe y la presentación de esa entrega están en [entrega/](entrega/), y el informe revisado, en [Informe_Basurin.pdf](Informe_Basurin.pdf).

## 1. Errores de lógica corregidos

| Problema | Efecto visible | Corrección |
|---|---|---|
| Cláusulas "comodín" sin corte: `accion_final_a_tipo_destino(_, contenedor_verde)`, `aplica_respuestas(_, _, ctx(no,…))`, `num_to_bin(_, no)`, `dato(_, …)`, `preguntas_por_residuo(_, [])` | Al hacer backtracking dentro de `findall`, cada residuo generaba destinos extra. En el ejemplo del informe, el plan mandaba el **aceite y el vidrio roto al contenedor verde** | Reglas deterministas: la primera que aplica gana (`once/1`), y no hay comodines que compitan |
| Los tests pasaban por backtracking | `vidrio_sucio_no_roto_limpia_y_verde` "pasaba" porque, al fallar `sub_atom`, Prolog reintentaba con un contexto vacío | Los tests verifican la acción final y son deterministas: 59 tests y 256 subtests |
| `"PLAZA VÉLEZ SARSFIELD"` en los horarios vs `"PLAZA VELEZ SARSFIELD"` en el GeoJSON | Ese Punto Verde nunca aparecía en ningún plan | Nombre unificado + test de integridad que cruza ubicaciones y horarios |
| Un destino sin instalaciones ese día se descartaba en silencio | La basura de un sábado desaparecía del plan sin aviso | Pasa a "pendientes", con el próximo día y franja disponibles |
| Distancia euclídea en grados | Las distancias no tenían unidad y se deformaban en el eje este-oeste | Distancia Haversine en km, más tiempo caminando |
| Orden de visita sin horarios | Podía proponer ir a las 19 h a un contenedor y después a un Punto Verde Móvil que cerró a las 14 h | Ventanas de tiempo (TSPTW): se descartan los órdenes irrealizables |
| `ctx/5` posicional | El segundo campo significaba "con grasa" para el papel, "uso único" para el plástico y "envasado" para el aceite; la respuesta "uso único" del plástico se ignoraba | Contexto como lista `atributo-valor` con nombres explícitos |
| Datos con ruta relativa a la carpeta actual | `[main].` fallaba si no se lanzaba desde la carpeta exacta | Rutas resueltas relativas al archivo fuente |

## 2. Información verificada y corregida

| Residuo / dato | Antes | Ahora | Fuente |
|---|---|---|---|
| Vidrio **sucio** | Contenedor negro | Se enjuaga y va al verde | GCBA, separación de reciclables: "botellas y frascos que no estén rotos, limpios y secos" |
| Vidrio **roto** | Contenedor negro | Igual, pero con la indicación de envolverlo | GCBA: "los vidrios rotos deben envolverse y tirarse a la basura" |
| Plástico **sucio** | Contenedor negro | Se enjuaga y va al verde | Criterio "limpio y seco" del GCBA |
| Plástico de un solo uso / envoltorio | La respuesta se ignoraba | Ecobotella ("Botella de Amor") para el Punto Verde | Los Puntos Verdes reciben botellas de amor |
| Tetra Brik / multicapa | "Condicional": verde o negro según el Punto Verde | Contenedor verde | GCBA lista el Tetra Brik con papel y cartón |
| Papel/cartón mojado sin grasa | Contenedor negro | Dejar secar y va al verde | Criterio "limpio y seco" |
| Textiles | Contenedor verde | Donar si están en buen estado; si no, Punto Verde Móvil | Los Puntos Verdes Móviles reciben textiles en desuso |
| Madera | Contenedor verde | Muebles: retiro gratuito de voluminosos (147 / BA Colaborativa); restos chicos: húmedos | Servicio de voluminosos del GCBA |
| Neumáticos | Contenedor verde | Disposición especial (gomería), sin ruta | No se reciben en contenedores ni Puntos Verdes |
| Aceite de motor | Igual que el vegetal | Disposición especial (lubricentro) | GCBA: "no se recibe aceite usado de motor" |
| Batería de auto | Punto Verde | Casa de baterías | Los Puntos Verdes reciben pilas domésticas |
| Orgánicos | Punto Verde | Compost en casa o Punto Verde **con compostera** (se aclara que hay que consultar) | GCBA: orgánicos "sólo en los puntos que tienen compostera" |
| Horario de contenedores negros | 19 a 21 h, domingo a viernes | Sin cambios (verificado) | Res. 91/2020 MEPHU |
| Horario de Puntos Verdes | Miércoles a viernes 14–19; fines de semana 12–17 | Sin cambios (verificado) | buenosaires.gob.ar/reciclado/puntos-verdes |
| Tiempos de degradación | Algunos sin fuente ("cientos de miles de años") | Estimaciones de NOAA / Mote Marine Laboratory | — |
| Enlaces oficiales | Varios apuntaban a rutas viejas (`/vicejefatura/…`) | Rutas vigentes del GCBA | buenosaires.gob.ar |

Nuevo residuo: **16 · Otros no reciclables** (pañales, colillas, chicles), que antes no tenía categoría.

## 3. Valor agregado

- **Interfaz web** servida por el propio Prolog (se eliminó la dependencia de Flask + pyswip + bash).
- **Módulo de explicación**: cada decisión muestra la cadena hechos → regla base → contexto → refinamiento → destino.
- **Diccionario de 51 objetos cotidianos** con respuestas precargadas.
- **AFD y Máquina de Turing ejecutables** (`automatas.pl`), con simulador visual. Los `.dot` se generan desde las transiciones en lugar de estar escritos a mano.
- **Planificador mejorado**: ventanas de tiempo, hora estimada de llegada, fusión de paradas (reciclables al Punto Verde), pendientes con próximo día, comparación con la heurística del vecino más cercano y conteo de rutas evaluadas frente a fuerza bruta.
- **Búsqueda de cercanía optimizada**: prefiltro por caja con garantía de exactitud (un test la compara contra la búsqueda completa) y conteo O(1) de contenedores. Un plan con contenedores negros pasa de ~600 ms a decenas de milisegundos.
- **Tabla de decisión completa** (`/api/matriz`): las 41 salidas posibles del sistema.

## 4. Informe

El informe revisado ([Informe_Basurin.pdf](Informe_Basurin.pdf), fuente en [informe/](informe/)) mantiene la estructura del original y actualiza las secciones afectadas: contexto como lista `atributo-valor`, reglas con justificación, destinos nuevos, planificación con Haversine y ventanas de tiempo, y el ejemplo de punta a punta, que ahora da 2 paradas en lugar de 3. Además suma las secciones de módulo de explicación, interfaz web y validación.
