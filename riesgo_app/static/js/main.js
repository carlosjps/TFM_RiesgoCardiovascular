let currentStep = 1;

function nextStep(step) {
    document.getElementById('step-' + step).classList.remove('active');
    currentStep++;
    const next = document.getElementById('step-' + currentStep);
    if (next) {
        next.classList.add('active');
    }
}

function prevStep(step) {
    document.getElementById('step-' + step).classList.remove('active');
    currentStep--;
    const prev = document.getElementById('step-' + currentStep);
    if (prev) {
        prev.classList.add('active');
    }
}

// Loading en submit
document.addEventListener('DOMContentLoaded', function () {
    const form = document.getElementById('multi-step-form');
    if (form) {
        form.addEventListener('submit', function () {
            const btn = document.getElementById('predict-btn');
            const btnText = btn.querySelector('.btn-text');
            const spinner = btn.querySelector('.loading-spinner');

            btnText.classList.add('d-none');
            spinner.classList.remove('d-none');
            btn.disabled = true;
        });
    }

    // Inicializar popover si usas Bootstrap
    const popoverTriggerList = [].slice.call(
        document.querySelectorAll('[data-bs-toggle="popover"]')
    );
    popoverTriggerList.map(function (popoverTriggerEl) {
        return new bootstrap.Popover(popoverTriggerEl);
    });

    // Inicializar gauge si existe (solo en páginas con predicción)
    const gaugeFill = document.getElementById('gauge-fill');
    const gaugeValue = document.getElementById('gauge-value');

    if (gaugeFill && typeof probRiesgo !== 'undefined') {
        const angle = (probRiesgo / 100) * 180 - 90;

        setTimeout(() => {
            gaugeFill.style.transform = `rotate(${angle}deg)`;
        }, 100);

        gaugeValue.textContent = `${Math.round(probRiesgo)}%`;
    }
});

function resetForm() {
    // 1. Resetear el formulario
    const form = document.getElementById('multi-step-form');
    if (form) {
        form.reset();
    }

    // 2. Volver al paso 1
    document.getElementById('step-1').classList.add('active');
    document.getElementById('step-2').classList.remove('active');
    currentStep = 1;

    // 3. Ocultar la tarjeta de resultados y el gauge
    
    const resultCard = document.querySelector('.result-card');
    if (resultCard) {
      const nextBtn = document.querySelector(
        '#step-1 .btn.btn-primary[onclick^="nextStep"]'
    );
    if (nextBtn) {
        nextBtn.style.display = 'none';
    }
      
       // resultCard.remove();
    }

    // 4. Limpiar el gauge
    const gaugeFill = document.getElementById('gauge-fill');
    const gaugeValue = document.getElementById('gauge-value');
    if (gaugeFill) {
        gaugeFill.style.transform = 'rotate(-90deg)';
    }
    if (gaugeValue) {
        gaugeValue.textContent = '0%';
    }
}

function toggleExplanation() {
    const content = document.getElementById('explanation-content');
    if (content) {
        if (content.classList.contains('d-none')) {
            content.classList.remove('d-none');
        } else {
            content.classList.add('d-none');
        }
    }
}


let currentFeature = null;

function toggleFeatureHelp(feature, coef) {
    const panel = document.getElementById("feature-help-content");
    const title = document.getElementById("help-title");
    const text = document.getElementById("help-text");

    // Si no recibe parámetros, solo abre/cierra
    if (feature === undefined) {
        if (currentFeature === null) return;
        if (panel.classList.contains("d-none")) {
            panel.classList.remove("d-none");
        } else {
            panel.classList.add("d-none");
        }
        return;
    }

    // Guardamos el factor actual
    currentFeature = feature;

    // Título
    title.textContent = feature;

    // Explicación según el signo del coeficiente
    if (coef > 0) {
        text.textContent = `Un coeficiente positivo indica que un valor alto de "${feature}" aumenta el riesgo de enfermedad cardíaca.`;
    } else {
        text.textContent = `Un coeficiente negativo indica que un valor alto de "${feature}" disminuye el riesgo de enfermedad cardíaca.`;
    }
    
    // Si no hay factor seleccionado, no hacemos nada
    if (currentFeature === null) return;
    
    // Toggle: si está visible, lo ocultamos; si está oculto, lo mostramos
    if (panel.classList.contains("d-none")) {
        panel.classList.remove("d-none");
    } else {
        panel.classList.add("d-none");
    }

    // Mostrar el panel
    // panel.classList.remove("d-none");
}

// Si hay resultados, ocultamos navegación del formulario
const resultCard = document.querySelector('.result-card');

if (resultCard) {
    // Quitar el paso 1 activo
    const step1 = document.getElementById('step-1');
    if (step1) {
        step1.classList.remove('active');
    }

    // Ocultar botón "Siguiente"
    const nextBtn = document.querySelector('#step-1 .button-group');
    if (nextBtn) {
        nextBtn.style.display = 'none';
    }
}
