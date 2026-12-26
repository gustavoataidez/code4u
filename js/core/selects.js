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
function fillMonths() { ['feedMonth', 'pfMonth'].forEach(id => { const el = document.getElementById(id); if (!el) return; el.innerHTML = ''; const now = new Date(); for (let i = -2; i < 5; i++) { const d = new Date(now.getFullYear(), now.getMonth() + i, 1); const val = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`; const lbl = d.toLocaleString(portalLocale(), { month: 'long', year: 'numeric' }); const o = document.createElement('option'); o.value = val; o.textContent = lbl.charAt(0).toUpperCase() + lbl.slice(1); if (i === 0) o.selected = true; el.appendChild(o); } }); }
