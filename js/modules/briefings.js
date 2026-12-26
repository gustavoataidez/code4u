// ── BRIEFINGS ─────────────────────────────────────────────────────────
const BF = {
  'Social Media': { icon: '📱', fields: [{ id: 'empresa', l: 'Nome da Empresa', t: 'text' }, { id: 'email', l: 'E-mail', t: 'email' }, { id: 'telefone', l: 'Telefone', t: 'text' }, { id: 'atividades', l: 'Principais atividades da empresa', t: 'ta' }, { id: 'tempo', l: 'Há quanto tempo no mercado?', t: 'text' }, { id: 'produtos', l: 'Produtos e/ou serviços', t: 'ta' }, { id: 'sobre', l: 'Conte mais sobre a empresa', t: 'ta' }, { id: 'termos', l: 'Termos que demonstram o que vende', t: 'ta' }, { id: 'vista', l: 'Como quer ser vista?', t: 'ta' }, { id: 'problemas', l: 'Problemas que resolve', t: 'ta' }, { id: 'mvv', l: 'Missão, Visão e Valor', t: 'ta' }, { id: 'fortes', l: 'Pontos fortes', t: 'ta' }, { id: 'fracos', l: 'Pontos fracos', t: 'ta' }, { id: 'diferenciais', l: 'Diferenciais', t: 'ta' }, { id: 'clientes', l: 'Perfil dos clientes (idade, sexo, classe social, etc.)', t: 'ta' }, { id: 'preocupacoes', l: 'Principais preocupações do público', t: 'ta' }, { id: 'mensagens', l: 'Mensagens mais importantes', t: 'ta' }, { id: 'admira', l: 'Empresas do ramo que admira (@ Instagram)', t: 'ta' }, { id: 'concorrentes', l: 'Principais concorrentes (mínimo 3)', t: 'ta' }, { id: 'outros', l: 'Outras informações', t: 'ta' }] },
  'Tráfego Pago': { icon: '💰', fields: [{ id: 'empresa', l: 'Nome da Empresa', t: 'text' }, { id: 'email', l: 'E-mail', t: 'email' }, { id: 'telefone', l: 'Telefone', t: 'text' }, { id: 'atividades', l: 'Principais atividades', t: 'ta' }, { id: 'produtos', l: 'Produtos e/ou serviços', t: 'ta' }, { id: 'ticket', l: 'Ticket médio', t: 'text' }, { id: 'objetivo', l: 'Objetivo com tráfego pago', t: 'sel', opts: ['Gerar mais vendas', 'Gerar mais engajamento', 'Enviar pessoas para site/WhatsApp', 'Crescer perfil', 'Captação de leads'] }, { id: 'metas', l: 'Metas específicas', t: 'ta' }, { id: 'plataformas', l: 'Plataformas para anunciar', t: 'sel', opts: ['Google Ads', 'Meta Ads', 'TikTok Ads', 'LinkedIn Ads'] }, { id: 'orcamento', l: 'Orçamento mensal', t: 'text' }, { id: 'clientes', l: 'Perfil dos clientes', t: 'ta' }, { id: 'criativos', l: 'Possui criativos prontos?', t: 'ta' }, { id: 'tom', l: 'Tom de comunicação', t: 'text' }, { id: 'relatorios', l: 'Como acompanhar resultados?', t: 'sel', opts: ['Relatórios semanais', 'Relatórios quinzenais', 'Relatórios mensais'] }, { id: 'outros', l: 'Outras informações', t: 'ta' }] },
  'Desenvolvimento de Site': { icon: '🌐', fields: [{ id: 'empresa', l: 'Nome da Empresa', t: 'text' }, { id: 'email', l: 'E-mail', t: 'email' }, { id: 'telefone', l: 'Telefone', t: 'text' }, { id: 'atividades', l: 'Principais atividades', t: 'ta' }, { id: 'produtos', l: 'Produtos e/ou serviços', t: 'ta' }, { id: 'sobre', l: 'Conte mais sobre a empresa', t: 'ta' }, { id: 'mvv', l: 'Missão, Visão e Valor', t: 'ta' }, { id: 'fortes', l: 'Pontos fortes', t: 'ta' }, { id: 'fracos', l: 'Pontos fracos', t: 'ta' }, { id: 'diferenciais', l: 'Diferenciais', t: 'ta' }, { id: 'cores', l: 'Cores da empresa', t: 'text' }, { id: 'dominio', l: 'Possui domínio?', t: 'sel', opts: ['Sim', 'Não'] }, { id: 'plataforma_dominio', l: 'Plataforma do domínio', t: 'text' }, { id: 'hospedagem', l: 'Possui hospedagem?', t: 'sel', opts: ['Sim', 'Não'] }, { id: 'site_atual', l: 'Link do site atual', t: 'text' }, { id: 'clientes', l: 'Perfil dos clientes', t: 'ta' }, { id: 'admira', l: 'Sites que admira', t: 'ta' }, { id: 'concorrentes', l: 'Principais concorrentes', t: 'ta' }, { id: 'aparencia', l: 'Aparência esperada', t: 'sel', opts: ['Popular', 'Moderno', 'Minimalista', 'Clean', 'Artístico/Colorido'] }, { id: 'outros', l: 'Outras informações', t: 'ta' }] },
  'Identidade Visual': { icon: '🎨', fields: [{ id: 'empresa', l: 'Nome da Empresa', t: 'text' }, { id: 'significado', l: 'O nome possui algum significado?', t: 'ta' }, { id: 'segmento', l: 'Segmento de atuação', t: 'text' }, { id: 'produtos', l: 'Produtos ou serviços', t: 'ta' }, { id: 'slogan', l: 'A marca possui slogan?', t: 'text' }, { id: 'caracteristicas', l: 'Características da marca', t: 'sel', opts: ['Moderna', 'Premium', 'Sofisticada', 'Minimalista', 'Elegante', 'Jovem', 'Criativa', 'Tecnológica', 'Tradicional', 'Acolhedora'] }, { id: 'cores_usar', l: 'Cores que deseja usar', t: 'text' }, { id: 'cores_nao', l: 'Cores que NÃO deseja usar', t: 'text' }, { id: 'simbolo', l: 'Símbolo ou elemento que gostaria de incluir', t: 'ta' }, { id: 'nao_quer', l: 'O que NÃO quer de forma alguma', t: 'ta' }, { id: 'admira', l: 'Marcas/logotipos que admira', t: 'ta' }, { id: 'historia', l: 'História ou inspiração importante', t: 'ta' }, { id: 'outros', l: 'Outras informações', t: 'ta' }] },
};
async function renderBriefings() {
  const cid = document.getElementById('bfCli').value; const con = document.getElementById('bfContent'); if (!con) return;
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">📋</div>Selecione um cliente.</div>'; return; }
  const loaded = await api('briefing/listar.php' + qs({id_cliente: cid}), 'GET', null, true); if (loaded.sucesso) briefings[cid] = loaded.briefings || {};
  const cb = briefings[cid] || {};
  let h = '<div style="display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap;"><button class="btn" onclick="copyBriefingAll(\'adm\')">Copiar briefing completo</button><button class="btn" onclick="exportBriefingPdf(\'adm\')">Exportar PDF</button></div><div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:11px;">';
  Object.entries(BF).forEach(([type, form]) => { const filled = cb[type]; const done = !!filled; h += `<div style="background:var(--w);border:1.5px solid ${done ? '#18A89A' : 'var(--b)'};border-radius:12px;padding:16px;cursor:pointer;" onclick="openBfForm('${cid}','${type}')"><div style="font-size:26px;margin-bottom:7px;">${form.icon}</div><div style="font-family:'Montserrat',sans-serif;font-weight:800;font-size:14px;margin-bottom:4px;">${briefingLabel(type)}</div><div style="font-size:12px;color:${done ? '#16a34a' : 'var(--ml)'};">${done ? '✅ Preenchido em ' + fd(filled.date) : 'Não preenchido'}</div></div>`; });
  h += '</div>'; con.innerHTML = h;
}
async function renderPBriefing() {
  if (!CCID) return;
  const loaded = await api('briefing/listar.php' + qs({id_cliente: CCID}), 'GET', null, true); if (loaded.sucesso) briefings[CCID] = loaded.briefings || {};
  const cb = briefings[CCID] || {}; const con = document.getElementById('pBfContent'); if (!con) return;
  let h = '<div style="display:flex;gap:8px;margin-bottom:12px;flex-wrap:wrap;"><button class="btn" onclick="copyBriefingAll(\'portal\')">Copiar briefing completo</button><button class="btn" onclick="exportBriefingPdf(\'portal\')">Exportar PDF</button></div><div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(160px,1fr));gap:10px;">';
  Object.entries(BF).forEach(([type, form]) => { const filled = cb[type]; const done = !!filled; h += `<div style="background:var(--w);border:1.5px solid ${done ? '#18A89A' : 'var(--b)'};border-radius:12px;padding:14px;cursor:pointer;" onclick="openBfForm('${CCID}','${type}')"><div style="font-size:24px;margin-bottom:6px;">${form.icon}</div><div style="font-family:'Montserrat',sans-serif;font-weight:800;font-size:13px;margin-bottom:3px;">${briefingLabel(type)}</div><div style="font-size:12px;color:${done ? '#16a34a' : 'var(--ml)'};">${done ? tr('Preenchido','Completed') : tr('Clique para preencher','Fill out brief')}</div></div>`; });
  h += '</div>'; con.innerHTML = h;
  con.querySelector('button').textContent = tr('Copiar briefing completo','Copy full brief');
  con.querySelectorAll('button')[1].textContent = tr('Exportar PDF','Export PDF');
}
function briefingPlainText(cid) {
  const client = clients.find(c => c.id === cid);
  const answers = briefings[cid] || {};
  const lines = [`CODE4U — BRIEFING`, `${tr("Cliente","Client")}: ${client?.name || cid}`, ''];
  Object.entries(BF).forEach(([type, form]) => {
    const saved = answers[type]?.answers || {};
    lines.push(`${form.icon} ${briefingLabel(type)}`);
    form.fields.forEach(field => lines.push(`${briefingLabel(field.l)}\n${String(field.t === 'sel' ? briefingLabel(saved[field.id] || '') : saved[field.id] || '').trim() || '—'}`));
    lines.push('');
  });
  return lines.join('\n');
}
async function ensureBriefingLoaded(cid) {
  const loaded = await api('briefing/listar.php' + qs({id_cliente: cid}), 'GET', null, true);
  if (!loaded.sucesso) { toast(loaded.erro || 'Não foi possível carregar o briefing.', 'err'); return false; }
  briefings[cid] = loaded.briefings || {};
  return true;
}
async function copyBriefingAll(source) {
  const cid = source === 'portal' ? CCID : document.getElementById('bfCli')?.value;
  if (!cid || !(await ensureBriefingLoaded(cid))) return;
  try { await navigator.clipboard.writeText(briefingPlainText(cid)); toast(tr('Briefing copiado.','Brief copied.')); }
  catch (_) { toast('Não foi possível copiar o briefing.', 'err'); }
}
async function exportBriefingPdf(source) {
  const cid = source === 'portal' ? CCID : document.getElementById('bfCli')?.value;
  if (!cid || !(await ensureBriefingLoaded(cid))) return;
  const client = clients.find(c => c.id === cid);
  const printWindow = window.open('', '_blank');
  if (!printWindow) { toast('Permita a abertura da janela para exportar o PDF.', 'warn'); return; }
  const sections = Object.entries(BF).map(([type, form]) => {
    const saved = briefings[cid]?.[type]?.answers || {};
    return `<section><h2>${esc(form.icon + ' ' + briefingLabel(type))}</h2>${form.fields.map(field => `<article><h3>${esc(briefingLabel(field.l))}</h3><p>${esc(String(field.t === 'sel' ? briefingLabel(saved[field.id] || '') : saved[field.id] || '').trim() || '—').replace(/\n/g, '<br>')}</p></article>`).join('')}</section>`;
  }).join('');
  printWindow.document.write(`<!doctype html><html lang="${portalLocale()}"><head><meta charset="utf-8"><title>Briefing — ${esc(client?.name || cid)}</title><style>body{font:14px Arial,sans-serif;color:#202525;margin:36px;line-height:1.5}header{border-bottom:3px solid #18a89a;margin-bottom:24px;padding-bottom:14px}h1{color:#0e7a70}h2{margin-top:28px;padding-bottom:6px;border-bottom:1px solid #18a89a}article{margin:12px 0;break-inside:avoid}h3{font-size:12px;color:#4f5151;margin-bottom:2px}p{margin:0;white-space:pre-wrap}@media print{body{margin:18mm}}</style></head><body><header><h1>Code4U — Briefing</h1><strong>Cliente: ${esc(client?.name || cid)}</strong></header>${sections}<script>window.onload=()=>window.print()<\/script></body></html>`);
  printWindow.document.close();
}
async function openBfForm(cid, type) {
  const form = BF[type]; if (!form) return;
  const loaded = await api('briefing/listar.php' + qs({id_cliente: cid}), 'GET', null, true);
  if (loaded.sucesso) briefings[cid] = loaded.briefings || {};
  const ans = (briefings[cid] || {})[type]?.answers || {};
  let h = '';
  form.fields.forEach(f => {
    const val = ans[f.id] || '';
    h += `<div class="fd"><label>${esc(briefingLabel(f.l))}</label>`;
    if (f.t === 'ta') h += `<textarea id="bff_${f.id}" style="min-height:65px;">${esc(val)}</textarea>`;
    else if (f.t === 'sel') h += `<select id="bff_${f.id}">${(f.opts || []).map(o => `<option value="${esc(o)}" ${val === o ? 'selected' : ''}>${esc(briefingLabel(o))}</option>`).join('')}</select>`;
    else h += `<input type="${f.t || 'text'}" id="bff_${f.id}" value="${esc(val)}">`;
    h += '</div>';
  });
  document.getElementById('moBfT').textContent = `${form.icon} Briefing — ${briefingLabel(type)}`;
  document.getElementById('moBfBody').innerHTML = h;
  document.getElementById('moBfSave').onclick = async () => {
    const answers = {}; form.fields.forEach(f => { const el = document.getElementById('bff_' + f.id); if (el) answers[f.id] = el.value; });
    const saved = await persist('briefing/salvar.php','POST',{id_cliente:cid,tipo:type,answers});
    if (!saved.sucesso) return;
    if (!briefings[cid]) briefings[cid] = {}; briefings[cid][type] = { answers, date: new Date().toISOString().slice(0, 10) };
    closeMo('moBf'); toast(tr('Briefing salvo!','Brief saved.')); if (CCID) renderPBriefing(); else renderBriefings();
  };
  document.getElementById('moBf').classList.add('open');
}

