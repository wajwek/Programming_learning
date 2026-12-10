/**
 * Authentication and session management module (auth.js).
 * Follows the patterns from Lecture 3 (ToDoWithBackend).
 * 
 * Engineering and security topics:
 * 1. In-memory token storage:
 *    - The JWT is kept only in a module variable in memory to reduce XSS exposure.
 * 2. Automatic session restoration with an HttpOnly cookie:
 *    - credentials: "include" lets the browser verify the session after a refresh.
 * 3. Simple navigation bar DOM contract:
 *    - #loginBtn       - opens the login dialog
 *    - #userInfo       - user profile container shown after login
 *    - #loggedUsername - displays the logged-in username
 *    - #logoutBtn      - logs the user out
 * 4. Identity event subscriptions:
 *    - The module exports onLoginSuccess and onLogoutSuccess so other modules, such as
 *      links.js, can react to identity changes without complicating main.js.
 */

import {
  authApi,
  setToken,
  onUnauthorized,
  onApiError,
  onApiRecovered
} from "./api.js";

// Authentication event listener registries.
let loginSuccessCallback = null;
let logoutSuccessCallback = null;

export function onLoginSuccess(callback) {
  loginSuccessCallback = callback;
}

export function onLogoutSuccess(callback) {
  logoutSuccessCallback = callback;
}

/**
 * Inject the HTML5 <dialog> modal when it is missing from the HTML file.
 */
function ensureModalExists() {
  if (document.querySelector("#authDialog")) return;

  const modalHtml = `
  <dialog id="authDialog" class="auth-dialog">
    <div class="auth-modal-content">
      <div class="auth-header">
        <h3 id="authTitle">Logowanie do systemu</h3>
        <button id="authCloseBtn" type="button" class="btn-close" aria-label="Zamknij">&times;</button>
      </div>

      <div id="authMessage" class="auth-message" aria-live="polite"></div>

      <form id="authForm" novalidate>
        <div class="form-group">
          <label for="authUsername">Login:</label>
          <input type="text" id="authUsername" name="username" required autocomplete="username" />
        </div>

        <div class="form-group">
          <label for="authPassword">Hasło:</label>
          <input type="password" id="authPassword" name="password" required autocomplete="current-password" />
        </div>

        <div class="form-actions">
          <button type="submit" id="authSubmitBtn" class="btn btn-primary">Zaloguj się</button>
          <button type="button" id="authSwitchBtn" class="btn-link">Nie masz konta? Zarejestruj się</button>
        </div>
      </form>
    </div>
  </dialog>
  `;
  document.body.insertAdjacentHTML("beforeend", modalHtml);
}

/**
 * Update the user identity bar in the navigation.
 */
function updateSessionUI(user) {
  const loggedUsername = document.querySelector("#loggedUsername");
  const userInfo = document.querySelector("#userInfo");
  const loginBtn = document.querySelector("#loginBtn");

  if (user) {
    if (loggedUsername) loggedUsername.textContent = user.username;
    if (userInfo) userInfo.classList.remove("hidden");
    if (loginBtn) loginBtn.classList.add("hidden");
  } else {
    if (loggedUsername) loggedUsername.textContent = "--";
    if (userInfo) userInfo.classList.add("hidden");
    if (loginBtn) loginBtn.classList.remove("hidden");
  }
}

/**
 * Handle user logout internally.
 */
async function handleLogout() {
  await authApi.logout();
  updateSessionUI(null);

  if (typeof logoutSuccessCallback === "function") {
    logoutSuccessCallback();
  }
}

/**
 * Check the active HttpOnly session after the page loads or refreshes.
 */
async function checkSession() {
  try {
    const user = await authApi.getMe();
    if (user && user.username) {
      updateSessionUI(user);
      if (typeof loginSuccessCallback === "function") {
        loginSuccessCallback(user);
      }
      return;
    }
  } catch {
    // No active session or the server is unavailable.
  }
  updateSessionUI(null);
}

/**
 * Initialize the authentication module.
 * Called without arguments from main.js: initAuth();
 */
