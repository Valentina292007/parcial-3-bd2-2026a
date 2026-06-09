// =============================================
// CARRUSEL
// =============================================
document.addEventListener("DOMContentLoaded", function () {
    const slides = document.querySelectorAll(".slide-item");
    const btnPrev = document.getElementById("btn-carrusel-prev");
    const btnNext = document.getElementById("btn-carrusel-next");
    let posicionActual = 0;

    function cambiarSlide(nuevaPosicion) {
        slides[posicionActual].classList.remove("activa");
        if (nuevaPosicion >= slides.length) posicionActual = 0;
        else if (nuevaPosicion < 0) posicionActual = slides.length - 1;
        else posicionActual = nuevaPosicion;
        slides[posicionActual].classList.add("activa");
    }

    if (btnNext && btnPrev) {
        btnNext.addEventListener("click", () => cambiarSlide(posicionActual + 1));
        btnPrev.addEventListener("click", () => cambiarSlide(posicionActual - 1));
    }
});

// =============================================
// REGISTRAR CONSUMO
// =============================================
document.getElementById('form-consumo')?.addEventListener('submit', async function (e) {
    e.preventDefault();

    const select  = document.getElementById('servicio');
    const partes  = select.value.split('|');
    const concepto = partes[0];

    const datos = {
        num_habitacion: document.getElementById('num-hab-consumo').value,
        concepto:       concepto,
        valor:          document.getElementById('monto').value
    };

    try {
        const res = await fetch('server.php?accion=registrar_consumo', {
            method: 'POST',
            headers: { 'Content-Type': 'application/json' },
            body: JSON.stringify(datos)
        });
        const json = await res.json();

        if (json.ok) {
            mostrarToast('Consumo registrado correctamente.');
            document.getElementById('form-consumo').reset();
        } else {
            mostrarToast(json.error || 'Error al registrar consumo.', true);
        }
    } catch (err) {
        mostrarToast('Error de conexión con el servidor.', true);
    }
}); 