async function renderFeedback() {
  const con=document.getElementById('feedbackContent'); if(!con||!CCID)return;
  const r=await api('feedback/listar.php'+qs({id_cliente:CCID}),'GET',null,true); const rows=r.feedbacks||[];
  con.innerHTML=`<div class="feedbackForm"><label>${tr('Nota','Rating')}</label><select id="fbNota"><option value="5">★★★★★</option><option value="4">★★★★☆</option><option value="3">★★★☆☆</option><option value="2">★★☆☆☆</option><option value="1">★☆☆☆☆</option></select><label>${tr('Comentário','Comment')}</label><textarea id="fbTexto" placeholder="${tr('Conte como foi sua experiência...','Tell us about your experience…')}"></textarea><button class="btn ac" onclick="saveFeedback()">${tr('Enviar feedback','Send feedback')}</button></div><h3>${tr('Feedbacks enviados','Previous feedback')}</h3>${rows.map(x=>`<div class="fbItem"><strong>${'★'.repeat(x.nota)}${'☆'.repeat(5-x.nota)}</strong><div>${esc(x.comentario||'')}</div><small>${fdt(x.criado_em)}</small></div>`).join('')||tr('Nenhum feedback enviado.','No feedback submitted.')}`;
}
async function saveFeedback(){const r=await persist('feedback/salvar.php','POST',{id_cliente:CCID,nota:+document.getElementById('fbNota').value,comentario:document.getElementById('fbTexto').value});if(r.sucesso){toast('Feedback enviado!');renderFeedback();}}
async function renderSugestoes(){const con=document.getElementById('sugestoesContent');if(!con||!CCID)return;const r=await api('sugestoes/listar.php'+qs({id_cliente:CCID}),'GET',null,true);con.innerHTML=`<div class="feedbackForm"><label>${tr('Sugestão','Suggestion')}</label><textarea id="sugTexto" placeholder="${tr('Escreva sua sugestão...','Write your suggestion…')}"></textarea><label>${tr('Anexos','Attachments')}</label><input id="sugAnexos" type="file" multiple accept="image/*,video/*,.pdf,.doc,.docx,.zip"><button class="btn ac" onclick="saveSugestao()">${tr('Enviar sugestão','Send suggestion')}</button></div>${(r.sugestoes||[]).map(s=>`<div class="fbItem"><strong>${fdt(s.criado_em)}</strong><div>${esc(s.texto)}</div><div>${(s.anexos||[]).map(a=>`<a href="${imgUrl(a.arquivo)}" target="_blank">📎 ${esc(a.nome)}</a>`).join(' ')}</div></div>`).join('')||tr('Nenhuma sugestão enviada.','No suggestions submitted.')}`;}
async function saveSugestao(){const txt=document.getElementById('sugTexto').value.trim();if(!txt){toast('Escreva uma sugestão.','warn');return;}const fdta=new FormData();fdta.append('id_cliente',CCID);fdta.append('texto',txt);[...document.getElementById('sugAnexos').files].forEach(f=>fdta.append('anexos[]',f));const r=await persist('sugestoes/salvar.php','POST',fdta);if(r.sucesso){toast('Sugestão enviada!');renderSugestoes();}}
