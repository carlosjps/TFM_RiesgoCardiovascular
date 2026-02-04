function(input, output, session) {
  
  # Datos reactivos filtrados
  datos_filt <- reactive({
    df <- datos
    
    if(input$grupo_edad != "all") {
      grupo <- as.numeric(gsub("Grupo ", "", input$grupo_edad))
      df <- df %>% filter(Age == grupo)
    }
    
    if(input$mostrar_target) {
      df <- df %>% filter(HeartDiseaseorAttack == 1)
    }
    
    return(df)
  })
  
  # GRÁFICO UNIVARIADO
  output$plot_univariado <- renderPlot({
    grafico_univariado(input$variable_uni, datos_filt())
  })
  
  # ESTADÍSTICOS
  output$stats_uni <- renderPrint({
    var_data <- datos_filt()[[input$variable_uni]]
    if(is.numeric(var_data)) {
      cat("Media:", round(mean(var_data, na.rm=T), 3), "\n")
      cat("Mediana:", round(median(var_data, na.rm=T), 3), "\n")
      cat("DE:", round(sd(var_data, na.rm=T), 3), "\n")
      cat("N:", length(na.omit(var_data)), "\n")
      cat("Min-Max:", round(range(var_data, na.rm=T), 1), "\n")
    } else {
      tabla_freq <- table(var_data)
      prop.table(tabla_freq)
    }
  })
  
  # VALUEBOXES
  output$media_box <- renderValueBox({
    val <- mean(datos_filt()[[input$variable_uni]], na.rm=T)
    valueBox(round(val, 2), "Media", icon = icon("calculator"), color = "blue")
  })
  
  output$mediana_box <- renderValueBox({
    val <- median(datos_filt()[[input$variable_uni]], na.rm=T)
    valueBox(round(val, 2), "Mediana", icon = icon("sort-numeric-up"), color = "green")
  })
  
  output$desv_box <- renderValueBox({
    val <- sd(datos_filt()[[input$variable_uni]], na.rm=T)
    valueBox(round(val, 2), "Desviación", icon = icon("chart-line"), color = "yellow")
  })
  
  output$n_box <- renderValueBox({
    val <- nrow(datos_filt())
    valueBox(val, "Observaciones", icon = icon("users"), color = "red")
  })
  
  # BIVARIADO
  output$plot_bivariado <- renderPlot({
    grafico_bivariado(input$var1_bi, input$var2_bi, datos_filt(), input$tipo_bi)
  })
  
  # TABLA RESUMEN
output$tabla_resumen <- DT::renderDataTable({
    
    # Solo variables numéricas
    vars_numeric <- sapply(datos_filt(), is.numeric)
    df_numeric <- datos_filt()[vars_numeric]
    
    if(ncol(df_numeric) == 0) {
      return(datatable(data.frame(Error = "No hay variables numéricas"), rownames = FALSE))
    }
    
    # Calcular estadísticos de forma manual (MÁS ESTABLE)
    resumen_stats <- data.frame()
    
    for(var_name in names(df_numeric)) {
      col_data <- df_numeric[[var_name]]
      valores_validos <- col_data[!is.na(col_data)]
      
      if(length(valores_validos) > 0) {
        fila <- data.frame(
          Variable = var_name,
          N = length(valores_validos),
          
          Min = round(min(valores_validos), 1),
          Q25 = round(quantile(valores_validos, 0.25), 2),
          Q75 = round(quantile(valores_validos, 0.75), 2),
          Max = round(max(valores_validos), 1),
          Media = round(mean(valores_validos), 2),
          Mediana = round(median(valores_validos), 2),
          
          DE = round(sd(valores_validos), 2),
          stringsAsFactors = FALSE
        )
        
        # Renombrar etiquetas
        fila$Variable <- recode(fila$Variable,
                                "HeartDiseaseorAttack" = "Enf. Cardíaca",
                                "HighBP" = "Hipertensión", 
                                "HighChol" = "Colesterol",
                                "CholCheck" = "Control Chol.",
                                "BMI" = "IMC",
                                "Smoker" = "Fumador",
                                "Stroke" = "ACV",
                                "PhysActivity" = "Actividad Física",
                                "Fruits" = "Frutas",
                                "Veggies" = "Verduras",
                                "HvyAlcoholConsump" = "Alcohol",
                                "AnyHealthcare" = "Seguro",
                                "NoDocbcCost" = "Sin Médico",
                                "GenHlth" = "Salud General",
                                "MentHlth" = "Salud Mental",
                                "PhysHlth" = "Salud Física",
                                "DiffWalk" = "Dificultad Caminar",
                                "Sex" = "Sexo",
                                "Age" = "Edad",
                                "Education" = "Educación",
                                "Income" = "Ingresos",
                                .default = var_name
        )
        
        resumen_stats <- rbind(resumen_stats, fila)
      }
    }
    
    # Ordenar lógicamente
    orden_logico <- c("Enf. Cardíaca", "Hipertensión", "Colesterol", "IMC", "Fumador", 
                      "ACV", "Actividad Física", "Salud General", "Salud Mental", 
                      "Salud Física", "Sexo", "Edad", "Educación", "Ingresos")
    resumen_stats$Variable <- factor(resumen_stats$Variable, levels = orden_logico)
    resumen_stats <- resumen_stats[order(resumen_stats$Variable), ]
    resumen_stats$Variable <- as.character(resumen_stats$Variable)
    
    # Renderizar tabla
    datatable(
      resumen_stats[, c("Variable", "N", "Min", "Q25", "Q75", "Max", "Media", "Mediana",  "DE")],
      colnames = c("Variable", "N",  "Mín", "Q25%", "Q75%", "Máx", "Media", "Mediana", "DE"),
      options = list(
        pageLength = 15,
        scrollX = TRUE,
        fixedHeader = TRUE,
        dom = 'Bfrtip',
        buttons = c('copy', 'csv', 'excel', 'pdf'),
        columnDefs = list(list(className = 'dt-center dt-head-center', targets = "_all")),
        order = list(list(0, 'asc'))
      ),
      extensions = 'Buttons',
      rownames = FALSE
    ) %>%
      formatStyle(columns = c("Min", "Max"), 
                  backgroundColor = "lightblue", fontWeight = "bold") %>%
      formatRound(columns = c(3:9), digits = 2)
  })
  
  
  
  # HEATMAP CORRELACIONES
  output$heatmap_cor <- renderPlot({
    num_vars <- datos_filt() %>% select_if(is.numeric)
    cor_matrix <- cor(num_vars, use = "complete.obs", method = "spearman")
    
    ggplot(data = reshape2::melt(cor_matrix), 
           aes(x = Var1, y = Var2, fill = value)) +
      geom_tile() +
      scale_fill_gradient2(low = "blue", high = "red", mid = "white", midpoint = 0) +
      labs(title = "Matriz de Correlaciones (Spearman)", x = "", y = "") +
      theme_minimal() +
      theme(axis.text.x = element_text(angle = 45, hjust = 1))
  })
}
