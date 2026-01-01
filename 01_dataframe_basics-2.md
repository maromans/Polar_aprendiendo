# 01_dataframe_basics — Fundamentos de Polars

Este notebook no es solo una colección de ejemplos: es **la base conceptual** para trabajar correctamente con Polars.

Si vienes de Pandas, es importante **desaprender ciertos hábitos** (pensar en filas, mutar datos, iterar) y adoptar el **modelo declarativo y vectorizado** que Polars propone.

La regla mental que debes interiorizar desde ahora es:

> En Polars **defines transformaciones**, no ejecutas pasos imperativos.


## Objetivo
Dominar los **conceptos básicos pero críticos** de Polars:
- `DataFrame` vs `LazyFrame`
- Expresiones
- `select` y `with_columns`
- Tipos de datos y nulls

Este notebook fija el **modelo mental correcto** para todo lo que sigue.

---

## 1. Import y configuración

```python
import polars as pl

pl.Config.set_tbl_rows(10)
pl.Config.set_tbl_cols(10)
```

---

## 2. Crear un DataFrame

Un `DataFrame` en Polars es una **estructura columnar**, no una tabla fila‑a‑fila como suele imaginarse en Pandas.

Características importantes:
- Cada columna es un vector tipado
- Las operaciones se aplican a columnas completas
- El orden de filas **no es el foco principal** del diseño


```python
df = pl.DataFrame({
    "producto": ["A", "B", "C", "D", None],
    "precio": [10.5, 20.0, 30.25, None, 15.0],
    "cantidad": [1, 2, 3, 4, None]
})

df
```

Observa:
- Polars infiere tipos automáticamente
- Los `None` se convierten en `null`

---

## 3. Esquema y tipos

Polars es **estrictamente tipado**. Esto no es un detalle menor: es la base de su rendimiento.

A diferencia de Pandas:
- No mezcla tipos silenciosamente
- No convierte todo a `object`
- Falla antes, pero falla mejor

Pensar en tipos desde el inicio te ahorra errores y penalizaciones de performance.


```python
df.schema
```

```python
df.dtypes
```

Punto clave:
> En Polars los tipos **importan mucho más** que en Pandas.

---

## 4. `select`: trabajar con expresiones

`select` es la operación más importante de Polars.

No selecciona filas ni columnas "pasivamente". Define **un nuevo DataFrame a partir de expresiones**.

Conceptualmente:
- Cada elemento de `select` es una expresión
- Las expresiones describen *qué* calcular
- Polars decide *cómo* y *cuándo* hacerlo


```python
df.select([
    pl.col("producto"),
    (pl.col("precio") * pl.col("cantidad")).alias("total")
])
```

Características:
- No hay filas
- No hay loops
- Todo son **expresiones**

---

## 5. `with_columns`: agregar o transformar columnas

`with_columns` se utiliza cuando quieres **mantener el DataFrame original** y agregar o modificar columnas.

Modelo mental:
- `select` → construye una nueva vista
- `with_columns` → extiende o transforma la existente

Ambas usan expresiones; solo cambia la intención.


```python
df.with_columns([
    (pl.col("precio") * pl.col("cantidad")).alias("total"),
    pl.col("producto").fill_null("SIN_PRODUCTO")
])
```

Diferencia conceptual:
- `select` → devuelve solo lo pedido
- `with_columns` → conserva todo y agrega/modifica

---

## 6. Manejo de nulls

En Polars, los `null` son ciudadanos de primera clase.

Esto implica:
- Las operaciones con `null` son explícitas
- No hay conversiones silenciosas
- Puedes razonar con precisión sobre datos faltantes

Nunca asumas que los `null` "se portan bien": decláralos y trátalos conscientemente.


```python
df.select([
    pl.col("precio").fill_null(0),
    pl.col("cantidad").fill_null(1)
])
```

```python
df.select([
    pl.col("precio").is_null().alias("precio_null"),
    pl.col("cantidad").is_not_null().alias("cantidad_ok")
])
```

---

## 7. Casting explícito

```python
df.with_columns([
    pl.col("cantidad").cast(pl.Int64),
    pl.col("precio").cast(pl.Float64)
])
```

Regla:
> Si el tipo es crítico, **decláralo explícitamente**.

---

## 8. DataFrame vs LazyFrame

Aquí aparece una de las diferencias más importantes con Pandas.

- `DataFrame` (eager): ejecuta inmediatamente
- `LazyFrame` (lazy): **solo construye un plan**

El modo lazy permite a Polars:
- Reordenar operaciones
- Eliminar cálculos innecesarios
- Optimizar lectura de datos

En proyectos reales, **lazy no es opcional**.


```python
lf = df.lazy()
lf
```

```python
lf.select([
    pl.col("producto"),
    (pl.col("precio") * pl.col("cantidad")).alias("total")
])
```

Nada se ejecuta todavía.

---

## 9. `collect()` — ejecución real

`collect()` es el punto donde el plan lazy se convierte en ejecución real.

Hasta aquí:
- No se leyeron datos
- No se ejecutaron cálculos
- Solo se definieron transformaciones

Este diseño permite que Polars sea extremadamente eficiente con datasets grandes.


```python
lf.select([
    pl.col("producto"),
    (pl.col("precio") * pl.col("cantidad")).alias("total")
]).collect()
```

Concepto clave:
> Lazy = definir el **qué**, no el **cómo**.

---

## 10. Optimizer preview

El optimizador es una pieza central de Polars.

Cuando llamas a `explain()` puedes ver:
- Qué columnas realmente se usan
- Qué filtros se aplican antes
- Cómo se reordena el plan

Aprender a **leer el plan** es una habilidad clave para trabajo profesional.


```python
lf.select(pl.col("producto")).explain()
```

Busca:
- Projection pushdown
- Plan optimizado

---

## Checklist de comprensión

- [ ] Entiendo `select`
- [ ] Entiendo `with_columns`
- [ ] Entiendo expresiones
- [ ] Entiendo nulls
- [ ] Entiendo lazy vs eager

Si marcas todo, estás listo para el siguiente nivel.

---

## Próximo notebook
➡️ **02_lazy_vs_eager.ipynb**

- `scan_csv`
- Pushdown real
- Performance mental model

