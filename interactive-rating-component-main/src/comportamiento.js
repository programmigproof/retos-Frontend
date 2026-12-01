var formulario = document.getElementById("rating-form");
var thankYouState = document.getElementById("thank-you-state");
const selectedRating = document.getElementById("selected-rating");

if (formulario && thankYouState && selectedRating) {
  formulario.addEventListener("submit", (event) => {
    event.preventDefault();
    const ratingValueform = new FormData(formulario);
    const ratingValue = ratingValueform.get("rating");

    if (!ratingValue) {
      return;
    }

    selectedRating.textContent = ratingValue;
    formulario.hidden = true;
    thankYouState.hidden = false;
    thankYouState.classList.remove("hidden");
  });
}
