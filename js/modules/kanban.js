// ── KANBAN ────────────────────────────────────────────────────────────
const ALL_COLS = [
  { k: 'desenvolvimento', l: 'Em desenvolvimento', c: '#7c3aed' },
  { k: 'criacao', l: 'Em criação', c: '#2563eb' },
  { k: 'aprovacao', l: 'Aguardando aprovação', c: '#d97706' },
  { k: 'alteracao', l: 'Alteração solicitada', c: '#dc2626' },
  { k: 'aprovado', l: 'Aprovado', c: '#16a34a' },
  { k: 'agendar', l: 'Agendar', c: '#18A89A' },
  { k: 'agendado', l: 'Agendado', c: '#0e7a70' },
  { k: 'publicado', l: 'Publicado', c: 'var(--m)' },
];
function getColsForUser() {
  return ALL_COLS;
}
async function renderKanban() {
  const fc = document.getElementById('fltCli').value;
  const periodo = document.getElementById('postRange')?.value || '30';
  const board = document.getElementById('kboard'); board.innerHTML = '';
  posts = await loadPosts({ id_cliente: fc || undefined, periodo, ordem_data: 'asc', limit: 100000 });
  getColsForUser().forEach(col => {
    const cp = posts.filter(p => p.status === col.k && (!fc || p.cid === fc));
    const div = document.createElement('div'); div.className = 'kcol';
    div.innerHTML = `<div class="colHdr"><div class="colTitle"><div class="colDot" style="background:${col.c}"></div>${col.l}</div><div class="colCt">${cp.length}</div></div>${!cp.length ? '<div class="empty"><div class="empty-ico">📭</div>Vazio</div>' : ''}`;
    cp.forEach(p => {
      const cli = clients.find(c => c.id === p.cid);
      const hasCliCm = (p.cms || []).some(c => !c.isT);
      const card = document.createElement('div'); card.className = 'pcard'; card.draggable = true; card.dataset.postId = p.id; card.onclick = () => openPostEdit(p.id);
      card.addEventListener('dragstart', ev => { ev.dataTransfer.setData('text/plain', p.id); ev.dataTransfer.effectAllowed = 'move'; });
      const nets = (p.nets || []).map(n => `<span class="cNet">${n}</span>`).join('');
      let visual, capLine;
      if (p.status === 'desenvolvimento') {
        visual = `<div class="cContentBox">${p.cap ? esc(p.cap) : '<span style="color:var(--ml)">Conteúdo em produção...</span>'}</div>`;
        capLine = '';
      } else {
        visual = p.media && p.media[0] ? (isVideo(p.media[0]) ? `<video class="cImg" src="${imgUrl(p.media[0].data)}" muted playsinline preload="metadata"></video>` : `<img class="cImg" src="${imgUrl(p.media[0].data)}" alt="">`) : p.img ? `<img class="cImg" src="${imgUrl(p.img)}" alt="">` : '<div class="cImgPh">🖼️</div>';
        if (p.media?.[0] && !isVideo(p.media[0]) && !p.media[0].type?.startsWith('image/')) visual = '';
        capLine = `<div class="cCap">${esc(p.cap)}</div>`;
      }
      card.innerHTML = `${visual}<div class="cCli">${cli ? esc(cli.name) : '—'}</div>${capLine}<div class="cMeta"><div class="cDate">📅${publicationTime(p)}</div><div style="display:flex;gap:2px;align-items:center;">${hasCliCm ? '<div class="cBadge">💬</div>' : ''}<div class="cNets">${nets}</div></div></div>`;
      card.querySelectorAll('img,video').forEach(media => media.addEventListener('error', () => media.remove()));
      div.appendChild(card);
    });
    board.appendChild(div);
    div.addEventListener('dragover', ev => { ev.preventDefault(); div.classList.add('dragOver'); });
    div.addEventListener('dragleave', () => div.classList.remove('dragOver'));
    div.addEventListener('drop', async ev => { ev.preventDefault(); div.classList.remove('dragOver'); const id = ev.dataTransfer.getData('text/plain'); if (!id) return; const r = await persist('posts/status.php', 'POST', { id_post: id, status: col.k }); if (r.sucesso) { toast('Post movido.'); renderKanban(); } });
  });
  syncWorkflowScroll(board);
}
function syncWorkflowScroll(board) {
  const bar = document.getElementById('kanbanScrollTop');
  if (!bar) return;
  const track = bar.querySelector('.kanbanScrollTrack'), thumb = bar.querySelector('.kanbanScrollThumb');
  const syncSize = () => { const ratio = board.clientWidth / Math.max(board.scrollWidth, board.clientWidth); thumb.style.width = `${Math.max(42, track.clientWidth * ratio)}px`; const max = Math.max(0, track.clientWidth - thumb.offsetWidth); thumb.style.left = `${board.scrollWidth > board.clientWidth ? max * (board.scrollLeft / (board.scrollWidth - board.clientWidth)) : 0}px`; };
  if (!board._kanbanScrollBound) {
    let dragging = false, startX = 0, startLeft = 0;
    const moveTo = x => { const max = Math.max(0, track.clientWidth - thumb.offsetWidth); const left = Math.max(0, Math.min(max, startLeft + x - startX)); thumb.style.left = `${left}px`; board.scrollLeft = max ? left / max * (board.scrollWidth - board.clientWidth) : 0; };
    thumb.addEventListener('pointerdown', ev => { dragging = true; startX = ev.clientX; startLeft = thumb.offsetLeft; thumb.setPointerCapture(ev.pointerId); ev.preventDefault(); });
    thumb.addEventListener('pointermove', ev => { if (dragging) moveTo(ev.clientX); });
    thumb.addEventListener('pointerup', () => { dragging = false; });
    track.addEventListener('pointerdown', ev => { if (ev.target === thumb) return; const rect = track.getBoundingClientRect(); const max = Math.max(0, track.clientWidth - thumb.offsetWidth); const left = Math.max(0, Math.min(max, ev.clientX - rect.left - thumb.offsetWidth / 2)); board.scrollLeft = max ? left / max * (board.scrollWidth - board.clientWidth) : 0; });
    board.addEventListener('scroll', syncSize, { passive: true });
    board.addEventListener('wheel', ev => { if (ev.shiftKey && Math.abs(ev.deltaY) > Math.abs(ev.deltaX)) { ev.preventDefault(); board.scrollLeft += ev.deltaY; } }, { passive: false });
    board._kanbanScrollBound = true;
  }
  requestAnimationFrame(syncSize);
  clearTimeout(board._kanbanResizeTimer);
  board._kanbanResizeTimer = setTimeout(syncSize, 80);
}
