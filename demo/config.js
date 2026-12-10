/* ProofVisor interactive demo — runtime configuration.
 *
 * Served at https://proofvisor.com/demo/ so anyone can explore the full
 * console (sessions, policies, attack simulation, live Ed25519 receipts)
 * with zero login. The production console remains at /app/.
 */
window.MOCK_MODE = true;
window.API_BASE = "";

/* Apply the user's saved light/dark theme before first paint so switching
 * routes or reloading never flashes the wrong palette. */
try {
  var t = localStorage.getItem("pv_theme");
  if (t === "light" || t === "dark") {
    document.documentElement.setAttribute("data-theme", t);
  }
} catch (e) {}
