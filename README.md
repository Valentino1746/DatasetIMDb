# Proyecto IMDb – Programación Funcional

## 📌 Descripción
Este proyecto aplica conceptos de programación funcional (map, filter, reduce/fold, lambdas, funciones puras) sobre un dataset de películas de IMDb.  
Se implementó en Haskell, cumpliendo con los criterios solicitados en la rúbrica.

## 🗂️ Dataset
- Fuente:(https://www.kaggle.com/code/emirhanakku/imdb-top-100)
- Columnas utilizadas:
  - `Released_Year`
  - `IMDB_Rating`
  - `Series_Title`

## ⚙️ Funcionalidades
- FP1 – computeStats: función pura que calcula estadísticas (suma, media, desviación estándar, mediana, mínimo, máximo).
- FP2 – transformText: función pura que transforma títulos de películas (mayúsculas, limpieza, padding/truncado).
- Uso explícito de:
  - `map` → extracción de columnas y transformación de texto.
  - `filter` → selección de registros válidos.
  - `reduce/fold` → agregaciones en FP1.
  - lambdas → presentes en map, filter y reduce.

## 📊 Resultados
Los resultados se guardan en `results.json`, con la siguiente estructura:

```json
{
  "NUM1": { ... estadísticas de Released_Year ... },
  "NUM2": { ... estadísticas de IMDB_Rating ... },
  "L": 25,
  "PAD_CHAR": "_",
  "examples": [
    { "original": "The Shawshank Redemption", "transformed": "THE SHAWSHANK REDEMPTION__" },
    { "original": "The Godfather", "transformed": "THE GODFATHER_____________" },
    { "original": "The Dark Knight", "transformed": "THE DARK KNIGHT___________" }
  ]
}
