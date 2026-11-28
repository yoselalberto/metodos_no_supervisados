# Métodos no supervisados

Curso de métodos no supervisados. El script principal es `WDBC2026_1_1.R`.

## Qué necesita cada persona

1. Instalar R 4.6 desde CRAN para su sistema operativo. El archivo `renv.lock` registra la versión con la que se creó el proyecto y avisa si hay otra.
2. Clonar este repositorio y abrir esta carpeta.
3. Abrir R en esta carpeta y ejecutar:

```r
renv::restore()
```

Eso instala en una librería del proyecto las mismas versiones de los paquetes. No hace falta correr los `install.packages()` ni los `install_github()` del script.

## Paquetes del script

`learnr`, `tidyverse`, `tidymodels`, `embed`, `corrr`, `tidytext`, `gradethis`, `sortable`, `learntidymodels`, `rstatix`, `broom`, `rgl`, `plotly`, `GGally`, `tidyr`, `FactoMineR`, `factoextra`, `ggord`, `ggcorrplot`, `psych`, `devtools` y `remotes`.

`ggord`, `gradethis` y `learntidymodels` no están en CRAN. El archivo `renv.lock` los toma de GitHub, así que `renv::restore()` los instala sin `install_github()`.

`languageserver` y el resto de herramientas del editor no forman parte del proyecto. Cada quien las instala en su librería de usuario. En Cursor o VS Code, la extensión es R de REditorSupport. El archivo `.vscode/settings.json` asocia los `.R` con el lenguaje R para que Ctrl+Enter envíe código.

## Al agregar un paquete

```r
renv::install("nombre")
renv::snapshot()
```

Hay que incluir `renv.lock` en el mismo cambio que el script que usa el paquete.

## Datos

`WDBC2026_1_1.R` lee un CSV en una ruta local de Windows. Ese archivo no está en el repositorio. Hay que colocarlo en la misma máquina y ajustar la ruta de `read.csv()` antes de ejecutar el análisis.
