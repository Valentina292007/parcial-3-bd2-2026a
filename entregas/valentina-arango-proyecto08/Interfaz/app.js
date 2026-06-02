// =====================================
// LÓGICA DE MOVIMIENTO DEL CARRUSEL
// =====================================
document.addEventListener("DOMContentLoaded", function () {
    const slides = document.querySelectorAll(".slide-item");
    const btnPrev = document.getElementById("btn-carrusel-prev");
    const btnNext = document.getElementById("btn-carrusel-next");
    let posicionActual = 0;

    function cambiarSlide(nuevaPosicion) {
        // Le quitamos la clase 'activa' a la foto actual para que se oculte
        slides[posicionActual].classList.remove("activa");

        // Si se pasa del final, regresa a la primera foto
        if (nuevaPosicion >= slides.length) {
            posicionActual = 0;
        } 
        // Si se pasa del principio, va a la última foto
        else if (nuevaPosicion < 0) {
            posicionActual = slides.length - 1;
        } 
        // Si está en el rango normal, cambia a ese número de foto
        else {
            posicionActual = nuevaPosicion;
        }

        // Le ponemos la clase 'activa' a la nueva foto para que aparezca
        slides[posicionActual].classList.add("activa");
    }

    // Escuchar los clics en los botones
    if (btnNext && btnPrev) {
        btnNext.addEventListener("click", function () {
            cambiarSlide(posicionActual + 1);
        });

        btnPrev.addEventListener("click", function () {
            cambiarSlide(posicionActual - 1);
        });
    }

    // [OPCIONAL] Si quieres que se mueva solo cada 5 segundos, quita las barras '//' de abajo:
    // setInterval(() => { cambiarSlide(posicionActual + 1); }, 5000);
});