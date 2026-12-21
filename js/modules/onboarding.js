// ── ONBOARDING ────────────────────────────────────────────────────────
const ONB = [
  { l: 'Contrato assinado', r: 'Comercial' }, { l: 'Pagamento confirmado', r: 'Financeiro' }, { l: 'Formulário de briefing preenchido', r: 'Cliente' },
  { l: 'Logo recebida', r: 'Cliente' }, { l: 'Manual da marca recebido', r: 'Cliente' }, { l: 'Fotos e vídeos enviados', r: 'Cliente' },
  { l: 'Acessos ao Instagram', r: 'Cliente' }, { l: 'Acesso ao Facebook Business', r: 'Cliente' }, { l: 'Acesso ao Google Ads', r: 'Cliente' },
  { l: 'Acesso ao Google Analytics', r: 'Equipe' }, { l: 'Acesso ao Tag Manager', r: 'Equipe' }, { l: 'Acesso ao domínio', r: 'Cliente' },
  { l: 'Acesso à hospedagem', r: 'Cliente' }, { l: 'Grupo de WhatsApp criado', r: 'Equipe' }, { l: 'Pasta do Google Drive criada', r: 'Equipe' },
  { l: 'Projeto criado no sistema', r: 'Equipe' }, { l: 'Primeira reunião agendada', r: 'Equipe' }, { l: 'Estratégia aprovada', r: 'Cliente' },
];
async function renderOnboarding() {
  const cid = document.getElementById('onbCli').value; const con = document.getElementById('onbContent'); if (!con) return;
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">✅</div>Selecione um cliente.</div>'; return; }
  if (!onbState[cid]) {
    const r = await api('onboarding/listar.php' + qs({ id_cliente: cid }), 'GET', null, true);
    const state = new Array(ONB.length).fill(false);
    if (r.sucesso) (r.concluidos || []).forEach(i => { if (i >= 0 && i < ONB.length) state[i] = true; });
    onbState[cid] = state;
  }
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
  con.innerHTML = h;
}
async function toggleOnb(cid, idx) {
  if (!onbState[cid]) onbState[cid] = new Array(ONB.length).fill(false);
  const novo = !onbState[cid][idx];
  onbState[cid][idx] = novo; renderOnboarding();
  await persist('onboarding/salvar.php', 'POST', { id_cliente: cid, indice: idx, concluido: novo });
}