export function initAuth() {
  // Ensure the modal exists in the DOM.
  ensureModalExists();

  const authDialog = document.querySelector("#authDialog");
  const authTitle = document.querySelector("#authTitle");
  const authMessage = document.querySelector("#authMessage");
  const authForm = document.querySelector("#authForm");
  const authUsername = document.querySelector("#authUsername");
  const authPassword = document.querySelector("#authPassword");
  const authSubmitBtn = document.querySelector("#authSubmitBtn");
  const authSwitchBtn = document.querySelector("#authSwitchBtn");
  const authCloseBtn = document.querySelector("#authCloseBtn");
  const apiStatus = document.querySelector("#api-status");

  let isLoginMode = true;

  function showMessage(text, type = "error") {
    if (!authMessage) return;
    authMessage.textContent = text;
    authMessage.className = `auth-message ${type}`;
    authMessage.style.display = "block";
  }

  function clearMessage() {
    if (!authMessage) return;
    authMessage.textContent = "";
    authMessage.className = "auth-message";
    authMessage.style.display = "none";
    if (authUsername) authUsername.classList.remove("error-field");
    if (authPassword) authPassword.classList.remove("error-field");
  }

  function setMode(loginMode) {
    isLoginMode = loginMode;
    clearMessage();
    if (!authTitle || !authSubmitBtn || !authSwitchBtn) return;

    if (isLoginMode) {
      authTitle.textContent = "Logowanie do systemu";
      authSubmitBtn.textContent = "Zaloguj się";
      authSwitchBtn.textContent = "Nie masz konta? Zarejestruj się";
    } else {
      authTitle.textContent = "Rejestracja nowego konta";
      authSubmitBtn.textContent = "Utwórz konto";
      authSwitchBtn.textContent = "Masz już konto? Zaloguj się";
    }
  }

  function openDialog() {
    setMode(true);
    clearMessage();
    if (authForm) authForm.reset();
    if (authDialog && typeof authDialog.showModal === "function") {
      authDialog.showModal();
    }
  }

  function closeDialog() {
    if (authDialog && typeof authDialog.close === "function") {
      authDialog.close();
    }
    clearMessage();
  }

  // Handle buttons inside the dialog.
  if (authCloseBtn) {
    authCloseBtn.addEventListener("click", closeDialog);
  }

  if (authSwitchBtn) {
    authSwitchBtn.addEventListener("click", () => setMode(!isLoginMode));
  }

  // Handle navigation bar buttons for login and logout.
  document.addEventListener("click", (e) => {
    if (e.target.closest("#loginBtn")) {
      openDialog();
    } else if (e.target.closest("#logoutBtn")) {
      handleLogout();
    }
  });

  // Handle form submission for login and registration.
  if (authForm) {
    authForm.addEventListener("submit", async (e) => {
      e.preventDefault();
      clearMessage();

      const username = authUsername?.value.trim() || "";
      const password = authPassword?.value || "";

      if (username.length < 3) {
        showMessage("Login musi zawierać co najmniej 3 znaki.", "error");
        authUsername?.classList.add("error-field");
        return;
      }
      if (password.length < 8) {
        showMessage("Hasło musi mieć co najmniej 8 znaków.", "error");
        authPassword?.classList.add("error-field");
        return;
      }

      try {
        if (isLoginMode) {
          // 1. Log in and store the JWT in the API client.
          const tokenData = await authApi.login(username, password);
          setToken(tokenData.access_token);

          // 2. Fetch the logged-in user's profile.
          const user = await authApi.getMe();
          updateSessionUI(user);
          closeDialog();

          if (typeof loginSuccessCallback === "function") {
            loginSuccessCallback(user);
          }
        } else {
          // Register a new account.
          await authApi.register(username, password);
          showMessage("Konto zostało pomyślnie utworzone! Możesz się teraz zalogować.", "success");
          setMode(true);
          if (authUsername) authUsername.value = username;
          if (authPassword) authPassword.value = "";
        }
      } catch (err) {
        showMessage(err.message, "error");
      }
    });
  }

  // Handle global session expiration (HTTP 401 from the backend).
  onUnauthorized(() => {
    updateSessionUI(null);
    if (typeof logoutSuccessCallback === "function") {
      logoutSuccessCallback();
    }
  });

  onApiError((error) => {
    if (!apiStatus) return;
    apiStatus.textContent = error.message;
    apiStatus.classList.remove("hidden");
  });

  onApiRecovered(() => {
    apiStatus?.classList.add("hidden");
    if (apiStatus) apiStatus.textContent = "";
  });

  // Verify the active HttpOnly session after a page refresh.
  checkSession();
}
