const pushUrl = 'notificacoes/assinatura.php';
async function setupPush() {
  const button = document.getElementById('portalPush');
  if (!('serviceWorker' in navigator) || !('Notification' in window) || !('PushManager' in window)) return;
  const config = await api(pushUrl,'GET',null,true);
  const local = ['localhost','127.0.0.1'].includes(location.hostname);
  if (!config.sucesso || (!config.chave && !local)) return;
  const registration = await navigator.serviceWorker.ready;
  const current = await registration.pushManager.getSubscription();
  button.hidden = false;
  const refresh = active => {
    button.textContent = !config.chave ? tr('Testar aviso','Test notification') :
      active ? tr('Desativar push','Disable push') : tr('Ativar push','Enable push');
    button.setAttribute('aria-pressed', String(active));
  };
  refresh(!!current);
  button.onclick = async () => {
    button.disabled = true;
    try {
      const subscription = await registration.pushManager.getSubscription();
      if (subscription && config.chave) {
        const response = await api(pushUrl,'POST',{acao:'remover',endpoint:subscription.endpoint});
        if (!response.sucesso) return;
        await subscription.unsubscribe();
        refresh(false);
        return;
      }
      if (await Notification.requestPermission() !== 'granted') {
        toast(tr('Permita notificações no navegador.','Allow notifications in your browser.'),'warn');
        return;
      }
      if (!config.chave) {
        await registration.showNotification('Code4U Social Hub', {
          body:tr('Teste local de notificação.','Local notification test.'),
          icon:'brand/code4u-192.png', data:{url:location.origin + location.pathname},
        });
        return;
      }
      const sub = await registration.pushManager.subscribe({userVisibleOnly:true,applicationServerKey:config.chave});
      const response = await api(pushUrl,'POST',{acao:'assinar',...sub.toJSON()});
      if (!response.sucesso) { await sub.unsubscribe(); return; }
      refresh(true);
    } catch {
      toast(tr('Não foi possível configurar o push.','Could not configure push notifications.'),'err');
    } finally {
      button.disabled = false;
    }
  };
}
