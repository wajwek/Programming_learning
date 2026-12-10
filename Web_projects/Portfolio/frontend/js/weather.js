// js/weather.js
/**
 * Weather data module (IMGW REST API).
 * 
 * Endpoint API: https://danepubliczne.imgw.pl/api/data/synop/station/{stacja}
 * Default station: 'krakow' (or, for example, 'warszawa', 'wroclaw', or 'gdansk')
 * 
 * Key fields in the returned JSON object:
 * - data.stacja              (e.g. "Kraków")
 * - data.temperatura         (e.g. "12.4")
 * - data.cisnienie           (e.g. "1024.2")
 * - data.predkosc_wiatru     (e.g. "3")
 * - data.wilgotnosc_wzgledna (e.g. "78.5")
 * 
 * Responsibilities:
 * - Fetch data asynchronously for the selected station (fetch, async/await, response.ok validation).
 * - Handle loading state and display network errors in the UI without a blocking alert().
 * - Render weather data safely in the dedicated DOM card (Zero-XSS).
 */

export async function initWeather(city = "krakow") {
  const weatherBox = document.querySelector("#weather-box");

  if (!weatherBox) {
    throw new Error("Nie znaleziono kontenera pogody.");
  }

  // Tell the user that data is being fetched from an external API.
  const loadingMessage = document.createElement("p");
  loadingMessage.textContent = "Ładowanie danych pogodowych...";
  weatherBox.append(loadingMessage);

  try {
    // Fetch synoptic data for the Krakow station.
    const response = await fetch(
      `https://danepubliczne.imgw.pl/api/data/synop/station/${encodeURIComponent(city)}`
    );

    // Treat HTTP responses outside the 200-299 range as errors.
    if (!response.ok) {
      throw new Error(`The IMGW server returned status ${response.status}.`);
    }

    const weatherData = await response.json(); // Parse the response as JSON.
    loadingMessage.remove(); // Remove the loading message.
    renderWeather(weatherBox, weatherData);
  } catch (error) {
    loadingMessage.remove();

    // Display the error in the interface instead of using a blocking alert().
    const errorMessage = document.createElement("p");
    errorMessage.textContent =
      "Unable to fetch weather data. Please try again later.";
    errorMessage.className = "weather-error";
    weatherBox.append(errorMessage);

    console.error("Failed to fetch weather data:", error);
  }
}

/**
 * Render data received from the API without using innerHTML.
 * textContent prevents response values from being interpreted as HTML.
 */
function renderWeather(weatherBox, weatherData) {
  const data = [
    ["Stacja", weatherData.stacja],
    ["Temperatura", `${weatherData.temperatura} °C`],
    ["Ciśnienie", `${weatherData.cisnienie} hPa`],
    ["Wiatr", `${weatherData.predkosc_wiatru} m/s`],
  ];

  const weatherDetails = document.createElement("div");
  weatherDetails.className = "weather-details";

  data.forEach(([label, value]) => {
    const detail = document.createElement("p");
    const labelElement = document.createElement("strong");

    labelElement.textContent = `${label}: `;
    detail.append(labelElement, document.createTextNode(value)); // Add the label and text node to the <p> element.
    weatherDetails.append(detail);
  });

  weatherBox.append(weatherDetails);
}
