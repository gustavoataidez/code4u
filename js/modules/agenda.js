// ── AGENDA ────────────────────────────────────────────────────────────
function setAgV(v, btn) { agV = v; document.querySelectorAll('.vbtn').forEach(b => b.classList.remove('active')); btn.classList.add('active'); document.getElementById('agList').style.display = v === 'list' ? '' : 'none'; document.getElementById('agCal').style.display = v === 'cal' ? '' : 'none'; renderAgenda(); }
function renderAgenda() { const fc = document.getElementById('fltAgenda').value; agV === 'list' ? renderAgList(fc) : renderCal(fc); }
async function renderAgList(fc) {
  const el = document.getElementById('agList');
  const [pItems, sItems] = await Promise.all([
    loadPosts({ id_cliente: fc || undefined }),
    loadStories({ id_cliente: fc || undefined }),
  ]);
  const items = [
    ...pItems.filter(p => p.date).map(p => ({ ...p, _type: 'post' })),
    ...sItems.filter(s => s.date).map(s => ({ ...s, _type: 'story' })),
  ].sort((a, b) => a.date.localeCompare(b.date) || (a.time || '').localeCompare(b.time || ''));
  if (!items.length) { el.innerHTML = '<div class="empty" style="margin-top:24px"><div class="empty-ico">📅</div>Nenhum post.</div>'; return; }
  el.innerHTML = '<div class="slist">' + items.map(p => {
    const isStory = p._type === 'story';
    const cli = clients.find(c => c.id === p.cid); const d = new Date(p.date + 'T12:00:00'); const nets = (p.nets || []).join(', ');
    const imgSrc = p.media && p.media[0] ? p.media[0].data : p.img;
    const th = imgSrc ? `<img class="sthumb" src="${imgUrl(imgSrc)}" alt="">` : '<div class="sthph">🖼️</div>';
    const cap = isStory ? '📱 Story' : esc(p.cap);
    const onclick = isStory ? `openStoryEdit('${p.id}')` : `openPostEdit('${p.id}')`;
    return `<div class="sitem" onclick="${onclick}"><div class="sdate"><div class="sday">${d.getDate()}</div><div class="smon">${d.toLocaleString('pt-BR', { month: 'short' }).replace('.', '')}</div></div><div class="sdiv"></div>${th}<div class="sinfo"><div class="scli">${cli ? esc(cli.name) : '—'}</div><div class="scap">${cap}</div><div class="smeta">${nets} · ${p.time}</div></div><span class="sb s-${p.status}">${sl(p.status)}</span></div>`;
  }).join('') + '</div>';
}
async function renderCal(fc) {
  const el = document.getElementById('agCal');
  const first = new Date(calY, calM, 1), last = new Date(calY, calM + 1, 0);
  const mName = first.toLocaleString('pt-BR', { month: 'long', year: 'numeric' });
  const mv = `${calY}-${String(calM + 1).padStart(2, '0')}`;
  const [monthPosts, monthStoriesAll] = await Promise.all([
    loadPosts({ id_cliente: fc || undefined, mes: mv }),
    loadStories({ id_cliente: fc || undefined }),
  ]);
  const monthStories = monthStoriesAll.filter(s => s.date && s.date.startsWith(mv));
  const monthItems = [
    ...monthPosts.map(p => ({ ...p, _type: 'post' })),
    ...monthStories.map(s => ({ ...s, _type: 'story' })),
  ];
  let h = `<div class="calHdr"><div class="calTitle">${mName.charAt(0).toUpperCase() + mName.slice(1)}</div><div style="display:flex;gap:5px;"><button class="btn" onclick="calPrev()">← Ant</button><button class="btn" onclick="calNext()">Prox →</button></div></div><div class="calWrap"><div class="calGrid">`;
  ['D', 'S', 'T', 'Q', 'Q', 'S', 'S'].forEach(d => { h += `<div class="calDow">${d}</div>`; });
  for (let i = 0; i < first.getDay(); i++)h += '<div class="calDay om"></div>';
  const today = new Date();
  for (let d = 1; d <= last.getDate(); d++) {
    const ds = `${calY}-${String(calM + 1).padStart(2, '0')}-${String(d).padStart(2, '0')}`;
    const isT = today.getDate() === d && today.getMonth() === calM && today.getFullYear() === calY;
    const dp = monthItems.filter(p => p.date === ds).sort((a, b) => (a.time || '').localeCompare(b.time || ''));
    h += `<div class="calDay${isT ? ' today' : ''}"><div class="calDNum">${d}</div>`;
    dp.slice(0, 3).forEach(p => { const c = clients.find(x => x.id === p.cid); const isStory = p._type === 'story'; const onclick = isStory ? `openStoryEdit('${p.id}')` : `openPostEdit('${p.id}')`; h += `<div class="calEv s-${p.status}" style="background:rgba(0,0,0,.07);" onclick="${onclick}">${isStory ? '📱 ' : ''}${c ? esc(c.name.split(' ')[0]) : 'Post'}</div>`; });
    if (dp.length > 3) h += `<div style="font-size:9px;color:var(--ml);">+${dp.length - 3}</div>`;
    h += '</div>';
  }
  const rem = (7 - ((first.getDay() + last.getDate()) % 7)) % 7;
  for (let i = 0; i < rem; i++)h += '<div class="calDay om"></div>';
  h += '</div></div>'; el.innerHTML = h;
}
function calPrev() { calM--; if (calM < 0) { calM = 11; calY--; } renderAgenda(); }
function calNext() { calM++; if (calM > 11) { calM = 0; calY++; } renderAgenda(); }
