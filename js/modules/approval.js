// ── PORTAL APPROVAL ───────────────────────────────────────────────────
function apMediaHtml(m, elId) {
  if (!m || !(isVideo(m) || m.type?.startsWith('image/'))) return `<div id="${elId || ''}" class="apImgPh">${tr('Sem prévia disponível','Preview unavailable')}</div>`;
  const isVid = isVideo(m);
  const url = imgUrl(m.data);
  return isVid
    ? `<video id="${elId}" class="apImg" src="${url}" onerror="this.replaceWith(document.createTextNode('Vídeo indisponível'))" style="width:100%;object-fit:cover;cursor:pointer;" controls playsinline preload="metadata" onclick="event.stopPropagation();openLightbox('${url}',true)"></video>`
    : `<img id="${elId}" class="apImg" src="${url}" onerror="this.replaceWith(document.createTextNode('Prévia indisponível'))" style="width:100%;object-fit:cover;cursor:pointer;" onclick="openLightbox('${url}',false)" alt="">`;
}
function openLightbox(url, isVideo, isPdf) {
  let lb = document.getElementById('mediaLightbox');
  if (!lb) {
    lb = document.createElement('div');
    lb.id = 'mediaLightbox';
    lb.style.cssText = 'display:none;position:fixed;inset:0;background:rgba(0,0,0,.9);z-index:9999;align-items:center;justify-content:center;padding:20px;';
    lb.onclick = e => { if (e.target === lb) closeLightbox(); };
    lb.innerHTML = '<button onclick="closeLightbox()" style="position:absolute;top:14px;right:18px;background:none;border:none;color:#fff;font-size:32px;cursor:pointer;line-height:1;">×</button><div id="mediaLightboxContent" style="max-width:95vw;max-height:90vh;width:100%;height:100%;"></div>';
    document.body.appendChild(lb);
  }
  document.getElementById('mediaLightboxContent').innerHTML = isPdf
    ? `<iframe src="${url}" style="width:90vw;height:88vh;border:none;background:#fff;"></iframe>`
    : isVideo
    ? `<video src="${url}" controls autoplay playsinline style="max-width:95vw;max-height:90vh;"></video>`
    : `<img src="${url}" style="max-width:95vw;max-height:90vh;object-fit:contain;" alt="">`;
  lb.style.display = 'flex';
}
function closeLightbox() { const lb = document.getElementById('mediaLightbox'); if (lb) lb.style.display = 'none'; }
function openDriveImage(img) {
  const images = [...document.querySelectorAll('.dfile img')]; const idx = images.indexOf(img);
  if (idx < 0) return;
  window._driveGallery = images.map(i => i.src); window._driveIndex = idx;
  showDriveGallery();
}
function driveResource(url, name, type) {
  const kind = (type || '').toLowerCase(); const ext = (name || url).split('?')[0].split('.').pop().toLowerCase();
  if (kind.startsWith('video/') || ['mp4','mov','webm','m4v'].includes(ext)) return `<video class="drivePreview" src="${url}" controls preload="metadata"></video>`;
  if (kind === 'application/pdf' || ext === 'pdf') return `<iframe class="drivePreview drivePdf" src="${url}" title="${esc(name || 'PDF')}"></iframe>`;
  if (kind.startsWith('image/') || ['png','jpg','jpeg','gif','webp','svg'].includes(ext)) return `<img class="drivePreview" src="${url}" alt="${esc(name || '')}">`;
  return `<div class="driveOther">📎<br><span>${esc(name || 'Arquivo')}</span><a href="${url}" target="_blank" download>Baixar / abrir</a></div>`;
}
function showDriveGallery() {
  const urls = window._driveGallery || []; const i = window._driveIndex || 0;
  openLightbox(urls[i], false);
  if (urls.length > 1) document.getElementById('mediaLightboxContent').insertAdjacentHTML('beforeend', `<button onclick="window._driveIndex=(window._driveIndex+${urls.length}-1)%${urls.length};showDriveGallery()" class="galleryNav galleryPrev">‹</button><button onclick="window._driveIndex=(window._driveIndex+1)%${urls.length};showDriveGallery()" class="galleryNav galleryNext">›</button><span class="galleryCount">${i + 1}/${urls.length}</span>`);
}
document.addEventListener('click', event => { const img = event.target.closest('.dfile img'); if (img) openDriveImage(img); });
function goApTab(t, btn) {
  document.getElementById('apPaneFeed').style.display = t === 'feed' ? '' : 'none';
  document.getElementById('apPaneStories').style.display = t === 'stories' ? '' : 'none';
  document.querySelectorAll('#apSubNav .apTabBtn').forEach(b => { b.classList.remove('active'); b.style.background = ''; b.style.color = ''; b.style.borderColor = ''; });
  btn.classList.add('active'); btn.style.background = '#18A89A'; btn.style.color = '#fff'; btn.style.borderColor = '#18A89A';
}
async function renderPApproval() {
  if (!CCID) return;
  const en = portalLocale() === 'en-US';
  const allPosts = await loadPosts({ id_cliente: CCID });
  const pend = allPosts.filter(p => p.status === 'aprovacao' && p.ap === 'client');
  document.getElementById('mobilePending').textContent = pend.length || '';
  window._apMedia = {}; pend.forEach(p => { window._apMedia[p.id] = p.media || []; });
  const con = document.getElementById('apList');
  con.innerHTML = `<div id="apSubNav" style="display:flex;gap:8px;margin-bottom:14px;padding-bottom:12px;border-bottom:1px solid var(--b);">
    <button class="apTabBtn active" style="background:#18A89A;color:#fff;border-color:#18A89A;" onclick="goApTab('feed',this)">${en ? 'Feed approvals' : 'Aprovação Feed'}</button>
    <button class="apTabBtn" onclick="goApTab('stories',this)">${en ? 'Story approvals' : 'Aprovação Stories'}</button>
  </div><div id="apPaneFeed"></div><div id="apPaneStories" style="display:none;"></div>`;
  const feedCon = document.getElementById('apPaneFeed');
  let h = '';
  if (!pend.length) { h += `<div class="empty">${en ? 'No posts awaiting approval.' : 'Nenhum post aguardando aprovação.'}</div>`; }
  else h += pend.map(p => {
    const media = p.media || [];
    const isCar = media.length > 1;
    const elId = `apImgEl${p.id}`;
    const imgHtml = media.length ? `<div class="apImgWrap" id="apImgWrap${p.id}" data-idx="0" style="position:relative;">
      ${apMediaHtml(media[0], elId)}
      ${isCar ? `<div style="position:absolute;top:6px;right:6px;background:rgba(0,0,0,.6);color:#fff;font-size:10px;padding:2px 7px;border-radius:9px;">${tr('Carrossel','Carousel')} · ${media.length}</div>
      <button id="apPrev${p.id}" onclick="event.stopPropagation();apCarNav('${p.id}',-1)" style="display:none;position:absolute;left:5px;top:50%;transform:translateY(-50%);background:rgba(0,0,0,.5);color:#fff;border:none;border-radius:50%;width:24px;height:24px;cursor:pointer;font-size:14px;">‹</button>
      <button onclick="event.stopPropagation();apCarNav('${p.id}',1)" style="position:absolute;right:5px;top:50%;transform:translateY(-50%);background:rgba(0,0,0,.5);color:#fff;border:none;border-radius:50%;width:24px;height:24px;cursor:pointer;font-size:14px;">›</button>` : ''}
    </div>` : '<div class="apImgPh">🖼️</div>';
    return `<div class="apcard" id="apc${p.id}" data-aviso="${Number(p.id.slice(1))}">${imgHtml}<div class="apBody"><div class="apMeta">📅${publicationTime(p)} · ${(p.nets || []).join(', ')}</div><div class="apCap">${esc(p.cap)}</div><div class="apActs"><button class="bAppr" onclick="pApprove('${p.id}')">${en ? 'Approve' : 'Aprovar'}</button><button class="bReq" onclick="pReqChange('${p.id}')">${en ? 'Request changes' : 'Solicitar ajuste'}</button></div></div></div>`;
  }).join('');
  feedCon.innerHTML = h;
  focusPortalItem('aprovacao');
  const stCon = document.getElementById('apPaneStories');
  const cs = (await loadStories({ id_cliente: CCID })).sort((a, b) => (b.date || '').localeCompare(a.date || ''));
  if (!cs.length) stCon.innerHTML = `<div class="empty">${tr('Nenhum story.','No stories.')}</div>`;
  else stCon.innerHTML = cs.map(s => {
    const m = s.media && s.media[0];
    return `<div class="apcard">${apMediaHtml(m)}<div class="apBody"><div class="apMeta">📱 Story · 📅${fd(s.date)} · ${s.time || ''} · ${(s.nets || []).join(', ')}</div><div style="margin-top:5px;"><span class="sb s-${s.status}">${sl(s.status)}</span></div></div></div>`;
  }).join('');
}
function apCarNav(pid, dir) {
  const media = (window._apMedia || {})[pid] || []; if (media.length < 2) return;
  const wrap = document.getElementById('apImgWrap' + pid); if (!wrap) return;
  let idx = (parseInt(wrap.dataset.idx) || 0) + dir;
  idx = (idx + media.length) % media.length;
  wrap.dataset.idx = idx;
  const elId = `apImgEl${pid}`;
  const el = document.getElementById(elId);
  const tmp = document.createElement('div'); tmp.innerHTML = apMediaHtml(media[idx], elId);
  el.replaceWith(tmp.firstElementChild);
  const prevBtn = document.getElementById('apPrev' + pid); if (prevBtn) prevBtn.style.display = idx === 0 ? 'none' : '';
}
async function pApprove(pid) {
  const r = await api('posts/aprovar.php', 'POST', { id_post: pid });
  if (!r.sucesso) return;
  document.getElementById('apc' + pid)?.remove();
  toast(tr('Post aprovado!','Post approved!'));
  const remaining = document.getElementById('apPaneFeed').querySelectorAll('.apcard').length;
  document.getElementById('mobilePending').textContent = remaining || '';
  if (!remaining) renderPApproval();
}
function pReqChange(pid) {
  document.getElementById('changeCm').value = '';
  document.getElementById('changeBtnOk').onclick = async () => {
    const txt = document.getElementById('changeCm').value.trim();
    const r = await api('posts/solicitar_alteracao.php', 'POST', { id_post: pid, comentario: txt || null });
    if (!r.sucesso) return;
    closeMo('moChange'); document.getElementById('apc' + pid)?.remove(); toast(tr('Alteração solicitada!','Changes requested!'));
    const remaining = document.getElementById('apPaneFeed').querySelectorAll('.apcard').length;
  document.getElementById('mobilePending').textContent = remaining || '';
    if (!remaining) renderPApproval();
  };
  document.getElementById('moChange').classList.add('open');
}
