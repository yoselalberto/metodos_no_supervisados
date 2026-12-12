# Métodos no supervisados

Curso de métodos no supervisados.

- `WDBC2026_1_1.R` hace el PCA del diagnóstico de Wisconsin.
- `WDBC2026_2.R` hace t-SNE sobre el mismo archivo.
- `WDBC2026_3.R` hace UMAP sobre el mismo archivo.
- `unsupervised_internal.R` repite esa secuencia con Sleep Health and Lifestyle.
- `unsupervised_external.R` agrupa ese archivo de sueño (k-means y Ward). Las figuras quedan en `output_sleep_unsupervised/`.
- `Trabajo1.R` hace el FAMD del archivo de sueño.

## Qué necesita cada persona

1. Instalar R 4.6 desde CRAN. El archivo `renv.lock` registra R 4.6.2 y avisa si hay otra versión.
2. Clonar este repositorio y abrir esta carpeta.
3. Abrir R en esta carpeta y ejecutar:

```r
renv::restore()
```

Eso instala, en una librería del proyecto, las versiones guardadas en `renv.lock`. Los `install.packages()` y los `install_github()` comentados en los scripts quedan de referencia.

`Rtsne`, `scattermore`, `rgl` y `uwot` compilan C++. `gifski`, que `gganimate` usa para escribir GIF, pide Rust (`cargo` y `rustc`). En Ubuntu el compilador de C++ viene en `build-essential`.

## Paquetes que cargan los scripts

Del material del curso: `learnr`, `tidyverse`, `tidymodels`, `embed`, `corrr`, `tidytext`, `gradethis`, `sortable`, `learntidymodels`, `rstatix`, `broom`, `rgl`, `plotly`, `GGally`, `tidyr`, `FactoMineR`, `factoextra` y `ggord`.

`WDBC2026_2.R` y `WDBC2026_3.R` agregan `modeldata`, `tsne`, `uwot`, `scattermore`, `readr`, `Rtsne`, `gganimate`, `data.table`, `patchwork`, `ggpubr`, `baguette` y `discrim`.

`unsupervised_external.R` usa `psych`, `ggcorrplot` y `cluster`.

`Trabajo1.R` agrega `palmerpenguins` 0.1.1, `gridExtra`, `PCAmixdata` 3.1 y `janitor` 2.2.1. `janitor` trae `snakecase` 0.11.1. `grid` ya viene con R.

`ggord`, `gradethis` y `learntidymodels` están en GitHub (`fawda123/ggord`, `rstudio/gradethis`, `tidymodels/learntidymodels`). `renv.lock` guarda el commit, así que `renv::restore()` los instala. El lockfile también guarda `devtools` y `remotes`, que usan las líneas de `install_github()` comentadas en `WDBC2026_1_1.R`.

`languageserver` y el resto de herramientas del editor no forman parte del proyecto. Cada quien las instala en su librería de usuario. En Cursor o VS Code, la extensión es R de REditorSupport. El archivo `.vscode/settings.json` asocia los `.R` con el lenguaje R para que Ctrl+Enter envíe código.

## ade4

`Trabajo1.R` llama a `library(ade4)`. Ese paquete quedó fuera de `renv.lock`: se compila, depende de `sp` (también compilado) y en esta máquina no está `x86_64-linux-gnu-gcc`. Con `build-essential` instalado:

```r
renv::install("ade4")
renv::snapshot(packages = "ade4", update = TRUE)
```

## Al agregar un paquete

```r
renv::install("nombre")
renv::snapshot(packages = "nombre", update = TRUE)
```

`update = TRUE` conserva los registros que ya están y agrega el paquete. El snapshot de este proyecto es `implicit`: registra lo que los scripts cargan. `devtools`, `remotes` y `gifski` siguen en el lockfile porque ya estaban; hay que pasar `update = TRUE` para que un snapshot nuevo los deje ahí.

Hay que incluir `renv.lock` en el mismo cambio que el script que usa el paquete.

## Datos

Los CSV están en `folder/`. Los scripts leen rutas relativas a esta carpeta, así que R tiene que arrancar aquí.

- `folder/BreastCancerDiagnosisWisconsin.csv` lo usan `WDBC2026_1_1.R`, `WDBC2026_2.R` y `WDBC2026_3.R`.
- `folder/Sleep_health_and_lifestyle - Sleep_health_and_lifestyle.csv` lo usan `unsupervised_internal.R`, `unsupervised_external.R` y `Trabajo1.R`.
