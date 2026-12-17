### Settings
## dependencies
library(tidyverse)
library(FactoMineR)
library(factoextra)
library(corrr)
library(janitor)

# para usar todo el ancho de la pantalla
options(width = 10000, pillar.width = Inf)

### data
# Sleep Health and Lifestyle: 374 personas. Datos sintéticos de sueño, hábitos y salud cardiovascular 
# publicados por  Laksika Tharmalingam en Kaggle. Cada renglon es una persona; el propio autor declara que
# las observaciones son sintéticas, no describen a una población real.
# 'Sleep Disorder' es la etiqueta.
## path
data_path <- "folder/Sleep_health_and_lifestyle - Sleep_health_and_lifestyle.csv"
## cargado
# clean_names() al cargar. El resto del script usa snake_case:
#   Gender -> gender, Occupation -> occupation, Age -> age
#   Sleep Duration -> sleep_duration, Quality of Sleep -> quality_of_sleep
#   Physical Activity Level -> physical_activity_level, Stress Level -> stress_level
#   BMI Category -> bmi_category, Blood Pressure -> blood_pressure
#   Heart Rate -> heart_rate, Daily Steps -> daily_steps, Sleep Disorder -> sleep_disorder
#   la presión separada queda en sistolica y diastolica
df <- read_csv(data_path) %>% clean_names()

### Vistazo inicial
## estadísticas
# 374 filas y 13 columnas; de esas filas solo 132 son distintas
# 9 de 13 variables son numéricas
df %>% dim()
df %>% head()
###Valores faltantes
# las 13 columnas suman 0 faltantes
colSums(is.na(df))
# edad 27 a 59 (media 42); sueño 5.8 a 8.5 h; calidad 4 a 9
# presión 115-142 / 75-95; ritmo 65-86; pasos 3000 a 10000
df %>% summary()
# Bmi tiene 3 categorías: Normal, Overweight, Obese
df %>% count(bmi_category)
df %>% glimpse()
### Limpieza
## transformación
# separar la presión; Normal Weight y Normal son la misma categoría
# sleep_disorder pierde espacios al inicio y al final; luego pasa a factor, igual que gender y occupation
df_transformacion <- df %>%
  separate(blood_pressure, into = c("sistolica", "diastolica"), sep = "/", convert = TRUE) %>%
  mutate(
    bmi_category   = recode(bmi_category, "Normal Weight" = "Normal"),
    bmi_category   = factor(bmi_category, levels = c("Normal", "Overweight", "Obese")),
    sleep_disorder = factor(str_trim(as.character(sleep_disorder)), levels = c("None", "Insomnia", "Sleep Apnea")),
    gender         = factor(gender),
    occupation     = factor(occupation)
  )
# clean_names() ya se aplicó al cargar; aqui solo se estandarizan las numericas
# as.numeric(): scale() devuelve una matriz de una columna y rompe cor() y ggplot
df_names_normalizadas <- df_transformacion %>%
  mutate(across(.cols = where(is.numeric), .fns = ~ as.numeric(scale(.x))))
# comprobación: cada numérica queda con media 0 y desviación 1
summary(df_names_normalizadas)
df_names_normalizadas <- df_names_normalizadas %>% # categorías sin espacios al inicio ni al final
  mutate(
    sleep_disorder = factor(
      str_trim(as.character(sleep_disorder)),
      levels = c("None", "Insomnia", "Sleep Apnea")
    )
  )

### Visualizaciones
# Female 185 (49.5%) y Male 189 (50.5%): quedan equilibrados
df_names_normalizadas %>%
  group_by(gender) %>%
  summarise (n = n()) %>%
  mutate(prop = n / sum(n)) %>%
  ggplot(aes(x = gender, y = n)) +
  geom_col(fill = c("#CC0033", "#e319dc" )) +
  geom_text(aes(label = paste0(n, " | ", signif(n / nrow(df_names_normalizadas) * 100, digits = 4), '%')), nudge_y = 10) + ggtitle("Porcentajes por género")+
  theme_minimal()

# 11 ocupaciones. Nurse 73, Doctor 71 y Engineer 63 concentran la muestra
# Scientist y Software Engineer tienen 4; Sales Representative 2; Manager 1
df_names_normalizadas %>%
  group_by(occupation) %>%
  summarise (n = n()) %>%
  mutate(prop = n / sum(n)) %>%
  ggplot(aes(x = occupation, y = n)) +
  geom_col() +
  geom_text(aes(label = paste0(n, " | ", signif(n / nrow(df_names_normalizadas) * 100, digits = 4), '%')), nudge_y = 10) + ggtitle("Porcentajes de resultados de ocupacion")+
  theme_minimal()


Matriz_correlacion <- df_names_normalizadas %>%
  select(where(is.numeric)) %>%
  correlate(method = "spearman")
# imprimimos
Matriz_correlacion

df_names_normalizadas %>%
  ggplot(aes(x = age, y = sleep_duration)) +
  geom_point(aes(color = occupation)) +
  geom_smooth(method = "lm")
# correlación positiva entre pasos y actividad física
df_names_normalizadas %>%
  ggplot(aes(x = daily_steps, y = physical_activity_level)) +
  geom_point(aes(color = occupation)) +
  geom_smooth(method = "lm")
