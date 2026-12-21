// ── CONTRACTS ─────────────────────────────────────────────────────────
function renderPContracts() {
  if (!CCID) return;
  const cc = contracts.filter(c => c.cid === CCID).sort((a, b) => b.date.localeCompare(a.date));
  const con = document.getElementById('pCtContent'); if (!con) return;
  let h = '';
  if (!cc.length) h += '<div class="empty"><div class="empty-ico">📄</div>Nenhum documento.</div>';
  else cc.forEach(c => { h += `<div class="ctItem"><div class="ctIco">📄</div><div style="flex:1;"><div class="ctName">${esc(c.name)}</div><div class="ctDate">${fd(c.date)}</div></div><a href="${c.data}" download="${c.name}" style="padding:5px 11px;background:rgba(24,168,154,.08);border:1.5px solid rgba(24,168,154,.25);border-radius:7px;color:#18A89A;font-size:12px;font-weight:600;text-decoration:none;">⬇ Baixar</a></div>`; });
  con.innerHTML = h;
}
