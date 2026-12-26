// A autenticação, os links de acesso e os dados privados sempre passam pela rede.
self.addEventListener('install', event => event.waitUntil(self.skipWaiting()));
self.addEventListener('activate', event => event.waitUntil(self.clients.claim()));

// A assinatura depende de uma chave VAPID configurada e de consentimento.
self.addEventListener('push', event => {
  let data;
  try { data = event.data?.json(); } catch { return; }
  const tabs = ['home','aprovacao','financeiro','relatorios','atendimento','onboarding','briefing','contratos'];
  const tab = tabs.includes(data?.aba) ? data.aba : 'home';
  const target = new URL('./', self.registration.scope);
  target.searchParams.set('aba',tab);
  if (Number.isSafeInteger(data?.item) && data.item > 0) target.searchParams.set('item',String(data.item));
  event.waitUntil(self.registration.showNotification('Code4U Social Hub', {
    body:'Há uma atualização no seu portal.', icon:'brand/code4u-192.png', data:{url:target.href},
  }));
});
self.addEventListener('notificationclick', event => {
  event.notification.close();
  const url = new URL(event.notification.data?.url || './', self.registration.scope);
  if (url.origin === self.location.origin && url.href.startsWith(self.registration.scope)) {
    event.waitUntil(self.clients.openWindow(url.href));
  }
});
