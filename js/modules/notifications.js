// ── NOTIFICATIONS ─────────────────────────────────────────────────────
async function renderNotifs() {
  await loadNotifs();
  const unread = notifs.filter(n => !n.read).length;
  document.getElementById('nDot').style.display = unread ? 'block' : 'none';
  document.getElementById('nCnt').textContent = unread || '';
  const cm = document.getElementById('nCntMob'); if (cm) cm.textContent = unread ? String(unread) : '';
  document.getElementById('nList').innerHTML = !notifs.length ? '<div class="nItem" style="color:var(--ml);">Sem notificações.</div>' : notifs.map(n => `<div class="nItem ${n.read ? '' : 'unread'}" onclick="clickNotif('${n.id}','${n.pid || ''}',${Number(n.ticket) || 0})"><div class="nTxt">${esc(n.txt)}</div><div class="nTime">${fdt(n.time)}</div></div>`).join('');
}
async function toggleNotif() {
  const p = document.getElementById('nPanel'); p.classList.toggle('open');
  if (p.classList.contains('open')) {
    const unreadIds = notifs.filter(n => !n.read).map(n => n.id);
    if (unreadIds.length) { await api('notificacoes/marcar_lidas.php', 'POST', { ids: unreadIds }); notifs.forEach(n => n.read = true); renderNotifs(); }
  }
}
function clickNotif(nid, pid, ticket) { if (ticket) goTab('atendimento', null, ticket); document.getElementById('nPanel').classList.remove('open'); if (pid) { goTab('kanban'); openPostEdit(pid); } }
document.addEventListener('click', e => { const p = document.getElementById('nPanel'), b = document.getElementById('nToggle'); if (p && !p.contains(e.target) && b && !b.contains(e.target)) p.classList.remove('open'); });

async function renderAvisos() {
  const panel = document.getElementById('avisoContent');
  const r = await api('notificacoes/configurar.php');
  if (!r.sucesso) return;
  const options = clients.map(c => `<option value="${c.id}">${esc(c.name)}</option>`).join('');
  panel.innerHTML = `<form class="feedbackForm" id="avisoForm">
    <label>Cliente<select name="cliente">${options}</select></label>
    <label>E-mail para notificações<input name="email" type="email"></label>
    <label>WhatsApp com código do país<input name="whatsapp" type="tel"></label>
    <button class="btn ac">Salvar canais</button>
    </form>
    <form class="feedbackForm" id="avisoAgenda">
      <label>Evento<select name="evento"><option value="reuniao">Reunião</option>
        <option value="contrato">Contrato pendente</option><option value="briefing">Briefing pendente</option></select></label>
      <label>Data e hora no fuso do cliente<input type="datetime-local" name="data"></label>
      <button class="btn ac" value="criar">Agendar</button><button class="btn" value="encerrar">Encerrar lembretes</button>
    </form>
    <h3>Fila de envio</h3><div id="avisoFila"></div>
    <h3>Lembretes em horas</h3><p>Separe intervalos com vírgulas. Valores negativos antecedem o vencimento ou a reunião. Deixe vazio para desativar lembretes.</p>
    <div id="avisoRegras"></div>`;
  const fila = document.getElementById('avisoFila');
  for (const item of r.fila || []) {
    const row = document.createElement('p');
    const cliente = clients.find(c => c.id === 'c' + item.id_cliente);
    row.textContent = [cliente?.name, item.evento, item.canal, item.estado,
      item.tentativas + ' tentativa(s)', item.erro].filter(Boolean).join(' · ');
    fila.append(row);
  }
  if (!fila.childElementCount) fila.textContent = 'Nenhum envio registrado.';
  const form = document.getElementById('avisoForm');
  const clientId = () => form.elements.cliente.value;
  form.elements.cliente.onchange = () => {
    const contact = r.contatos.find(c => 'c' + c.id_cliente === clientId());
    form.elements.email.value = contact?.email || '';
    form.elements.whatsapp.value = contact?.whatsapp || '';
  };
  form.elements.cliente.onchange();
  form.onsubmit = async event => {
    event.preventDefault();
    const data = { id_cliente: clientId(), email: form.elements.email.value, whatsapp: form.elements.whatsapp.value };
    if ((await persist('notificacoes/configurar.php','POST',data)).sucesso) {
      toast('Canais salvos.');
      await renderAvisos();
    }
  };
  const agenda = document.getElementById('avisoAgenda');
  agenda.onsubmit = async event => {
    event.preventDefault();
    const data = { id_cliente:clientId(), evento:agenda.elements.evento.value,
      data:agenda.elements.data.value, acao:event.submitter.value };
    if ((await persist('notificacoes/agenda.php','POST',data)).sucesso) toast('Lembretes atualizados.');
  };
  for (const [evento, horas] of Object.entries(r.regras)) {
    const row = document.createElement('form');
    row.className = 'feedbackForm';
    const input = document.createElement('input');
    input.value = horas.join(', ');
    const button = document.createElement('button');
    button.className = 'btn';
    button.textContent = 'Salvar';
    row.append(evento, input, button);
    row.onsubmit = async event => {
      event.preventDefault();
      const hours = input.value.trim() ? input.value.split(',').map(h => Number(h.trim())) : [];
      if ((await persist('notificacoes/configurar.php','POST',{ evento, horas:hours })).sucesso) toast('Regra salva.');
    };
    document.getElementById('avisoRegras').append(row);
  }
}
