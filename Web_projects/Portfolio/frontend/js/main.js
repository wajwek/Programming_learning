// js/main.js
/**
 * Main application entry point (Lab 02).
 * Imports and initializes the individual modules after the DOM tree loads.
 */

import { initTheme } from "./theme.js";
import { initCalendar } from "./calendar.js";
import { initWeather } from "./weather.js";
import { initLinks } from "./links.js";
import { initAuth } from "./auth.js";

function app() {
  console.log("Initializing Lab 02 application...");

  // 1. Initialize the theme (dark or light mode).
  initTheme();

  // 2. Initialize the calendar card.
  initCalendar();

  // 3. Initialize the weather widget (IMGW REST API).
  initWeather("krakow");

  // 4. Initialize the links registry (form, list, and events).
  initLinks();
  initAuth();
}

// Module scripts wait for the HTML document to be parsed by default,
// but direct execution is also valid here:
app();
