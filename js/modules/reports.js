// ── REPORTS ───────────────────────────────────────────────────────────
async function loadReports(filters) {
  const r = await api('relatorios/listar.php' + qs(filters || {}));
  return r.sucesso ? (r.relatorios || []) : [];
}
let pendRptFile = null, editRid = null;
async function openRptModal() {
  fillSelects(); editRid = null; pendRptFile = null;
  document.getElementById('rResumo').value = '';
  document.getElementById('rFname').textContent = '';
  document.getElementById('rCli').value = ''; document.getElementById('rType').value = 'social';
  document.getElementById('rMonth').value = curMonth();
  await renderRptList();
  document.getElementById('moRpt').classList.add('open');
}
async function renderRptList() {
  let box = document.getElementById('rptListBox');
  if (!box) {
    box = document.createElement('div'); box.id = 'rptListBox'; box.style.cssText = 'max-height:220px;overflow-y:auto;margin-bottom:14px;border-bottom:1px solid var(--b);padding-bottom:10px;';
    document.querySelector('#moRpt .md').insertBefore(box, document.querySelector('#moRpt .fd'));
  }
  const list = await loadReports({});
  box.innerHTML = !list.length ? '<div style="color:var(--ml);font-size:12px;">Nenhum relatório cadastrado.</div>' : list.map(r => {
    const c = clients.find(x => x.id === r.cid);
    const [y, m] = (r.month || '').split('-'); const ml = y ? new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'short', year: 'numeric' }) : '';
    return `<div style="display:flex;align-items:center;gap:8px;padding:6px 0;font-size:12px;border-bottom:1px solid var(--b);"><span style="flex:1;">${r.type === 'social' ? '📱' : '📈'} ${c ? esc(c.name) : '—'} · ${ml}</span><a href="${imgUrl(r.file)}" target="_blank" style="color:#18A89A;">Ver</a><button class="btn" style="padding:2px 8px;" onclick="editRpt('${r.id}')">Editar</button><button class="btn dn" style="padding:2px 8px;" onclick="delRpt('${r.id}')">Excluir</button></div>`;
  }).join('');
}
async function editRpt(id) {
  const list = await loadReports({}); const r = list.find(x => x.id === id); if (!r) return;
  editRid = id; pendRptFile = null;
  document.getElementById('rResumo').value = r.resumo || '';
  document.getElementById('rCli').value = r.cid; document.getElementById('rType').value = r.type;
  document.getElementById('rMonth').value = r.month; document.getElementById('rFname').textContent = r.name || '';
}
async function delRpt(id) {
  if (!confirm('Excluir este relatório?')) return;
  const r = await api('relatorios/excluir.php', 'POST', { id_relatorio: id });
  if (!r.sucesso) return;
  toast('Relatório excluído.'); renderRptList(); if (CCID) renderPRpts();
}
function handleRptFile(e) { const f = e.target.files[0]; if (!f) return; pendRptFile = f; document.getElementById('rFname').textContent = f.name; }
async function saveRpt() {
  const cid = document.getElementById('rCli').value, type = document.getElementById('rType').value, month = document.getElementById('rMonth').value;
  if (!cid || !month) { toast('Preencha todos os campos.', 'warn'); return; }
  if (!editRid && !pendRptFile) { toast('Selecione um arquivo.', 'warn'); return; }
  const fdata = new FormData();
  fdata.append('id_cliente', cid); fdata.append('tipo', type); fdata.append('mes', month);
  fdata.append('resumo', document.getElementById('rResumo').value);
  if (editRid) fdata.append('id_relatorio', editRid);
  if (pendRptFile) fdata.append('arquivo', pendRptFile);
  const r = await persist('relatorios/salvar.php', 'POST', fdata);
  if (!r.sucesso) return;
  toast('Relatório salvo!');
  editRid = null; pendRptFile = null; document.getElementById('rFname').textContent = '';
  closeMo('moRpt'); renderRptList(); renderRptTab(); if (CCID) renderPRpts();
}
async function renderRptTab() {
  const con = document.getElementById('rptTeamContent'); if (!con) return;
  const cid = document.getElementById('rptCli')?.value || '';
  const list = await loadReports({ id_cliente: cid || undefined });
  if (!list.length) { con.innerHTML = '<div class="empty"><div class="empty-ico">📊</div>Nenhum relatório.</div>'; return; }
  con.innerHTML = list.sort((a, b) => b.month.localeCompare(a.month)).map(r => {
    const c = clients.find(x => x.id === r.cid);
    const [y, m] = r.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' });
    const url = imgUrl(r.file);
    return `<div class="ritem"><div class="rico">${r.type === 'social' ? '📱' : '📈'}</div><div class="rinfo"><div class="rname">${c ? esc(c.name) : '—'} · ${r.type === 'social' ? 'Social Media' : 'Tráfego Pago'} — ${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="rmeta">${esc(r.name || '')}</div></div><a class="rdl" href="${url}" target="_blank">👁 Ver</a><button class="btn" onclick="openRptModal();setTimeout(()=>editRpt('${r.id}'),300)">Editar</button><button class="btn dn" onclick="delRpt('${r.id}');renderRptTab()">Excluir</button></div>`;
  }).join('');
}
async function renderPRpts() {
  if (!CCID) return; const cr = (await loadReports({ id_cliente: CCID })).sort((a, b) => b.month.localeCompare(a.month));
  const con = document.getElementById('pRptContent'); if (!con) return;
  if (!cr.length) { con.innerHTML = tr('Nenhum relatório.','No reports available.'); return; }
  con.innerHTML = cr.map(r => {
    const [y, m] = r.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString(portalLocale(), { month: 'long', year: 'numeric' });
    const url = imgUrl(r.file); const isPdf = /\.pdf$/i.test(r.file || '');
    const survey = `<form class="feedbackForm" onsubmit="avaliarRelatorio(event,'${r.id}')">
      <label>${tr('Satisfação com o mês, de 0 a 10','Monthly satisfaction, from 0 to 10')}
        <input type="number" name="nota" min="0" max="10" step="1" required value="${r.nota ?? ''}">
      </label><button class="btn">${tr('Enviar avaliação','Submit rating')}</button>
    </form>`;
    return survey + `<div class="ritem" data-aviso="${Number(r.id.slice(3))}" style="cursor:pointer;" onclick="marcarRelatorioAberto('${r.id}');${isPdf ? `openLightbox('${url}',false,true)` : `window.open('${url}','_blank')`}"><div class="rico">${r.type === 'social' ? '📱' : '📈'}</div><div class="rinfo"><div class="rname">${r.type === 'social' ? 'Social Media' : tr('Tráfego Pago','Paid advertising')} — ${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="rmeta">${esc(r.name || '')}</div></div><a class="rdl" href="${url}" download="${esc(r.name || '')}" onclick="event.stopPropagation();marcarRelatorioAberto('${r.id}')">⬇ ${tr('Baixar','Download')}</a></div>`;
  }).join('');
  focusPortalItem('relatorios');
}

async function avaliarRelatorio(event, id) {
  event.preventDefault();
  const nota = Number(event.currentTarget.elements.nota.value);
  const response = await persist('relatorios/satisfacao.php', 'POST', { id_relatorio: id, nota });
  if (response.sucesso) toast(tr('Avaliação registrada.','Rating saved.'));
}

function marcarRelatorioAberto(id) {
  if (CCID) api('relatorios/abrir.php','POST',{ id_relatorio:id },true);
}
