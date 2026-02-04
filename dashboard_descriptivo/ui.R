dashboardPage(
  dashboardHeader(title = "TFM: Análisis Descriptivo BRFSS 2015"),
  
  dashboardSidebar(
    sidebarMenu(
      menuItem("Análisis Univariado", tabName = "univariado", icon = icon("chart-bar")),
      menuItem("Análisis Bivariado", tabName = "bivariado", icon = icon("chart-line")),
      menuItem("Tablas Resumen", tabName = "tablas", icon = icon("table")),
      menuItem("Correlaciones", tabName = "correl", icon = icon("project-diagram"))
    ),
    
    # Filtros globales
    hr(),
    selectInput("variable_uni", "Seleccionar Variable:", 
                choices = names(datos), selected = "HeartDiseaseorAttack"),
    selectInput("grupo_edad", "Filtrar por Edad:", 
                choices = c("Todas" = "all", paste("Grupo", 1:13)), 
                selected = "all"),
    checkboxInput("mostrar_target", "Mostrar solo con Enfermedad Cardíaca", FALSE)
  ),
  
  dashboardBody(
    tabItems(
      # Pestaña 1: Análisis Univariado
      tabItem(tabName = "univariado",
              fluidRow(
                box(title = "Distribución Variable", status = "primary", solidHeader = TRUE, width = 8,
                    plotOutput("plot_univariado", height = "400px")),
                box(title = "Estadísticos", status = "info", solidHeader = TRUE, width = 4,
                    verbatimTextOutput("stats_uni"))
              ),
              fluidRow(
                valueBoxOutput("media_box", width = 3),
                valueBoxOutput("mediana_box", width = 3),
                valueBoxOutput("desv_box", width = 3),
                valueBoxOutput("n_box", width = 3)
              )
      ),
      
      # Pestaña 2: Bivariado
      tabItem(tabName = "bivariado",
              fluidRow(
                column(4, selectInput("var1_bi", "Variable X:", names(datos))),
                column(4, selectInput("var2_bi", "Variable Y:", names(datos))),
                column(4, radioButtons("tipo_bi", "Tipo Gráfico:", 
                                       c("Boxplot" = "box", "Barras" = "bar")))
              ),
              fluidRow(
                box(plotOutput("plot_bivariado", height = "400px"), width = 12)
              )
      ),
      
      # Pestaña 3: Tablas
      tabItem(tabName = "tablas",
              fluidRow(
                box(DT::dataTableOutput("tabla_resumen"), width = 12)
              )
      ),
      
      # Pestaña 4: Correlaciones
      tabItem(tabName = "correl",
              fluidRow(
                box(plotOutput("heatmap_cor", height = "500px"), width = 12)
              )
      )
    )
  )
)
