// js/theme.js
/**
 * Theme module (dark or light mode).
 * 
 * Responsibilities:
 * - React to clicks on the theme control.
 * - Toggle the theme class, such as 'dark', on the <body> element.
 * - Persist and read the user's preference in localStorage.
 */

export function initTheme() {
  const themeToggle = document.querySelector("#theme-toggle"); // Find the theme-toggle element.
  const savedThemeKey = "portfolio-theme"; // localStorage key.
  const savedTheme = localStorage.getItem(savedThemeKey); // Read the saved theme.

  if (!themeToggle) {
    throw new Error("Nie znaleziono kontrolki przełączania motywu.");
  }

  // Use only known values to prevent an invalid state.
  const initialTheme = savedTheme === "dark" ? "dark" : "light"; // Set the initial theme.
  applyTheme(initialTheme);

  // A click switches the theme, updates ARIA state, and saves the user's choice.
  themeToggle.addEventListener("click", () => { // Run when the control is clicked.
    const nextTheme = document.body.classList.contains("dark") ? "light" : "dark"; // Toggle the current theme.

    applyTheme(nextTheme);
    localStorage.setItem(savedThemeKey, nextTheme); // Save the key-value pair.
  });

  function applyTheme(theme) {
    const isDark = theme === "dark"; // Check whether the dark theme is active.

    document.body.classList.toggle("dark", isDark); // Add or remove the dark class.
    themeToggle.setAttribute("aria-checked", String(isDark)); // Update the screen-reader state and toggle animation.
  }
}
