// ── NOTIFICATIONS ─────────────────────────────────────────────────────
async function renderNotifs() {
  await loadNotifs();
  const unread = notifs.filter(n => !n.read).length;
  document.getElementById('nDot').style.display = unread ? 'block' : 'none';
  document.getElementById('nCnt').textContent = unread || '';
  const cm = document.getElementById('nCntMob'); if (cm) cm.textContent = unread ? String(unread) : '';
  document.getElementById('nList').innerHTML = !notifs.length ? '<div class="nItem" style="color:var(--ml);">Sem notificações.</div>' : notifs.map(n => `<div class="nItem ${n.read ? '' : 'unread'}" onclick="clickNotif('${n.id}','${n.pid || ''}')"><div class="nTxt">${esc(n.txt)}</div><div class="nTime">${fdt(n.time)}</div></div>`).join('');
}
async function toggleNotif() {
  const p = document.getElementById('nPanel'); p.classList.toggle('open');
  if (p.classList.contains('open')) {
    const unreadIds = notifs.filter(n => !n.read).map(n => n.id);
    if (unreadIds.length) { await api('notificacoes/marcar_lidas.php', 'POST', { ids: unreadIds }); notifs.forEach(n => n.read = true); renderNotifs(); }
  }
}
function clickNotif(nid, pid) { document.getElementById('nPanel').classList.remove('open'); if (pid) { goTab('kanban'); openPostEdit(pid); } }
document.addEventListener('click', e => { const p = document.getElementById('nPanel'), b = document.getElementById('nToggle'); if (p && !p.contains(e.target) && b && !b.contains(e.target)) p.classList.remove('open'); });
