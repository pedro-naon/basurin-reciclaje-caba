# Basurín – Sistema Experto en Prolog

Este proyecto implementa un sistema experto para la **clasificación y disposición óptima de residuos en CABA**, utilizando **SWI-Prolog** como motor lógico principal.

---

##  Requerimientos e instalación

### 🔹 SWI-Prolog
El sistema está implementado íntegramente en SWI-Prolog.  
Descarga: https://www.swi-prolog.org/


Instalar la librería:

```bash
pip install pyswip
```
## Como ejecutar Basurín
Abrir una terminal en la carpeta del proyecto 
```bash
cd ruta/al/proyecto
``` 

Ejecutar SWI-Prolog
```bash
swipl
``` 

Cargar el archivo principal
```bash
?- [main].
``` 

Ejecutar la versión CLI
```bash
?- basurin_cli.
``` 


nota: hay cosas implementadas en el codigo que no se llegaron a usar porque eran para el front, como por ejemplo los textos informativos y demas.