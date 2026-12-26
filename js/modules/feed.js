// ── FEED ──────────────────────────────────────────────────────────────
async function renderFeed() {
  const cid = document.getElementById('feedCli').value;
  const periodo = document.getElementById('feedRange')?.value || '30';
  const mv = document.getElementById('feedMonth').value;
  const gs = parseInt(document.getElementById('feedGrid').value) || 9;
  const con = document.getElementById('feedContent');
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">👆</div>Selecione um cliente.</div>'; return; }
  const cli = clients.find(c => c.id === cid);
  const fp = await loadPosts({ id_cliente: cid, mes: mv, periodo, ordem_data: 'asc', limit: window.feedOrderMode ? 100000 : gs });
  const gc = gs === 12 ? 'fg4' : 'fg3';
  const isAdmin = CU && CU.role === 'admin';
  let h = `<div style="display:flex;align-items:center;gap:8px;margin-bottom:12px;">${cli.logo ? `<img src="${imgUrl(cli.logo)}" style="width:28px;height:28px;border-radius:8px;object-fit:contain;background:var(--s2);padding:2px;">` : `<div style="width:28px;height:28px;border-radius:8px;background:${cli.color};display:flex;align-items:center;justify-content:center;font-weight:900;color:#fff;font-size:12px;">${cli.name[0]}</div>`}<div style="font-weight:700;font-size:14px;">${esc(cli.name)}</div></div><div class="${gc}">`;
  for (let i = 0; i < gs; i++) {
    const p = fp[i];
    if (p) {
      const imgSrc = p.media && p.media[0] ? p.media[0].data : p.img;
      const m0 = p.media && p.media[0];
      const isVid = isVideo(m0);
      h += `<div class="fcell" data-post-id="${p.id}" draggable="${window.feedOrderMode ? 'true' : 'false'}" onclick="${window.feedOrderMode ? '' : `openFCell('${p.id}')`}">`;
      if (window.feedOrderMode) h += '<span class="feedDragHandle" title="Arrastar publicação">⠿</span>';
      h += imgSrc ? (isVid ? `<video src="${imgUrl(imgSrc)}" muted preload="none" loading="lazy"></video>` : `<img src="${imgUrl(imgSrc)}" alt="" loading="lazy" decoding="async">`) : '<div class="fcell-ph">🖼️</div>';
      h += `<div class="fcell-ov"><div class="fcell-cap">${esc(p.cap)}</div><div class="fcell-date">${fd(p.date)}</div></div><div class="fcell-st"><span class="sb s-${p.status}" style="font-size:9px;padding:1px 5px;">${sl(p.status)}</span></div></div>`;
    } else {
      h += isAdmin ? `<div class="fcell fcell-empty" onclick="openPostModal()">+</div>` : `<div class="fcell fcell-empty"></div>`;
    }
  }
  h += '</div>'; con.innerHTML = h;
  if (window.feedOrderMode) enableFeedDrag(con);
}
function toggleFeedOrder() { window.feedOrderMode = !window.feedOrderMode; const b = document.getElementById('feedOrderBtn'); b.textContent = window.feedOrderMode ? '✓ Salvar ordem' : '↕ Alterar ordem'; if (!window.feedOrderMode) saveFeedOrder(); else renderFeed(); }
function enableFeedDrag(con) {
  let source = null;
  con.querySelectorAll('[data-post-id]').forEach(cell => {
    cell.addEventListener('dragstart', e => { source = cell; e.dataTransfer.effectAllowed = 'move'; e.dataTransfer.setData('text/plain', cell.dataset.postId); cell.classList.add('dragging'); });
    cell.addEventListener('dragend', () => { cell.classList.remove('dragging'); con.querySelectorAll('.feedDropTarget').forEach(e => e.classList.remove('feedDropTarget')); });
    cell.addEventListener('dragover', e => { e.preventDefault(); if (source !== cell) cell.classList.add('feedDropTarget'); });
    cell.addEventListener('dragleave', () => cell.classList.remove('feedDropTarget'));
    cell.addEventListener('drop', async e => {
      e.preventDefault(); cell.classList.remove('feedDropTarget');
      if (!source || source === cell) return;
      const rect = cell.getBoundingClientRect();
      cell.parentElement.insertBefore(source, e.clientY > rect.top + rect.height / 2 ? cell.nextSibling : cell);
      await saveFeedOrder(con);
    });
  });
}
async function saveFeedOrder(con) { const ids = [...(con || document).querySelectorAll('[data-post-id]')].map(e => e.dataset.postId); if (!ids.length) return; const r = await persist('posts/ordenar.php', 'POST', { posts: ids }); if (r.sucesso) toast('Ordem do feed salva.'); }
async function renderPFeed() {
  if (!CCID) return;
  const mv = document.getElementById('pfMonth')?.value || curMonth();
  const gs = parseInt(document.getElementById('pfGrid')?.value) || 9;
  const fp = await loadPosts({ id_cliente: CCID, mes: mv, visao_cliente: 1, limit: gs });
  const gc = gs === 12 ? 'fg4' : 'fg3';
  let h = `<div class="${gc}">`;
  for (let i = 0; i < gs; i++) {
    const p = fp[i];
    if (p) {
      const imgSrc = p.media && p.media[0] ? p.media[0].data : p.img;
      const m0 = p.media && p.media[0];
      const isVid = isVideo(m0);
      h += `<div class="fcell" onclick="openFCell('${p.id}')">`;
      h += imgSrc ? (isVid ? `<video src="${imgUrl(imgSrc)}" muted preload="none" loading="lazy"></video>` : `<img src="${imgUrl(imgSrc)}" alt="" loading="lazy" decoding="async">`) : '<div class="fcell-ph">🖼️</div>';
      h += `<div class="fcell-ov"><div class="fcell-cap">${esc(p.cap)}</div><div class="fcell-date">${fd(p.date)}</div></div><div class="fcell-st"><span class="sb s-${p.status}" style="font-size:9px;padding:1px 5px;">${sl(p.status)}</span></div></div>`;
    } else h += `<div class="fcell fcell-empty"></div>`;
  }
  h += '</div>';
  const con = document.getElementById('pfContent'); if (con) con.innerHTML = h;
}
async function openFCell(pid) {
  const r = await api('posts/detalhe.php' + qs({ id_post: pid }));
  const p = r.sucesso ? r.post : null; if (!p) return;
  const isTeam = !!CU;
  const viewCms = isTeam ? (p.cms || []) : (p.cms || []).filter(c => !c.isT);
  const cmsH = viewCms.map(c => `<div class="cmItem"><div class="cmAuth">${esc(c.auth)}</div><div class="cmTxt">${esc(c.txt)}</div><div class="cmDate">${fdt(c.date)}</div></div>`).join('') || tr('Sem comentários.','No comments yet.');
  document.getElementById('moFCellT').textContent = fd(p.date);
  const imgSrc = p.media && p.media[0] ? p.media[0].data : p.img;
  const m0 = p.media && p.media[0];
  const isVid = isVideo(m0);
  const fcUrl = imgUrl(imgSrc);
  let h = imgSrc ? (isVid
    ? `<video src="${fcUrl}" style="width:100%;max-height:230px;object-fit:cover;border-radius:9px;margin-bottom:10px;" controls playsinline preload="metadata"></video>`
    : `<img src="${fcUrl}" style="width:100%;max-height:230px;object-fit:cover;border-radius:9px;margin-bottom:10px;cursor:pointer;" onclick="openLightbox('${fcUrl}',false)" alt="">`) : '';
  h += `<div style="font-size:12px;color:var(--ml);margin-bottom:6px;">📅${publicationTime(p)} · ${(p.nets || []).join(', ')}</div>`;
  h += `<div style="font-size:14px;line-height:1.55;white-space:pre-wrap;margin-bottom:11px;">${esc(p.cap)}</div>${p.hashtags ? `<div style="font-size:13px;line-height:1.5;color:var(--m);white-space:pre-wrap;margin-bottom:11px;">${esc(p.hashtags)}</div>` : ''}`;
  if (isTeam) h += `<span class="sb s-${p.status}" style="margin-bottom:11px;display:inline-flex;">${sl(p.status)}</span>`;
  h += `<div class="cmSec" style="margin-top:0;"><div class="cmTitle">${isTeam ? 'Comentários internos' : tr('Seus comentários','Your comments')}</div>${cmsH}`;
  h += `<div class="cmInput" style="margin-top:7px;"><input type="text" id="fCellCm" placeholder="${tr('Comentário…','Comment…')}"  style="flex:1;padding:7px 10px;background:var(--s2);border:1.5px solid var(--b);border-radius:7px;color:var(--tx);font-size:13px;font-family:inherit;outline:none;"><button class="btn ac" onclick="submitFCellCm('${pid}')">${tr('Enviar','Send')}</button></div></div>`;
  if (CU && CU.role === 'admin') h += `<div style="margin-top:9px;"><button class="btn ac" onclick="closeMo('moFCell');openPostEdit('${pid}')">Editar post</button></div>`;
  document.getElementById('moFCellBody').innerHTML = h;
  document.getElementById('moFCell').classList.add('open');
}
async function submitFCellCm(pid) {
  const input = document.getElementById('fCellCm'); const txt = input?.value?.trim(); if (!txt) return;
  const isT = !!CU;
  const auth = CCID ? (clients.find(c => c.id === CCID)?.name || 'Cliente') : (CU?.name || 'Equipe');
  const r = await api('posts/comentario.php', 'POST', { id_post: pid, autor: auth, texto: txt, interno: isT });
  if (!r.sucesso) return;
  if (input) input.value = ''; toast('Comentário enviado!');
}
