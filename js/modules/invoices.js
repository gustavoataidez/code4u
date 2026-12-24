// ── INVOICES ──────────────────────────────────────────────────────────
function openInvModal() { fillSelects(); document.getElementById('moInv').classList.add('open'); }
async function saveInv() {
  const cid = document.getElementById('iCli').value, month = document.getElementById('iMonth').value, val = document.getElementById('iVal').value, due = document.getElementById('iDue').value;
  if (!cid || !month || !val || !due) { toast('Preencha todos os campos.', 'warn'); return; }
  const r = await persist('faturas/salvar.php', 'POST', { id_cliente: cid, mes: month, valor: parseFloat(val), vencimento: due, status: document.getElementById('iStatus').value });
  if (!r.sucesso) return;
  closeMo('moInv'); renderFaturas(); toast('Fatura salva!');
}
async function renderFaturas() {
  const con = document.getElementById('fatContent'); if (!con) return;
  const r = await api('faturas/listar.php');
  invoices = r.sucesso ? (r.faturas || []) : [];
  if (!invoices.length) { con.innerHTML = '<div class="empty"><div class="empty-ico">💰</div>Nenhuma fatura.</div>'; return; }
  const sorted = [...invoices].sort((a, b) => (b.month || '').localeCompare(a.month || ''));
  con.innerHTML = sorted.map(inv => {
    const c = clients.find(x => x.id === inv.cid);
    const [y, m] = inv.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' });
    const paid = inv.status === 'pago';
    return `<div class="invitem ${paid ? 'pago' : ''}"><div class="invico">${paid ? '✅' : '💳'}</div><div class="invinfo"><div class="invref">${c ? esc(c.name) : '—'} · ${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="invmeta">Vence: ${fd(inv.due)} · ${paid ? 'Pago' : 'Pendente'}</div></div><div class="invval" style="color:${paid ? '#16a34a' : 'var(--tx)'};">R$&nbsp;${Number(inv.val).toLocaleString('pt-BR', { minimumFractionDigits: 2 })}</div><button class="btn ${paid ? '' : 'ac'}" style="flex-shrink:0;" onclick="toggleInvStatus('${inv.id}')">${paid ? '↩ Pendente' : '✅ Pago'}</button><button class="btn dn" style="flex-shrink:0;" onclick="delInv('${inv.id}')">Excluir</button></div>`;
  }).join('');
}
async function toggleInvStatus(id) {
  const inv = invoices.find(x => x.id === id); if (!inv) return;
  const novoStatus = inv.status === 'pago' ? 'pendente' : 'pago';
  const r = await persist('faturas/status.php', 'POST', { id_fatura: id, status: novoStatus });
  if (!r.sucesso) return;
  inv.status = novoStatus; renderFaturas(); if (CCID) renderPFin(); toast('Fatura marcada como ' + (novoStatus === 'pago' ? 'paga' : 'pendente') + '.');
}
async function delInv(id) {
  if (!confirm('Excluir esta fatura?')) return;
  const r = await api('faturas/excluir.php', 'POST', { id_fatura: id });
  if (!r.sucesso) return;
  renderFaturas(); toast('Fatura excluída.');
}
async function renderPFin() {
  if (!CCID) return;
  const r = await api('faturas/listar.php' + qs({ id_cliente: CCID }));
  const ci = (r.sucesso ? (r.faturas || []) : []).sort((a, b) => b.month.localeCompare(a.month));
  const con = document.getElementById('pFinContent'); if (!con) return;
  const today = new Date(); today.setHours(0, 0, 0, 0);
  if (!ci.length) { con.innerHTML = '<div class="empty"><div class="empty-ico">💰</div>Nenhuma fatura.</div>'; return; }
  con.innerHTML = ci.map(inv => {
    const due = new Date(inv.due + 'T12:00:00'), diff = Math.ceil((due - today) / 864e5);
    let cc = '', alertH = '';
    if (inv.status === 'pago') cc = 'pago'; else if (diff < 0) { cc = 'venc'; alertH = `<div class="invalert venc">⚠️ Vencida há ${Math.abs(diff)} dia(s)</div>`; } else if (diff <= 5) { cc = 'prox'; alertH = `<div class="invalert prox">⏰ Vence em ${diff} dia(s)</div>`; }
    const [y, m] = inv.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' });
    const ico = inv.status === 'pago' ? '✅' : '💳'; const vc = inv.status === 'pago' ? '#16a34a' : diff < 0 ? '#dc2626' : diff <= 5 ? '#d97706' : '#111';
    return `<div class="invitem ${cc}"><div class="invico">${ico}</div><div class="invinfo"><div class="invref">${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="invmeta">Vence: ${fd(inv.due)} · ${inv.status === 'pago' ? 'Pago' : 'Pendente'}</div>${alertH}</div><div class="invval" style="color:${vc};">R$&nbsp;${Number(inv.val).toLocaleString('pt-BR', { minimumFractionDigits: 2 })}</div></div>`;
  }).join('');
}
