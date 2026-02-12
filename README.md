# TFM_RiesgoCardiovascular
```
TFM_RiesgoCardiovascular/
├── data/                      
│   └── BRFSS_2015_sample.csv  
├── notebooks/                 # Jupyter notebooks del análisis
│   ├── 01_Preparacion_datos.ipynb
│   ├── 02_Modelo_Logistico.ipynb
│   └── 03_Modelo_RandomForest.ipynb
│   └── 04_Modelo_XGBoost.ipynb
├── dashboard_descriptivo/     # App Shiny para análisis descriptivo
│   ├── global.R
│   ├── server.R
│   └── ui.R
├── app/                       # Aplicación web Flask
│   ├── app.py                 # Archivo principal de la app
│   ├── models/                # Modelos serializados 
│   │   └── logistic_model_final.joblib
│   ├── templates/             # HTML
│   │   └── index.html
│   ├── static/                # CSS, JS, imágenes
│   └── requirements.txt   # Dependencias específicas de la app
├── models/                    # Modelos finales
└── images/                    # Figuras usadas en el TFM
```

# Instrucciones de ejecución:
- Clonar el repo: git clone https://github.com/carlosjps/TFM_RiesgoCardiovascular.git
- Instalar dependencias: pip install -r requirements.txt
- Ejecutar la app: python app/app.py
- Acceder en: http://127.0.0.1:5001

# Despliegue de las aplicaciones 

- *Shiny app* [Dashboard descriptivo](https://carlosjps.shinyapps.io/tfm_brfss_dashboard/)
- *Render*: [Predicción de riesgo cardiovascular](https://tfm-riesgocardiovascular.onrender.com/) 
