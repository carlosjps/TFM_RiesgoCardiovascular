library(shiny)
library(shinydashboard)
library(DT)
library(plotly)
library(ggplot2)
library(dplyr)
library(forcats)
library(tidyverse)

# Cargar y preparar datos
datos <- read.csv("data/heart_disease_health_indicators_BRFSS2015.csv")

# Crear etiquetas descriptivas
etiquetas <- list(
  HeartDiseaseorAttack = "Enfermedad cardíaca o infarto",
  HighBP = "Hipertensión",
  HighChol = "Colesterol alto",
  CholCheck = "Control de colesterol",
  BMI = "Índice Masa Corporal (IMC)",
  Smoker = "Fumador",
  Stroke = "Accidente cerebrovascular",
  PhysActivity = "Actividad física",
  Fruits = "Consume frutas",
  Veggies = "Consume verduras",
  HvyAlcoholConsump = "Consumo elevado alcohol",
  AnyHealthcare = "Tiene seguro médico",
  NoDocbcCost = "Sin médico por coste",
  GenHlth = "Salud general (1=Excelente, 5=Mala)",
  MentHlth = "Días mala salud mental (mes)",
  PhysHlth = "Días mala salud física (mes)",
  DiffWalk = "Dificultad para caminar",
  Sex = "Sexo (0=Mujer, 1=Hombre)",
  Age = "Grupo edad (1=18-24, ..., 13=80+)",
  Education = "Educación (1=1º incompleto, 6=Universidad)",
  Income = "Ingresos (<10k=1, >75k=8)"
)

# Función para gráficos univariados
grafico_univariado <- function(var, datos) {
  req(var %in% names(datos))
  
  p <- ggplot(datos, aes(x = !!sym(var))) +
    labs(title = paste("Distribución:", etiquetas[[var]]),
         x = etiquetas[[var]], y = "Frecuencia") +
    theme_minimal() +
    theme(axis.text.x = element_text(angle = 45, hjust = 1))
  
  if(is.numeric(datos[[var]])) {
    p <- p + geom_histogram(bins = 30, fill = "steelblue", alpha = 0.7) +
      stat_function(fun = function(x) mean(datos[[var]], na.rm=T), color = "red")
  } else {
    p <- p + geom_bar(fill = "steelblue", alpha = 0.7) +
      scale_x_discrete(na.value = "grey")
  }
  return(p)
}

# Función para gráficos bivariados
grafico_bivariado <- function(var1, var2, datos, tipo = "box") {
  req(var1 %in% names(datos), var2 %in% names(datos))
  
  if(tipo == "box") {
    p <- ggplot(datos, aes(x = !!sym(var1), y = !!sym(var2))) +
      geom_boxplot(fill = "lightblue", alpha = 0.7, outlier.color = "red") +
      labs(title = paste("Relación:", etiquetas[[var1]], "~", etiquetas[[var2]])) +
      theme_minimal()
  } else {
    p <- ggplot(datos, aes(x = !!sym(var1), fill = !!sym(var2))) +
      geom_bar(position = "dodge", alpha = 0.7) +
      labs(title = paste("Distribución:", etiquetas[[var1]], "por", etiquetas[[var2]])) +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
  }
  return(p)
}
