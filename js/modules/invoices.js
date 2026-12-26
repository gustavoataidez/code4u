// ── INVOICES ──────────────────────────────────────────────────────────
function invoiceCosts(inv) {
  const e = inv.encargos;
  if (!e || (!e.multa && !e.juros)) return '';
  const en = portalLocale() === 'en-US';
  const money = value => value.toLocaleString(portalLocale(), {style:'currency',currency:'BRL'});
  return `<div class="invoiceCosts">${en ? 'Principal' : 'Principal'} ${money(inv.val)} ·
    ${en ? 'Late fee' : 'Multa'} ${money(e.multa)} · ${en ? 'Interest' : 'Juros'} ${money(e.juros)}</div>`;
}
function invoiceHistory(invoice) {
  if (!invoice.historico?.length) return '';
  return `<details><summary>${tr('Histórico','History')}</summary>${invoice.historico.map(event =>
    `<p>${event.status === 'pago' ? (event.origem === 'Asaas' ? tr('Pagamento pelo Asaas','Asaas payment') : tr('Baixa manual','Manual payment')) : tr('Reaberta','Reopened')} · ${fdt(event.data)}${event.ator ? ' · Usuário ' + event.ator : ''}</p>`
  ).join('')}</details>`;
}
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
  if (!invoices.length) {
    con.innerHTML = '<button class="btn" onclick="configurarRecorrencia()">Recorrência mensal</button> <button class="btn" onclick="configurarEncargos()">Juros e multas</button><div class="empty">Nenhuma fatura.</div>';
    return;
  }
  const today = new Date().toLocaleDateString('sv-SE', { timeZone: 'America/Sao_Paulo' });
  const open = invoices.filter(inv => inv.status !== 'pago');
  const total = list => list.reduce((sum, inv) => sum + Math.round((inv.encargos?.total ?? inv.val) * 100), 0) / 100;
  const currency = value => value.toLocaleString('pt-BR', { style: 'currency', currency: 'BRL' });
  const metrics = [
    ['Receita recorrente', currency(r.recorrente || 0)],
    ['Em aberto', currency(total(open))],
    ['Vencido', currency(total(open.filter(inv => inv.due && inv.due < today)))],
  ];
  const summary = `<div class="financeMetrics">${metrics.map(([label, value]) =>
    `<div><span>${label}</span><strong>${value}</strong></div>`).join('')}</div>
    <button class="btn" onclick="configurarRecorrencia()">Recorrência mensal</button> <button class="btn" onclick="configurarEncargos()">Juros e multas</button>`;
  const sorted = [...invoices].sort((a, b) => (b.month || '').localeCompare(a.month || ''));
  con.innerHTML = summary + sorted.map(inv => {
    const c = clients.find(x => x.id === inv.cid);
    const [y, m] = inv.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString(portalLocale(), { month: 'long', year: 'numeric' });
    const paid = inv.status === 'pago';
    const tax = inv.notaFiscal ? `<a class="btn" href="${imgUrl(inv.notaFiscal)}" download>Nota fiscal</a>` :
      `<label class="btn contractUpload">Anexar NF<input type="file" accept="application/pdf" onchange="anexarNota(this,'${inv.id}')"></label>`;
    const fees = !inv.asaas && !paid ? `<button class="btn" onclick="configurarEncargos('${inv.id}')">Encargos da fatura</button>` : '';
    const actions = inv.asaas ? `<span>Asaas · ${esc(inv.asaas)}</span>` :
      `<button class="btn ${paid ? '' : 'ac'}" onclick="toggleInvStatus('${inv.id}')">${paid ? '↩ Pendente' : 'Marcar como paga'}</button>
       <button class="btn dn" onclick="delInv('${inv.id}')">Excluir</button>
       ${r.asaas && !paid ? `<button class="btn" onclick="emitirCobranca('${inv.id}','PIX')">Emitir Pix</button>
       <button class="btn" onclick="emitirCobranca('${inv.id}','BOLETO')">Emitir boleto</button>
       <button class="btn" onclick="vincularAsaas('${inv.cid}')">Vincular cliente Asaas</button>` : ''}`;
    return `<div class="invitem ${paid ? 'pago' : ''}"><div class="invico">${paid ? '✅' : '💳'}</div><div class="invinfo"><div class="invref">${c ? esc(c.name) : '—'} · ${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="invmeta">Vence: ${fd(inv.due)} · ${paid ? 'Pago' : 'Pendente'}</div>${invoiceCosts(inv)}${invoiceHistory(inv)}</div><div class="invval" style="color:${paid ? '#16a34a' : 'var(--tx)'};">R$&nbsp;${Number(inv.encargos?.total ?? inv.val).toLocaleString('pt-BR', { minimumFractionDigits: 2 })}</div>${actions}${tax}${fees}</div>`;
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
  invoices = ci;
  const con = document.getElementById('pFinContent'); if (!con) return;
  const timezone = clients.find(c => c.id === CCID)?.fuso || 'America/Sao_Paulo';
  const today = new Date().toLocaleDateString('sv-SE',{timeZone:timezone});
  if (!ci.length) { con.innerHTML = tr('Nenhuma fatura.','No invoices.'); return; }
  con.innerHTML = ci.map(inv => {
    const diff = inv.due ? (Date.parse(inv.due) - Date.parse(today)) / 864e5 : NaN;
    let cc = '', alertH = '';
    if (inv.status === 'pago') cc = 'pago'; else if (diff < 0) { cc = 'venc'; alertH = `<div class="invalert venc">⚠️ Vencida há ${Math.abs(diff)} dia(s)</div>`; } else if (diff <= 5) { cc = 'prox'; alertH = `<div class="invalert prox">⏰ Vence em ${diff} dia(s)</div>`; }
    const [y, m] = inv.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString(portalLocale(), { month: 'long', year: 'numeric' });
    const en = portalLocale() === 'en-US';
    const statusLabel = inv.status === 'pago' ? (en ? 'Paid' : 'Paga') : diff < 0 ? (en ? 'Overdue' : 'Vencida') : (en ? 'Open' : 'Em aberto');
    if (en && alertH) alertH = `<div class="invalert ${cc}">${diff < 0 ? 'Overdue by' : 'Due in'} ${Math.abs(diff)} day(s)</div>`;
    const ico = inv.status === 'pago' ? '✅' : '💳'; const vc = inv.status === 'pago' ? '#16a34a' : diff < 0 ? '#dc2626' : diff <= 5 ? '#d97706' : '#111';
    return `<div class="invitem ${cc}" data-aviso="${Number(inv.id.slice(3))}"><div class="invico">${ico}</div><div class="invinfo"><div class="invref">${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="invmeta">${en ? 'Due' : 'Vencimento'} · ${fd(inv.due)} · ${statusLabel}</div>${alertH}${invoiceCosts(inv)}${invoiceHistory(inv)}${paymentDetails(inv)}</div><div class="invval" style="color:${vc};">R$&nbsp;${Number(inv.encargos?.total ?? inv.val).toLocaleString('pt-BR', { minimumFractionDigits: 2 })}</div></div>`;
  }).join('');
  focusPortalItem('financeiro');
}

function paymentDetails(inv) {
  const tax = inv.notaFiscal ? `<a class="btn" href="${imgUrl(inv.notaFiscal)}" download>${tr('Baixar nota fiscal','Download tax invoice')}</a>` : '';
  if (inv.status === 'pago') return tax;
  const pix = inv.pix ? `<button class="btn" onclick="copyPix('${inv.id}')">${tr('Copiar Pix','Copy Pix code')}</button>` : '';
  const qr = inv.qr && /^[a-zA-Z0-9+/]+=*$/.test(inv.qr)
    ? `<img width="180" alt="QR Code Pix" src="data:image/png;base64,${inv.qr}">` : '';
  const boleto = inv.boleto && /^https:\/\/(?:[a-z0-9-]+\.)*asaas\.com\//i.test(inv.boleto)
    ? `<a class="btn" href="${encodeURI(inv.boleto)}" target="_blank" rel="noopener">${tr('Baixar boleto','Download bank slip')}</a>` : '';
  return pix + qr + boleto + tax;
}
async function copyPix(id) {
  const pix = invoices.find(inv => inv.id === id)?.pix;
  if (!pix) return;
  try { await navigator.clipboard.writeText(pix); toast('Código Pix copiado.'); }
  catch { prompt('Copie o código Pix', pix); }
}
async function vincularAsaas(cid) {
  const customer = prompt('Identificador do cliente no Asaas');
  if (customer && (await persist('financeiro/cliente.php','POST',{id_cliente:cid,customer})).sucesso) toast('Cliente vinculado.');
}
async function emitirCobranca(id,tipo) {
  if (!confirm('Emitir cobrança ' + tipo + ' no Asaas para esta fatura?')) return;
  const r = await persist('financeiro/cobranca.php','POST',{id_fatura:id,tipo});
  if (r.sucesso) toast('Cobrança registrada.');
  await renderFaturas();
}

function configurarRecorrencia() {
  const options = clients.map(c => `<option value="${c.id}">${esc(c.name)}</option>`).join('');
  const panel = document.getElementById('fatContent');
  const form = document.createElement('form');
  form.className = 'feedbackForm';
  form.innerHTML = `<label>Cliente<select name="cliente">${options}</select></label>
    <label>Valor<input type="number" min="0.01" step="0.01" name="valor" required></label>
    <label>Dia de vencimento<input type="number" min="1" max="31" name="dia" required></label>
    <label>Início<input type="month" name="inicio" required></label>
    <label>Fim opcional<input type="month" name="fim"></label>
    <button class="btn ac" value="salvar">Salvar recorrência</button>
    <button class="btn" value="pausar" formnovalidate>Pausar</button>`;
  form.onsubmit = async event => {
    event.preventDefault();
    const fields = form.elements;
    const data = { id_cliente:fields.cliente.value, valor:fields.valor.value, dia:Number(fields.dia.value),
      inicio:fields.inicio.value, fim:fields.fim.value, acao:event.submitter.value };
    if ((await persist('financeiro/recorrencia.php','POST',data)).sucesso) {
      toast('Recorrência atualizada.');
      await renderFaturas();
    }
  };
  panel.prepend(form);
}

async function anexarNota(input, id) {
  if (!input.files.length) return;
  const form = new FormData();
  form.append('id_fatura',id);
  form.append('arquivo',input.files[0]);
  if ((await persist('faturas/nota.php','POST',form)).sucesso) await renderFaturas();
}

async function configurarEncargos(id = null) {
  const invoice = invoices.find(i => i.id === id);
  const panel = document.getElementById('fatContent');
  document.getElementById('feesForm')?.remove();
  const form = document.createElement('form');
  form.id = 'feesForm';
  form.className = 'feedbackForm';
  form.innerHTML = `<h3>${invoice ? 'Encargos desta fatura' : 'Encargos para novas faturas'}</h3>
    <label>Cliente<select name="cliente"></select></label>
    <label>Multa única (%)<input type="number" name="multa" min="0" max="100" step="0.0001" required></label>
    <label>Juros simples (%)<input type="number" name="juros" min="0" max="100" step="0.0001" required></label>
    <label>Base contratual<select name="base" required><option value="">Selecione</option>
      <option value="30">Mensal · 30 dias</option><option value="365">Anual · 365 dias</option></select></label>
    <p>Informe somente valores previstos em contrato. A multa e os juros começam após o vencimento.</p>
    <button class="btn ac" value="salvar">Salvar</button>
    ${invoice ? '' : '<button class="btn" value="desativar" formnovalidate>Desativar para novas faturas</button>'}
    <button class="btn" type="button" onclick="this.form.remove()">Cancelar</button>`;
  const fields = form.elements;
  for (const c of clients) fields.cliente.add(new Option(c.name,c.id));
  if (invoice) {
    fields.cliente.value = invoice.cid;
    fields.cliente.disabled = true;
  }
  const fill = async () => {
    const selected = fields.cliente.value;
    const r = invoice ? {regra:invoice.regra} : await api('financeiro/encargos.php' + qs({id_cliente:selected}));
    if (selected !== fields.cliente.value) return;
    fields.multa.value = r.regra?.multa ?? '';
    fields.juros.value = r.regra?.juros ?? '';
    fields.base.value = r.regra?.base_dias ?? '';
  };
  fields.cliente.onchange = fill;
  form.onsubmit = async event => {
    event.preventDefault();
    const acao = invoice ? 'aplicar' : event.submitter.value === 'desativar' ? 'desativar' : 'configurar';
    const data = {acao,id_cliente:fields.cliente.value,id_fatura:id,multa:fields.multa.value,
      juros:fields.juros.value,base_dias:Number(fields.base.value)};
    if ((await persist('financeiro/encargos.php','POST',data)).sucesso) {
      toast('Encargos atualizados.');
      await renderFaturas();
    }
  };
  panel.prepend(form);
  form.scrollIntoView({block:'center'});
  await fill();
}
