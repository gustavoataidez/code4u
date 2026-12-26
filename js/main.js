// ── INIT ──────────────────────────────────────────────────────────────
async function initApp() {
  document.getElementById('pStatus')?.addEventListener('change', toggleMediaContent);
  try {
    if (checkAccessRoute()) return;
    const a = await checkApprovalRoute();
    const c = checkClientRoute();

    if (a) return;
    if (c) return;

    await restoreSession();
  } catch (e) {
    console.error("Erro na inicialização:", e);
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initApp);
} else {
  initApp();
}

if ('serviceWorker' in navigator && window.isSecureContext) {
  navigator.serviceWorker.register('./sw.js').catch(() => console.warn('Service worker indisponível.'));
}
