"use strict";
const lang = new URLSearchParams(location.search).get("lang");
if ((lang === "hr" || lang === "en") && document.documentElement.lang !== lang) {
  location.replace((lang === "en" ? "en.html" : "index.html") + location.hash);
}
const picker = document.getElementById("choose");
function showFigure() {
  for (const fig of document.querySelectorAll("figure")) {
    fig.hidden = fig.id !== "fig-" + picker.value;
  }
}
picker.addEventListener("change", showFigure);
window.addEventListener("pageshow", showFigure);
showFigure();
