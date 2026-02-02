# app.py
from flask import Flask, render_template, request
import joblib
import numpy as np
import pandas as pd
from sklearn.compose import ColumnTransformer
from sklearn.preprocessing import OneHotEncoder, StandardScaler, OrdinalEncoder
from sklearn.pipeline import Pipeline



app = Flask(__name__)

# Cargar el pipeline COMPLETO (preprocesador + modelo ya entrenado)
pipeline = joblib.load('modelos/logistic_model_final.joblib')


# Definir las columnas
binarias = ['HighBP', 'HighChol', 'CholCheck', 'Smoker', 'Stroke', 'PhysActivity',
            'Fruits', 'Veggies', 'HvyAlcoholConsump', 'AnyHealthcare', 'NoDocbcCost',
            'DiffWalk', 'Sex', 'Diabetes']

continuas = ['BMI', 'MentHlth', 'PhysHlth', 'Age']

ordinales = ['Education', 'Income', 'GenHlth']




@app.route('/')
def home():
    return render_template('index.html')  # Página inicial

@app.route('/predict', methods=['GET'])
def predict_form():
    return render_template('index.html')
  
@app.route('/predict', methods=['POST'])
def predict():
    try:

        feature_names = ['HighBP', 'HighChol', 'CholCheck', 'Smoker', 'Stroke',
                        'PhysActivity', 'Fruits', 'Veggies', 'HvyAlcoholConsump', 
                        'AnyHealthcare', 'NoDocbcCost', 'DiffWalk', 'Sex', 
                        'Diabetes', 'BMI', 'MentHlth', 'PhysHlth', 'Age', 
                        'Education', 'Income', 'GenHlth']
                        
                        
        print("Formulario recibido:")
        print(request.form)
        # Recibir los datos del formulario
        datos = {
            'HighBP': int(request.form['HighBP']),
            'HighChol': int(request.form['HighChol']),
            'CholCheck': int(request.form['CholCheck']),
            'Smoker': int(request.form['Smoker']),
            'Stroke': int(request.form['Stroke']),
            'PhysActivity': int(request.form['PhysActivity']),
            'Fruits': int(request.form['Fruits']),
            'Veggies': int(request.form['Veggies']),
            'HvyAlcoholConsump': int(request.form['HvyAlcoholConsump']),
            'AnyHealthcare': int(request.form['AnyHealthcare']),
            'NoDocbcCost': int(request.form['NoDocbcCost']),
            'DiffWalk': int(request.form['DiffWalk']),
            'Sex': int(request.form['Sex']),
            'Diabetes': int(request.form['Diabetes']),
            'BMI': float(request.form['BMI']),
            'MentHlth': int(request.form['MentHlth']),
            'PhysHlth': int(request.form['PhysHlth']),
            'Age': int(request.form['Age']),
            'Education': int(request.form['Education']),
            'Income': int(request.form['Income']),
            'GenHlth': int(request.form['GenHlth'])
        }
        
        feature_labels = {
    "HighBP": "Presión arterial alta",
    "HighChol": "Colesterol alto",
    "CholCheck": "Chequeo de colesterol en los últimos 5 años",
    "Smoker": "Fumador habitual",
    "Stroke": "Historia de ACV (ictus)",
    "PhysActivity": "Actividad física moderada en los últimos 30 días",
    "Fruits": "Consumo diario de fruta",
    "Veggies": "Consumo diario de verdura",
    "HvyAlcoholConsump": "Consumo alto de alcohol",
    "AnyHealthcare": "Acceso a servicios de salud",
    "NoDocbcCost": "No ha ido al médico por falta de dinero",
    "DiffWalk": "Dificultad para caminar",
    "Sex": "Sexo",
    "Diabetes": "Diabetes",
    "BMI": "Índice de masa corporal (IMC)",
    "MentHlth": "Días de mala salud mental en los últimos 30 días",
    "PhysHlth": "Días de mala salud física en los últimos 30 días",
    "Age": "Rango de edad",
    "Education": "Nivel de educación",
    "Income": "Rango de ingresos",
    "GenHlth": "Percepción de salud general",
}
        
        print(f"Datos recibidos: {datos}")

        # Convertir los datos a un DataFrame
        df = pd.DataFrame([datos])
        

        # Realizar la predicción usando el pipeline (preprocesador + modelo)
        prediccion = pipeline.predict(df)

        # Obtener probabilidades
        probabilidades = pipeline.predict_proba(df)[0]
        prob_no_enfermedad = probabilidades[0]  # clase 0
        prob_enfermedad = probabilidades[1]  # clase 1

        print("Probabilidad Enfermedad", prob_enfermedad)

        # Resultado
        resultado = 'Enfermedad Cardiaca' if prediccion[0] == 1 else 'No Enfermedad Cardiaca'
        
        # TOP 3 FEATURES (CORREGIDO)
        coefs = pipeline.named_steps['classifier'].coef_[0]
        valores_usuario = df.iloc[0].values
        
        # Calcular contribución = coef * valor_usuario
        contribuciones = []
        for i, feature in enumerate(feature_names):
            contribucion = coefs[i] * valores_usuario[i]
            contribuciones.append((feature, contribucion))
        
        # Top 3 por impacto ABSOLUTO
        top3_features = sorted(contribuciones, key=lambda x: abs(x[1]), reverse=True)[:3]
        
        print("Top 3 features:", top3_features)

        return render_template('index.html', prediccion=resultado,
                               prob_enfermedad=prob_enfermedad, 
                               top3_features = [(feature_labels.get(feat, feat), val) for feat, val in top3_features]#top3_features)
                               )

    except Exception as e:
        return f"Error al realizar la predicción: {e}"



if __name__ == '__main__':
    app.run(debug=True, port=5001)
    
