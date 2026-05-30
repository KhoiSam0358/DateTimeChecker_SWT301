const form = document.querySelector("#date-form");
const clearButton = document.querySelector("#clear-button");
const result = document.querySelector("#result");
const fields = {
  day: document.querySelector("#day"),
  month: document.querySelector("#month"),
  year: document.querySelector("#year"),
};

function showResult(message, isValid) {
  result.textContent = message;
  result.classList.toggle("valid", isValid);
  result.classList.toggle("invalid", !isValid);
}

function clearForm() {
  form.reset();
  result.textContent = "";
  result.classList.remove("valid", "invalid");
  fields.day.focus();
}

async function checkDate(event) {
  event.preventDefault();

  const params = new URLSearchParams({
    day: fields.day.value,
    month: fields.month.value,
    year: fields.year.value,
  });

  showResult("Checking...", true);

  try {
    const response = await fetch(`/api/check-date?${params.toString()}`);
    const data = await response.json();
    showResult(data.message, Boolean(data.valid));
  } catch (error) {
    showResult("Cannot connect to DateTimeChecker server.", false);
  }
}

form.addEventListener("submit", checkDate);
clearButton.addEventListener("click", clearForm);

fields.day.focus();
