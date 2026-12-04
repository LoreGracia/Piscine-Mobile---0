# calculator_app

# README — Calculadora Flutter

Calculadora funcional con soporte para operaciones encadenadas, precedencia de operadores (`× ÷` antes que `+ −`), números negativos, decimales y diseño responsive (vertical/horizontal). Interfaz construida con Material Design y optimizada para ocupar toda la pantalla sin scroll ni overflow.

---

## Tabla de contenidos

1. [Características](#características)
2. [Arquitectura del estado](#arquitectura-del-estado)
3. [Modelo de datos](#modelo-de-datos)
4. [Lógica de entrada](#lógica-de-entrada)
5. [Cálculo](#cálculo)
6. [UI y layout responsive](#ui-y-layout-responsive)
7. [Cómo ejecutar](#cómo-ejecutar)
8. [Limitaciones conocidas](#limitaciones-conocidas)

---

## Características

- Operaciones básicas: `+`, `−`, `×`, `÷`
- **Precedencia de operadores**: `2 + 3 × 4 = 14`
- Operaciones encadenadas: `12 + 3 × 4 − 5`
- **Números negativos** mediante el signo `-` como prefijo (`-5`, `-0.5`)
- **Decimales** con protección contra múltiples puntos
- `AC` borra todo, `C` borra el último carácter
- Detección de errores: división por cero o resultado no finito → `"Not allowed"`
- **Diseño responsive**: los displays se reducen en horizontal para dar más espacio al teclado
- **Teclado sin scroll**: 4 columnas fijas en la zona superior (3 números + 1 operadores) + 3 acciones abajo
- Botones que se adaptan al tamaño de pantalla (sin overflow)

---

## Arquitectura del estado

La calculadora mantiene tres piezas de estado principales:

| Variable | Tipo | Descripción |
|---|---|---|
| `steps` | `List<CalcStep>` | **Fuente de verdad**. Lista de pasos `{n, operator}` en orden de introducción. |
| `history` | `String` | Display superior. Muestra la operación enviada al pulsar `=` (o el estado de error). |
| `buffer` | `String` | Display inferior. Muestra la operación en curso (lo que se calculará al pulsar `=`). |
| `i` | `int` | Índice del paso que se está editando actualmente. |
| `error` | `bool` | `true` si el último cálculo produjo `Infinity`/`NaN`. |

### Invariante de `steps`

En todo momento `steps` tiene la forma:

```
[{n1, op1}, {n2, op2}, ..., {nN, ''}]
```

- **Solo el último paso** puede tener `operator == ''` (es el número que se está escribiendo).
- Los pasos anteriores tienen un operador binario (`+`, `-`, `×`, `÷`).
- `n` puede ser `''` (paso recién creado), `'-'` (signo pendiente) o un número (`'12'`, `'-0.5'`).

---

## Modelo de datos

```dart
class CalcStep {
  String n;        // operando como string ("12", "-0.5", "-", "")
  String operator; // operador binario tras este operando ("+", "-", "×", "÷", "")
  CalcStep(this.n, this.operator);
}
```

Usar `String` en `n` (en vez de `double`) permite editar dígito a dígito (añadir, borrar) sin perder precisión de tecleo, y `double.tryParse` se encarga de la conversión en el cálculo.

---

## Lógica de entrada

### `_onNumber(value)`

1. Si `error`, mueve `buffer` a `history` y resetea el error.
2. Si `steps` está vacía, crea el primer paso.
3. Si el paso actual **ya tiene operador**, crea un paso nuevo (`i++`).
4. Gestión del `.`:
   - Si `n` está vacío o es `'-'`, inserta `0` antes (`'-'` → `'-0'`, `''` → `'0'`).
   - Si `n` ya contiene `.`, ignora la pulsación.
5. Añade el dígito a `steps[i].n` y a `buffer`.

### `_onOperator(value)`

El `-` tiene doble significado:

| Estado | Significado de `-` | Acción |
|---|---|---|
| `n == '-'` | Ya hay signo | Ignorar (evita `--`) |
| `n` con número y `operator` puesto | **Signo unario** del siguiente número | Crea paso nuevo, `n = '-'` |
| `n` vacío | **Signo unario** del número actual | `n = '-'` |
| `n` con número y `operator` vacío | **Operador binario** | `operator = '-'` |

Para `+`, `×`, `÷`:

- Si `n` está vacío → ignorar (no hay operando).
- Si ya hay operador → **reemplazarlo** (el usuario cambió de idea).
- Si no → asignarlo.

### `_onBack` (`C`)

1. Si `error`, limpia el error.
2. Si el paso actual tiene operador → bórralo.
3. Si el paso actual tiene número → borra el último carácter.
4. Si el paso actual está vacío → retrocede un paso (`i--`, `removeLast`) con guard `i > 0`.

### `_onDelete` (`AC`)

Limpia `history`, `buffer`, `steps` e `i`. También `n` y `operator` (variables legacy).

### `_onEqual` (`=`)

1. Si el último paso está vacío o es solo `'-'`, lo elimina antes de calcular.
2. Llama a `_calculate()`.
3. Si el resultado es `Infinity`/`NaN` → `buffer = "Not allowed"` y `error = true`.
4. Si no → `history = buffer` (la operación), `buffer = resultado`.
5. Reinicia `steps` con el resultado como `n1` para permitir operaciones encadenadas tras `=`.

---

## Cálculo

`_calculate()` implementa **precedencia de operadores** en dos pasadas sobre una copia `temp` de `steps`:

### 1ª pasada — fusionar `×` y `÷`

Recorre `temp` con un índice `k`. Si `temp[k].operator` es `×` o `÷`:

- Calcula `a = temp[k].n`, `b = temp[k+1].n`.
- Fusiona: `temp[k] = {resultado, temp[k+1].operator}`.
- Elimina `temp[k+1]` con `removeAt`.
- **No incrementa `k`** (el siguiente operador ahora está en `k`).

### 2ª pasada — aplicar `+` y `−`

Recorre `temp` de izquierda a derecha:

```dart
res = temp[0].n
for k in 0..temp.length-2:
    res = (temp[k].operator == '+') ? res + temp[k+1].n : res - temp[k+1].n
```

### Ejemplo

`steps = [{12,+}, {3,×}, {4,-}, {5,''}]`

```
1ª pasada:
  temp = [{12,+}, {3,×}, {4,-}, {5,''}]
  k=0: '+' → k=1
  k=1: '×' → temp[1] = {12, '-'}; removeAt(2)
       temp = [{12,+}, {12,-}, {5,''}]; k=1
  k=1: '-' → k=2
  k=2: k < temp.length-1 (2 < 2) falso → fin

2ª pasada:
  res = 12
  k=0: '+' → res = 12 + 12 = 24
  k=1: '-' → res = 24 - 5 = 19

Resultado: 19  (12 + 3×4 − 5)
```

---

## UI y layout responsive

### Estructura

```
Scaffold
└─ SafeArea
   └─ Column
      ├─ Container (history, display superior)
      ├─ Container (buffer, display inferior)
      └─ Expanded
         └─ Padding
            └─ Column
               ├─ Expanded(flex: 4)  ← zona superior
               │  └─ Row
               │     ├─ Expanded(flex: 3) → grid de números (3 columnas)
               │     ├─ SizedBox(width: gap)
               │     └─ Expanded(flex: 1) → grid de operadores (1 columna)
               ├─ SizedBox(height: gap)
               └─ Expanded(flex: 1)  ← zona inferior
                  └─ grid de acciones (3 columnas)
```

### Cálculo del `childAspectRatio`

Cada grid usa `LayoutBuilder` para calcular el ratio exacto que hace que **todas las filas quepan sin scroll**:

```dart
rows = ceil(buttons.length / columns)
cellWidth  = (maxWidth  - spacing*(columns-1)) / columns
cellHeight = (maxHeight - spacing*(rows-1))    / rows
aspectRatio = cellWidth / cellHeight
```

Con `physics: NeverScrollableScrollPhysics()`, el grid no hace scroll y llena exactamente el espacio asignado.

### Adaptación horizontal

| Elemento | Vertical | Horizontal |
|---|---|---|
| Fuente de displays | 40 | 22 |
| Padding vertical displays | 12 | 2 |
| Padding del teclado | 16 | 8 |
| Gap entre grupos | 10 | 8 |
| Fuente de botones | 24 | 20 |

En horizontal los displays ocupan menos altura y el teclado gana espacio, haciendo los botones más grandes y accesibles.

---

## Cómo ejecutar

```bash
# Obtener dependencias
flutter pub get

# Ejecutar en Chrome (recomendado: renderer HTML para evitar errores de shader)
flutter run -d chrome --web-renderer html

# Ejecutar en Android
flutter run -d <device-id>
```

## Limitaciones conocidas

- **Signo negativo solo como prefijo**: `-5` es válido, pero `5 - -3` requiere pulsar `-` tras un operador (no hay botón `+/-` dedicado).
- **Sin paréntesis**: no hay soporte para agrupar operaciones.
- **Sin memoria (M+/M−/MR)**: no se guardan resultados intermedios.
- **Precisión flotante**: `0.1 + 0.2` puede mostrar `0.30000000000000004` (comportamiento estándar de `double`). No se formatea el resultado.
- **Sin historial persistente**: `history` se pierde al reiniciar la app.

---

## Estructura del proyecto

```
lib/
└─ main.dart          # App completa: estado, lógica y UI
```

Todo el código vive en `main.dart` para simplicidad. Para escalar, se podría separar en:

```
lib/
├─ models/calc_step.dart      # CalcStep
├─ logic/calculator_engine.dart  # _onNumber, _onOperator, _calculate…
├─ ui/calculator_screen.dart  # Scaffold, displays
└─ ui/keypad.dart             # _buildGroupGrid
```