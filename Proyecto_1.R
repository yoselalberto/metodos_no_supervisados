# dependencies
library(tidyverse)
library(tidymodels)
library(FactoMineR)
library(factoextra)
library(gridExtra)
library(grid)
library(plotly)
library(PCAmixdata)
library(ade4)
library(dplyr)
library(corrr)
library(janitor)
## data
# data
data_path <- "folder/Sleep_health_and_lifestyle - Sleep_health_and_lifestyle.csv"
df <- read_csv(data_path)
## exploración
# es una tabla pequeña
df %>% dim() 
# la mayoría de las variables son numéricas
df %>% head() 
###Valores faltantes 
# afortunadamente no hay valores faltantes
colSums(is.na(df)) 
# la edad minima es 27
df %>% summary() 
## limpieza inicial, separar la presión
# Categorías en BMI 
df <- df %>% 
  separate(`Blood Pressure`, into = c("Sistolica", "Diastolica"), sep = "/", convert = TRUE) %>% 
  mutate( 
    `BMI Category`   = recode(`BMI Category`, "Normal Weight" = "Normal"), 
    `BMI Category`   = factor(`BMI Category`, levels = c("Normal", "Overweight", "Obese")), 
    `Sleep Disorder` = factor(`Sleep Disorder`, levels = c("None", "Insomnia", "Sleep Apnea")), 
    Gender         = factor(Gender), 
    Occupation     = factor(Occupation) 
  ) 
# Bmi tiene 3 categorías: Normal, Overweight, Obese
df %>% count(`BMI Category`) 
df %>% glimpse() 

names(df)
# hombres y mujeres están equilibrados
df %>%
  group_by(Gender) %>%
  summarise (n = n()) %>%
  mutate(prop = n / sum(n)) %>%
  ggplot(aes(df1,x = Gender, y = n)) +
  geom_col(fill = c("#CC0033", "#e319dc" )) +
  geom_text(aes(label = paste0(n, " | ", signif(n / nrow(df) * 100, digits = 4), '%')), nudge_y = 10) + ggtitle("Porcentajes de resultados de biopsia")+
  theme_minimal()

# 11 ocupaciones diferentes, nurse es la más frecuente
df %>%
  group_by(Occupation) %>%
  summarise (n = n()) %>%
  mutate(prop = n / sum(n)) %>%
  ggplot(aes(df1,x = Occupation, y = n)) +
  geom_col() +
  geom_text(aes(label = paste0(n, " | ", signif(n / nrow(df) * 100, digits = 4), '%')), nudge_y = 10) + ggtitle("Porcentajes de resultados de ocupacion")+
  theme_minimal()


Matriz_correlacion <- df %>%
  select(where(is.numeric)) %>%
  correlate(method = "spearman")
# imprimimos
Matriz_correlacion

df %>%
  ggplot(aes(x =Age , y =`Sleep Duration` ) ) +
  geom_point( aes(color = Occupation)) +
  geom_smooth(method = "lm")
# correlación positiva entre pasos y actividad física
df %>%
  ggplot(aes(x =`Daily Steps` , y =`Physical Activity Level` ) ) +
  geom_point( aes(color = Occupation)) +
  geom_smooth(method = "lm")
# correlación negativa entre duración del sueño y frecuencia cardíaca, menos es mejor
df %>%
  ggplot(aes(x =`Sleep Duration`, y =`Heart Rate` ) ) +
  geom_point(aes(colour = `Sleep Disorder`) )+
  geom_smooth(method = "lm")
# correlación positiva entre frecuencia cardíaca y nivel de estrés
df %>%
  ggplot(aes(x =`Heart Rate`, y = `Stress Level` ) ) +
  geom_point(aes(colour = `BMI Category`) ) +
  geom_smooth(method = "lm")


cor_wdbc<-cor(df %>% select(where(is.numeric)),method="spearman")
cor_wdbc
# encontramos
# correlación positiva alta entre la calidad del sueño y su duración
# relación negativa entre el estres y la duracción del sueño
# relación negativa entre el estres y la calidad del sueño
# correlaación positiva entre heartrate y estres level
# correlación positiva muy alta entre sistolica y diastolica


#################
# limpieza de nombres, y estandarización de las variables numericas
df_names_normalizadas <- df %>% 
    clean_names() %>% 
    mutate(across(.cols = where(is.numeric)  , .fns = scale))
# comprobación
# efectivamente las variables estan estandarizadas
summary(df_names_normalizadas)
# aplicamos FAMD, factor analysis for mixed data
res.famd <- FAMD(df_names_normalizadas %>% select(-sleep_disorder), graph = FALSE)
# 
print(res.famd)

eig.val <- get_eigenvalue(res.famd )
eig.val 
# usando el método del codo, encontramos una caida abrupta con 2 componentes principales
# sin embaargo, con esos 2 componentes explicamos solo el 39% de la varianza
fviz_screeplot(res.famd)

### Resultados sobre las variables
# obtenemos la varianza del famd
var <- get_famd_var(res.famd)
var

var$coord

var$contrib

# Plot of variables
#occupación aporta aporta mucho a la varianza del componente principal 1 y 2
# edad aporta mucho a la varianza del componente principal 1
fviz_famd_var(res.famd, repel = TRUE)

# Contribution to the first dimension
fviz_contrib(res.famd, "var", axes = 1)

# Contribution to the second dimension
fviz_contrib(res.famd, "var", axes = 2)

### Variables cuantitativas (numericas)

quanti.var <- get_famd_var(res.famd, "quanti.var")
quanti.var 
# encontramos 3 pares de variables muy correlacionadas:
# sleep duration y sleep quality
# siastolica y diastolica
# heart rate y stress level
fviz_famd_var(res.famd, "quanti.var", repel = TRUE,col.var = "darkred")

fviz_famd_var(res.famd, "quanti.var", col.var = "contrib", 
              gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"),
              repel = TRUE)

###Variables cualitativas (discretas)

quali.var <- get_famd_var(res.famd, "quali.var")
quali.var 
# sales represntative aporta muchoa dim 1 y 2
fviz_famd_var(res.famd, "quali.var", col.var = "contrib", 
              gradient.cols = c("#00AFBB", "#E7B800", "#FC4E07"))

###Resultados sobre las observaciones (individuos)

ind <- get_famd_ind(res.famd)
ind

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
# los grupos 
fviz_mfa_ind(res.famd, 
             habillage = "gender", # color by groups 
             palette = colores,
             addEllipses = TRUE, ellipse.type = "confidence", 
             repel = TRUE # Avoid text overlapping
) 
# en genral, las ocupaciones aportan consistentemente a su dimensiones
fviz_mfa_ind(res.famd, 
             habillage = "occupation", # color by groups 
             palette = colores,
             addEllipses = TRUE, ellipse.type = "confidence", 
             repel = TRUE # Avoid text overlapping
) 

x|1