# correlación negativa entre duración del sueño y frecuencia cardíaca, menos es mejor
df_names_normalizadas %>%
  ggplot(aes(x = sleep_duration, y = heart_rate)) +
  geom_point(aes(colour = sleep_disorder)) +
  geom_smooth(method = "lm")
# correlación positiva entre frecuencia cardíaca y nivel de estrés
df_names_normalizadas %>%
  ggplot(aes(x = heart_rate, y = stress_level)) +
  geom_point(aes(colour = bmi_category)) +
  geom_smooth(method = "lm")


cor_wdbc <- cor(df_names_normalizadas %>% select(where(is.numeric)), method = "spearman")
cor_wdbc
# Spearman:
# calidad y duración del sueño 0.89
# estrés y duración -0.81; estrés y calidad -0.91
# ritmo cardíaco y estrés 0.82; ritmo y calidad -0.74
# sistólica y diastólica 0.98
# pasos y actividad física 0.79
# pasos y duración del sueño 0.01: ahí no hay relación


# FAMD sin sleep_disorder (None 219, Insomnia 77, Sleep Apnea 78)
# las numéricas ya están estandarizadas en df_names_normalizadas
res.famd <- FAMD(df_names_normalizadas %>% select(-sleep_disorder), graph = FALSE)
#
print(res.famd)

eig.val <- get_eigenvalue(res.famd)
eig.val
# Dim.1 19.87% y Dim.2 19.01%: el codo queda en 2 componentes y juntos explican 38.88%
# Dim.3 todavía aporta 10.32% (acumulado 49.20%) y es el eje de pasos y actividad física
fviz_screeplot(res.famd)

### Resultados sobre las variables
# obtenemos la varianza del famd
var <- get_famd_var(res.famd)
var

var$coord

var$contrib

# Dim.1: occupation 16.3%, bmi_category 15.1%, diastolica 14.6%, sistolica 13.9%
# Dim.2: age 18.0%, occupation 16.8%, quality_of_sleep 11.8%, stress_level 11.1%, gender 10.2%
# la edad pesa en la dimensión 2; en la 1 solo aporta 1.1%
# Dim.3: daily_steps 30.1%, occupation 27.1%, physical_activity_level 26.9%
fviz_famd_var(res.famd, repel = TRUE)

# Contribution to the first dimension
fviz_contrib(res.famd, "var", axes = 1)

# Contribution to the second dimension
fviz_contrib(res.famd, "var", axes = 2)

### Variables cuantitativas (numericas)

quanti.var <- get_famd_var(res.famd, "quanti.var")
quanti.var
# tres pares en el plano (Dim.1, Dim.2):
# sleep_duration (-0.65, 0.56) y quality_of_sleep (-0.64, 0.70)
# sistolica (0.78, 0.48) y diastolica (0.80, 0.52), casi el mismo punto
# heart_rate (0.66, -0.45) y stress_level (0.60, -0.68), mismo cuadrante y más separados
fviz_famd_var(res.famd, "quanti.var", repel = TRUE, col.var = "darkred")

fviz_famd_var(res.famd, "quanti.var", col.var = "contrib",
              gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"),
              repel = TRUE)

###Variables cualitativas (discretas)

quali.var <- get_famd_var(res.famd, "quali.var")
quali.var
# Sales Representative cae en el extremo (4.96, -5.48), pero solo hay 2 personas
# Nurse (2.48, 2.33, n = 73) y Engineer (-2.25, 1.09, n = 63) se separan con más muestra
# Female y Male casi coinciden en Dim.1 (0.17 y -0.17) y se abren en Dim.2 (1.35 y -1.32)
# Normal (-1.45, -0.52) queda frente a Overweight (1.92, 0.93) y Obese (2.80, -2.42)
fviz_famd_var(res.famd, "quali.var", col.var = "contrib",
              gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"))

###Resultados sobre las observaciones (individuos)

ind <- get_famd_ind(res.famd)
ind

# cos2 medio de Dim.1 + Dim.2: 0.42. El plano representa a los individuos solo a medias
fviz_famd_ind(res.famd, col.ind = "cos2",
              gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"),
              repel = TRUE)

colores <- c(
  "#1B9E77", # verde esmeralda
  "#D95F02", # naranja quemado
  "#7570B3", # morado
  "#E7298A", # rosa magenta
  "#66A61E", # verde oliva
  "#E6AB02", # amarillo mostaza
  "#A6761D", # cafe
  "#666666", # gris
  "#0072B2", # azul fuerte
  "#CC79A7", # rosa palido azulado
  "#56B4E9" # celeste
)
# el género aporta 10.2% a Dim.2 y 0.2% a Dim.1: la separación es sobre todo vertical
fviz_mfa_ind(res.famd,
             habillage = "gender", # color by groups
             palette = colores,
             addEllipses = TRUE, ellipse.type = "confidence",
             repel = TRUE # Avoid text overlapping
)
# occupation aporta en todas las dimensiones: 16%, 17%, 27%, 34% y 63%
# Manager (n = 1) y Sales Representative (n = 2) estiran las elipses
fviz_mfa_ind(res.famd,
             habillage = "occupation", # color by groups
             palette = colores,
             addEllipses = TRUE, ellipse.type = "confidence",
             repel = TRUE # Avoid text overlapping
)
