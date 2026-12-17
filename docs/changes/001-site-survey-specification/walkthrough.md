# 001. Prueba de usabilidad (paso 7)

Medida de éxito de la [propuesta](proposal.md): una persona que no ha visto la app crea
un relevamiento con cinco puntos de peligro en menos de 15 minutos y sin ayuda. Después,
cada punto muestra una barrera recomendada o el motivo por el que no la tiene, y tres
energías calculadas a mano coinciden con las de la página.

---

## Hoja para la persona que prueba (dale solo esta parte)

Eres técnico de seguridad. Acabas de recorrer un almacén y tienes que registrar lo que
viste en **Impact Hub**, en http://localhost:3000. La app está en inglés.

Crea un relevamiento nuevo con estos datos:

- **Site** (sitio): Westfield Warehouse
- **Customer** (cliente): Westfield Retail
- **Date** (fecha): hoy
- **Mode** (modo): On site

Y estos cinco puntos de peligro. En cada dato, indica de dónde viene:
**measured** (lo mediste), **estimated** (lo estimaste) o **declared** (te lo dijo el cliente).

| # | Name | Zone | Application | Vehicle mass (kg) | Maximum load (kg) | Speed (km/h) | Impact angle (°) | Clearance (mm) |
|---|---|---|---|---|---|---|---|---|
| 1 | Aisle 4 walkway | Aisle 4 | Pedestrian | 4000, medido | 600, estimado | 8, declarado por el cliente | 90, estimado | 600, medido |
| 2 | Loading bay column | Loading bay | Column | 12000, medido | 3000, declarado | 12, declarado | 90, estimado | 1000, medido |
| 3 | Rack end, aisle 2 | Aisle 2 | Rack end | 2500, medido | 1000, declarado | 6, estimado | 45, estimado | 400, medido |
| 4 | Dock door 3 | Docks | Traffic | 8000, medido | 2000, declarado | 10, declarado | 60, estimado | **no lo sabes** |
| 5 | Packing machine | Packing | Machine | 3000, medido | 500, estimado | 5, estimado | 30, estimado | 300, medido |

Cuando lo hayas guardado, di en voz alta qué barrera pondrías en cada punto o por qué
no puedes poner ninguna.

---

## Hoja para quien observa (no se la enseñes a quien prueba)

**Antes:** arranca `bin/dev` y abre http://localhost:3000. La lista ya tiene cinco
relevamientos de pruebas anteriores; no molestan.

**Durante:** pon el cronómetro cuando empiece y no respondas preguntas. Apunta cada
duda, cada error de validación y cada sitio en el que se quede parado.

**Resultados esperados** (calculados con las reglas el 2026-12-17):

| # | Energía requerida | Resultado | Recomendación | Lo que debe verse además |
|---|---|---|---|---|
| 1 | 11,359 J | Specified | PR-12 | también cabe PR-24; PR-18 no cabe ("deflects 700 mm, 600 mm free"); PR-4 es demasiado débil |
| 2 | 83,334 J | Engineering review | ninguna | motivo "no barrier rated high enough" |
| 3 | 2,431 J | Specified | RE-6 | también cabe RE-15 |
| 4 | 28,936 J | Needs a site check | ninguna | motivo "clearance not given" |
| 5 | 844 J | Specified | MG-10 | MG-30 no cabe |

**Comprobación a mano de tres energías** con E = ½ × (masa + carga) × (velocidad ÷ 3,6 × sen(ángulo))²:

- Punto 3: ½ × 3.500 × (6 ÷ 3,6)² × sen²(45°) = ½ × 3.500 × 2,7778 × 0,5 = 2.430,6, que se redondea hacia arriba a **2.431 J**
- Punto 4: ½ × 10.000 × (10 ÷ 3,6)² × sen²(60°) = ½ × 10.000 × 7,7160 × 0,75 = 28.935,2, que se redondea a **28.936 J**
- Punto 5: ½ × 3.500 × (5 ÷ 3,6)² × sen²(30°) = ½ × 3.500 × 1,9290 × 0,25 = 843,9, que se redondea a **844 J**

**Después**, apunta aquí y en la sección "Success measure" de la propuesta:

- Fecha y quién probó (solo iniciales o un rol):
- Tiempo hasta guardar:
- ¿Lo consiguió sin ayuda? (sí / no, y dónde se atascó):
- ¿Cada punto muestra recomendación o motivo? (sí / no):
- ¿Las tres energías a mano coinciden? (sí / no):
- Problemas observados (cada uno puede ser un cambio nuevo):
