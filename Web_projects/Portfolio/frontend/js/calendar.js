// js/calendar.js
/**
 * Calendar card module.
 * 
 * Responsibilities:
 * - Read the current system date (new Date()).
 * - Format the weekday, day, and month in Polish.
 *   (Hint: new Intl.DateTimeFormat('pl-PL', { weekday: 'long', day: 'numeric', month: 'long' }))
 * - Safely inject the formatted content into the dedicated DOM slot (Zero-XSS).
 */

export function initCalendar() { // Define and export the module function.
  const calendarBox = document.querySelector("#calendar-box");
  // Select the calendar-box element from the current document.
  // querySelector returns the first element matching the CSS selector.
  if (!calendarBox) {
    throw new Error("Nie znaleziono kontenera kalendarza.");
  }

  // Read the user's system date so the current day is always displayed.
  const currentDate = new Date();

  // Intl.DateTimeFormat uses Polish weekday and month names.
  const formatter = new Intl.DateTimeFormat("pl-PL", { // Format the date using the selected locale.
    weekday: "long",
    day: "numeric",
    month: "long",
    year: "numeric",
  });

  // The formatter returns a lowercase Polish date, so capitalize its first letter.
  const formattedDate = formatter.format(currentDate); // format receives currentDate as its argument.
  const readableDate = formattedDate.charAt(0).toLocaleUpperCase("pl-PL")
    + formattedDate.slice(1);

  // textContent inserts text safely without interpreting it as HTML.
  const dateElement = document.createElement("p"); // Create a new in-memory <p> element.
  dateElement.className = "calendar-date"; // Assign the CSS class.
  dateElement.textContent = readableDate; // Set the <p> content.
  calendarBox.append(dateElement); // Append it to the calendar container.
}
