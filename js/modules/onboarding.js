// ── ONBOARDING ────────────────────────────────────────────────────────
const ONB = [
  { l: 'Contrato assinado', r: 'Comercial' }, { l: 'Pagamento confirmado', r: 'Financeiro' }, { l: 'Formulário de briefing preenchido', r: 'Cliente' },
  { l: 'Logo recebida', r: 'Cliente' }, { l: 'Manual da marca recebido', r: 'Cliente' }, { l: 'Fotos e vídeos enviados', r: 'Cliente' },
  { l: 'Acessos ao Instagram', r: 'Cliente' }, { l: 'Acesso ao Facebook Business', r: 'Cliente' }, { l: 'Acesso ao Google Ads', r: 'Cliente' },
  { l: 'Acesso ao Google Analytics', r: 'Equipe' }, { l: 'Acesso ao Tag Manager', r: 'Equipe' }, { l: 'Acesso ao domínio', r: 'Cliente' },
  { l: 'Acesso à hospedagem', r: 'Cliente' }, { l: 'Grupo de WhatsApp criado', r: 'Equipe' }, { l: 'Pasta do Google Drive criada', r: 'Equipe' },
  { l: 'Projeto criado no sistema', r: 'Equipe' }, { l: 'Primeira reunião agendada', r: 'Equipe' }, { l: 'Estratégia aprovada', r: 'Cliente' },
];
async function loadServiceChoices(cid) {
  const container = document.getElementById('cServices');
  container.replaceChildren();
  container.dataset.ready = '0';
  if (CU?.role !== 'admin') return;
  const [models, existing] = await Promise.all([
    api('onboarding/configurar.php'),
    cid ? api('onboarding/listar.php' + qs({ id_cliente: cid })) : { sucesso: true, servicos: [] },
  ]);
  if (!models.sucesso || !existing.sucesso || editCid !== cid) return;
  for (const service of Object.keys(models.modelos)) {
    const label = document.createElement('label');
    const input = document.createElement('input');
    input.type = 'checkbox';
    input.value = service;
    input.checked = existing.servicos.includes(service);
    label.append(input, ' ' + service);
    container.append(label);
  }
  container.dataset.ready = '1';
}
async function editOnboardingModel() {
  const r = await api('onboarding/configurar.php');
  if (!r.sucesso) return;
  const box = document.getElementById('onbModels');
  box.replaceChildren();
  for (const [service, tasks] of Object.entries(r.modelos)) {
    const form = document.createElement('form');
    form.className = 'feedbackForm';
    const textarea = document.createElement('textarea');
    textarea.value = tasks.join('\n');
    const button = document.createElement('button');
    button.className = 'btn';
    button.textContent = 'Salvar modelo';
    form.append(service, textarea, button);
    form.onsubmit = async event => {
      event.preventDefault();
      const itens = textarea.value.split('\n').map(line => line.trim()).filter(Boolean);
      if ((await persist('onboarding/configurar.php', 'POST', { servico: service, itens })).sucesso) {
        toast('Modelo salvo. Reabra e salve o cadastro do cliente para aplicar.');
      }
    };
    box.append(form);
  }
}
async function saveOnboardingTask(id, changes, portal) {
  const r = await persist('onboarding/tarefa.php', 'POST', { id_tarefa: id, ...changes });
  if (r.sucesso) await renderOnboarding(portal);
}
async function renderOnboarding(portal = false) {
  const cid = portal ? CCID : document.getElementById('onbCli').value;
  const con = document.getElementById(portal ? 'portalOnboarding' : 'onbContent'); if (!con) return;
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">✅</div>Selecione um cliente.</div>'; return; }
  const r = await api('onboarding/listar.php' + qs({ id_cliente: cid }));
  if (!r.sucesso) return;
  const admin = !portal && CU?.role === 'admin';
  const controls = admin ? '<button class="btn" onclick="editOnboardingModel()">Editar modelos</button><div id="onbModels"></div>' : '';
  if (r.servicos.length || portal) {
    con.innerHTML = controls + (r.tarefas.length ? r.tarefas.map(task => {
      const id = Number(task.id_tarefa);
      const checked = task.concluido === 'S';
      const allowed = portal || task.responsavel === 'equipe';
      const settings = admin ? `<form onsubmit="event.preventDefault();saveOnboardingTask(${id},{responsavel:this.elements.responsavel.value,prazo:this.elements.prazo.value},false)">
        <select name="responsavel"><option value="cliente">Cliente</option><option value="equipe" ${task.responsavel === 'equipe' ? 'selected' : ''}>Equipe</option></select>
        <input type="date" name="prazo" value="${task.prazo || ''}"><button class="btn">Salvar</button></form>` : '';
      return `<div class="onbCard" data-aviso="${id}"><label><input type="checkbox" ${checked ? 'checked' : ''} ${allowed ? '' : 'disabled'}
        onchange="saveOnboardingTask(${id},{concluido:this.checked},${portal})"> ${esc(task.descricao)}</label>
        <p>${task.responsavel === 'cliente' ? tr('Cliente','Client') : tr('Equipe','Team')} · ${fd(task.prazo)}</p>${settings}</div>`;
    }).join('') : '<div class="empty">' + tr('Nenhum item atribuído.','No tasks assigned.') + '</div>');
    if (portal) focusPortalItem('onboarding');
    return;
  }
  onbState[cid] = ONB.map((_, index) => r.concluidos.includes(index));
  const state = onbState[cid]; const done = state.filter(Boolean).length; const pct = Math.round(done / ONB.length * 100);
  let h = `<div class="onbCard"><div style="display:flex;align-items:center;justify-content:space-between;"><div style="font-family:'Montserrat',sans-serif;font-weight:800;">${done}/${ONB.length} concluídos</div><div style="font-family:'Montserrat',sans-serif;font-weight:800;font-size:18px;color:${pct === 100 ? '#16a34a' : '#18A89A'};">${pct}%</div></div><div class="onbBar"><div class="onbFill" style="width:${pct}%;background:${pct === 100 ? '#16a34a' : '#18A89A'};"></div></div></div>`;
  const rColors = { Comercial: '#7c3aed', Financeiro: '#d97706', Cliente: '#18A89A', Equipe: '#2563eb' };
  ['Comercial', 'Financeiro', 'Cliente', 'Equipe'].forEach(grp => {
    const steps = ONB.map((s, i) => ({ ...s, i })).filter(s => s.r === grp);
    const gDone = steps.filter(s => state[s.i]).length;
    h += `<div class="onbCard"><div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:10px;"><div style="display:flex;align-items:center;gap:7px;"><div style="width:7px;height:7px;border-radius:50%;background:${rColors[grp] || '#888'};"></div><div style="font-weight:700;font-size:13px;">${grp}</div></div><div style="font-size:12px;color:var(--ml);">${gDone}/${steps.length}</div></div>`;
    steps.forEach(s => { const ck = state[s.i]; h += `<div class="onbItem" onclick="toggleOnb('${cid}',${s.i})"><div class="onbCheck ${ck ? 'done' : ''}"></div><div class="onbLabel ${ck ? 'done' : ''}">${esc(s.l)}</div></div>`; });
    h += '</div>';
  });
  con.innerHTML = controls + h;
}
async function toggleOnb(cid, idx) {
  if (!onbState[cid]) onbState[cid] = new Array(ONB.length).fill(false);
  const novo = !onbState[cid][idx];
  onbState[cid][idx] = novo;
  await persist('onboarding/salvar.php', 'POST', { id_cliente: cid, indice: idx, concluido: novo });
  renderOnboarding();
}
