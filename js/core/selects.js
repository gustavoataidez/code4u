function fillSelects() {
  ['fltCli', 'fltAgenda', 'pCli', 'feedCli', 'rCli', 'rptCli', 'iCli'].forEach(id => {
    const el = document.getElementById(id); if (!el) return;
    const isF = !['pCli', 'rCli', 'iCli'].includes(id);
    el.innerHTML = isF ? `<option value="">${id === 'feedCli' ? 'Selecione um cliente' : 'Todos os clientes'}</option>` : '';
    clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); });
  });
}
function fillDriveSelect() { const el = document.getElementById('driveCli'); if (!el) return; el.innerHTML = '<option value="">Selecione um cliente</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); }
function fillOnbSelect() { const el = document.getElementById('onbCli'); if (!el) return; el.innerHTML = '<option value="">Selecione um cliente</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); }
function fillBfSelect() { const el = document.getElementById('bfCli'); if (!el) return; el.innerHTML = '<option value="">Selecione um cliente</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); }
function fillCtSelect() { const el = document.getElementById('ctCli'); if (!el) return; const cur = el.value; el.innerHTML = '<option value="">Selecione um cliente</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); el.value = cur; }
function renderTeamContracts() {
  const con = document.getElementById('ctTeamContent'); if (!con) return;
  const cid = document.getElementById('ctCli').value;
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">👆</div>Selecione um cliente.</div>'; return; }
  const cc = contracts.filter(c => c.cid === cid).sort((a, b) => b.date.localeCompare(a.date));
  let h = `<div style="margin-bottom:14px;"><div class="dup" style="max-width:350px;position:relative;"><input type="file" accept=".pdf,.doc,.docx,image/*" onchange="uploadTeamContract(event)" style="position:absolute;inset:0;opacity:0;cursor:pointer;width:100%;height:100%;"><div style="font-size:18px;margin-bottom:2px;">📄</div><div style="font-size:12px;color:var(--ml);">Anexar contrato ou proposta</div></div></div>`;
  if (!cc.length) h += '<div class="empty"><div class="empty-ico">📄</div>Nenhum documento.</div>';
  else cc.forEach(c => { h += `<div class="ctItem"><div class="ctIco">📄</div><div style="flex:1;"><div class="ctName">${esc(c.name)}</div><div class="ctDate">${fd(c.date)}</div></div><a href="${c.data}" download="${c.name}" style="padding:5px 11px;background:rgba(24,168,154,.08);border:1.5px solid rgba(24,168,154,.25);border-radius:7px;color:#18A89A;font-size:12px;font-weight:600;text-decoration:none;margin-right:6px;">⬇ Baixar</a><button class="btn dn" onclick="delTeamContract('${c.id}')">Excluir</button></div>`; });
  con.innerHTML = h;
}
function uploadTeamContract(e) { const f = e.target.files[0]; if (!f) return; const cid = document.getElementById('ctCli').value; if (!cid) { toast('Selecione um cliente.', 'err'); return; } const r = new FileReader(); r.onload = ev => { contracts.push({ id: 'ct' + Date.now(), cid: cid, name: f.name, data: ev.target.result, date: new Date().toISOString().slice(0, 10) }); renderTeamContracts(); toast('Documento enviado!'); }; r.readAsDataURL(f); }
function delTeamContract(id) { if (!confirm('Excluir este documento?')) return; contracts = contracts.filter(c => c.id !== id); renderTeamContracts(); toast('Documento excluído.'); }
function fillMonths() { ['feedMonth', 'pfMonth'].forEach(id => { const el = document.getElementById(id); if (!el) return; el.innerHTML = ''; const now = new Date(); for (let i = -2; i < 5; i++) { const d = new Date(now.getFullYear(), now.getMonth() + i, 1); const val = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`; const lbl = d.toLocaleString('pt-BR', { month: 'long', year: 'numeric' }); const o = document.createElement('option'); o.value = val; o.textContent = lbl.charAt(0).toUpperCase() + lbl.slice(1); if (i === 0) o.selected = true; el.appendChild(o); } }); }
