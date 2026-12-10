// Deployment configuration for the SPA.
//
// Points the console at the hosted ProofVisor API at https://api.proofvisor.com.
//
// SELF-HOSTERS: set API_BASE to your own API origin (bare origin only;
// request paths already include /api/v1). index.html ships a strict meta CSP
// whose connect-src allows only 'self' and https://api.proofvisor.com. If your
// API_BASE is any other origin, the browser will silently block every fetch —
// add your API origin to the connect-src list in index.html in the same change
// that edits this file (CI's "Browser E2E" job makes those exact two edits;
// see .github/workflows/console-api.yml).
//
// Extracted from index.html so that a strict Content-Security-Policy
// (`script-src 'self'`) can be enforced without allowing 'unsafe-inline'.
window.MOCK_MODE = false;
window.API_BASE = "https://api.proofvisor.com";

// Saved preferences from before the ProofVisor rename used "av_" keys
// (theme, tour and onboarding dismissals). Copy each to its "pv_" name
// once so returning visitors keep them, and clear obsolete mode flags.
try {
  var __old = [];
  for (var __i = 0; __i < localStorage.length; __i++) {
    var __k = localStorage.key(__i);
    if (__k && __k.indexOf("av_") === 0 && __k !== "av_live_mode") __old.push(__k);
  }
  __old.forEach(function (k) {
    var pk = "pv_" + k.slice(3);
    if (localStorage.getItem(pk) === null) localStorage.setItem(pk, localStorage.getItem(k));
  });
  ["pv_live_mode", "av_live_mode", "pv_mock_signed_out", "pv_mock_fresh_t0", "pv_mock_fresh_identity", "pv_mock_bigdata", "pv_mock_fastload"].forEach(function (k) {
    localStorage.removeItem(k);
  });
} catch (e) {}

// Apply the SAVED theme before first paint. Without this, a user who
// explicitly chose the theme opposite their OS scheme got a full-page
// flash on every load (CSS defaults follow prefers-color-scheme; the
// explicit data-theme attribute only landed after app.js booted).
// Lives here because the strict CSP (script-src 'self') forbids an
// inline <head> snippet — config.js is the first script to run.
try {
  var __t = localStorage.getItem("pv_theme");
  if (__t === "light" || __t === "dark") document.documentElement.setAttribute("data-theme", __t);
} catch (e) {}
