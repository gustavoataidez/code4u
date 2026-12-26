// ── POST MODAL ────────────────────────────────────────────────────────
// O HTML usa <select> com value "client"/"internal"; o banco usa char "S"/"N" (S = precisa aprovação do cliente).
const apToSN = v => v === 'client' ? 'S' : 'N';
const snToAp = v => v === 'S' || v === 'client' ? 'client' : 'internal';

function toggleMediaContent() {
  document.getElementById('mediaSection').style.display = '';
  document.getElementById('contentSection').style.display = '';
}
function openPostModal() {
  editPid = null; curMedia = [];
  document.getElementById('moPostT').textContent = 'Novo post';
  ['pCap', 'pNotes', 'pContent', 'pHashtags'].forEach(id => document.getElementById(id).value = '');
  document.getElementById('pDate').value = ''; document.getElementById('pTime').value = '12:00';
  document.getElementById('pAp').value = 'client'; document.getElementById('pLinkSec').style.display = 'none';
  document.getElementById('pEditSec').style.display = 'none'; document.getElementById('btnDelPost').style.display = 'none';
  document.getElementById('mediaGrid').innerHTML = '';
  document.getElementById('pStatus').value = 'desenvolvimento'; toggleMediaContent();
  setNets([]); fillSelects(); if (clients.length) document.getElementById('pCli').value = clients[0].id;
  document.getElementById('moPost').classList.add('open');
}
async function openPostEdit(id) {
  const r = await api('posts/detalhe.php' + qs({ id_post: id }));
  const p = r.sucesso ? r.post : null; if (!p) return;
  editPid = id; curMedia = [...(p.media || [])];
  document.getElementById('moPostT').textContent = 'Editar post';
  document.getElementById('pCli').value = p.cid; document.getElementById('pCap').value = p.cap;
  document.getElementById('pDate').value = p.date; document.getElementById('pTime').value = p.time;
  document.getElementById('pAp').value = snToAp(p.ap); document.getElementById('pNotes').value = p.notes || '';
  document.getElementById('pStatus').value = p.status; document.getElementById('btnDelPost').style.display = '';
  document.getElementById('pContent').value = p.content || ''; document.getElementById('pHashtags').value = p.hashtags || ''; toggleMediaContent();
  setNets(p.nets || []);
  renderMediaGrid();
  document.getElementById('pLink').value = '';
  document.getElementById('pLink').placeholder = 'Gere um link para o post salvo';
  document.getElementById('pLinkSec').style.display = p.status === 'aprovacao' && p.ap === 'client' ? '' : 'none'; document.getElementById('pEditSec').style.display = '';
  renderPostCms(p); document.getElementById('moPost').classList.add('open');
}
function renderMediaGrid() {
  const grid = document.getElementById('mediaGrid'); grid.innerHTML = '';
  curMedia.forEach((m, idx) => {
    const wrap = document.createElement('div'); wrap.className = 'mediaTh slideEditor'; wrap.draggable = true; wrap.dataset.slideIndex = idx;
    const isVid = isVideo(m);
    const src = m._pending ? m.data : imgUrl(m.data);
    if (isVid) { const v = document.createElement('video'); v.src = src; wrap.appendChild(v); }
    else { const img = document.createElement('img'); img.src = src; wrap.appendChild(img); }
    const title = document.createElement('strong'); title.textContent = `Slide ${idx + 1}`; wrap.appendChild(title);
    const tools = document.createElement('div'); tools.className = 'slideTools'; tools.innerHTML = `<button type="button" class="btn" onclick="duplicateSlide(${idx})">Duplicar</button>`; wrap.appendChild(tools);
    const edit = document.createElement('button'); edit.type = 'button'; edit.className = 'mediaEdit'; edit.title = 'Editar legenda e conteúdo do slide'; edit.innerHTML = '✎'; edit.onclick = () => openSlideInfoModal(idx);
    const rm = document.createElement('button'); rm.className = 'mediaRm'; rm.textContent = '×'; rm.onclick = () => { curMedia.splice(idx, 1); renderMediaGrid(); };
    wrap.appendChild(edit); wrap.appendChild(rm); grid.appendChild(wrap);
  });
  enableSlideDrag(grid);
}
function enableSlideDrag(grid) { let source = null; grid.querySelectorAll('.slideEditor').forEach(el => { el.addEventListener('dragstart', e => { source = el; el.classList.add('dragging'); e.dataTransfer.effectAllowed = 'move'; }); el.addEventListener('dragend', () => { el.classList.remove('dragging'); grid.querySelectorAll('.slideDropTarget').forEach(x => x.classList.remove('slideDropTarget')); }); el.addEventListener('dragover', e => { e.preventDefault(); if (source !== el) el.classList.add('slideDropTarget'); }); el.addEventListener('dragleave', () => el.classList.remove('slideDropTarget')); el.addEventListener('drop', e => { e.preventDefault(); el.classList.remove('slideDropTarget'); if (!source || source === el) return; const from = Number(source.dataset.slideIndex), to = Number(el.dataset.slideIndex); const [item] = curMedia.splice(from, 1); curMedia.splice(from < to ? to : to, 0, item); renderMediaGrid(); }); }); }
let curSlideIdx = null;
function openSlideInfoModal(idx) {
  curSlideIdx = idx; const m = curMedia[idx];
  document.getElementById('moSlideT').textContent = `Slide ${idx + 1}`;
  document.getElementById('slideCap').value = m.caption || '';
  document.getElementById('slideContent').value = m.content || '';
  document.getElementById('moSlide').classList.add('open');
}
function saveSlideInfo() {
  if (curSlideIdx === null) return;
  curMedia[curSlideIdx].caption = document.getElementById('slideCap').value;
  curMedia[curSlideIdx].content = document.getElementById('slideContent').value;
  closeMo('moSlide'); curSlideIdx = null;
}
let copiedSlide = null;
function copySlide(idx) { copiedSlide = JSON.parse(JSON.stringify({...curMedia[idx], file: undefined, _pending: false})); toast(`Slide ${idx + 1} copiado.`); }
function pasteSlide(idx) { if (!copiedSlide) { toast('Copie um slide primeiro.', 'warn'); return; } curMedia[idx] = {...curMedia[idx], caption: copiedSlide.caption || '', content: copiedSlide.content || ''}; renderMediaGrid(); toast(`Conteúdo colado no slide ${idx + 1}.`); }
function duplicateSlide(idx) { const src = curMedia[idx]; curMedia.splice(idx + 1, 0, {...src, file: src._pending ? src.file : undefined, data: src.data, duplicateOf: src._pending ? null : src.data, _pending: !!src._pending, caption: src.caption || '', content: src.content || ''}); renderMediaGrid(); }
function formatEditor(command) {
  const target = document.getElementById('pCap'); if (!target) return;
  target.focus(); const start = target.selectionStart, end = target.selectionEnd, selected = target.value.slice(start, end);
  if (command === 'undo' || command === 'redo') { document.execCommand(command); return; }
  const wrappers = {bold:['**','**'], italic:['_','_']};
  let replacement = selected;
  if (wrappers[command]) replacement = wrappers[command][0] + (selected || 'texto') + wrappers[command][1];
  else if (command === 'insertUnorderedList') replacement = selected.split('\n').map(line => line ? `- ${line}` : line).join('\n');
  else if (command === 'justifyCenter') replacement = selected.split('\n').map(line => line ? `  ${line}` : line).join('\n');
  else if (command === 'justifyLeft') replacement = selected.replace(/^\s{2}/gm, '');
  target.setRangeText(replacement, start, end, 'select');
}
// Arquivos novos ficam pendentes (com File real) até o save, quando são enviados via FormData.
function handleMedia(e) {
  const files = [...e.target.files]; if (!files.length) return;
  files.forEach(f => curMedia.push({ file: f, data: URL.createObjectURL(f), type: f.type, name: f.name, _pending: true }));
  renderMediaGrid();
}
// Logo do cliente: guarda o File pendente em window._cliLogoFile; preview via blob local.
function handleCliLogo(e) {
  const f = e.target.files[0]; if (!f) return;
  window._cliLogoFile = f;
  const lp = document.getElementById('cLogoPrev'); lp.src = URL.createObjectURL(f); lp.style.display = 'block'; lp.dataset.d = '';
}
function renderPostCms(p) { document.getElementById('pCms').innerHTML = !(p.cms || []).length ? '<div style="color:var(--ml);font-size:13px;">Sem comentários.</div>' : p.cms.map(c => `<div class="cmItem"><div class="cmAuth">${esc(c.auth)}</div><div class="cmTxt">${esc(c.txt)}</div><div class="cmDate">${fdt(c.date)}</div></div>`).join(''); }
async function addCm() {
  if (!editPid) return;
  const input = document.getElementById('newCm'); const txt = input.value.trim(); if (!txt) return;
  const r = await api('posts/comentario.php', 'POST', { id_post: editPid, autor: CU.name, texto: txt, interno: true });
  if (!r.sucesso) return;
  input.value = '';
  const d = await api('posts/detalhe.php' + qs({ id_post: editPid }));
  if (d.sucesso) renderPostCms(d.post);
  toast('Comentário adicionado');
}
async function savePost() {
  const cid = document.getElementById('pCli').value, cap = document.getElementById('pCap').value.trim(), nets = getNets();
  if (!cid || !cap) { toast('Preencha cliente e legenda.', 'warn'); return; }
  if (!nets.length) { toast('Selecione ao menos uma rede.', 'warn'); return; }
  const fdata = new FormData();
  fdata.append('id_cliente', cid);
  nets.forEach(n => fdata.append('redes[]', n));
  fdata.append('legenda', cap);
  fdata.append('data', document.getElementById('pDate').value);
  fdata.append('hora', document.getElementById('pTime').value);
  fdata.append('aprovacao', apToSN(document.getElementById('pAp').value));
  fdata.append('observacoes', document.getElementById('pNotes').value);
  fdata.append('conteudo', document.getElementById('pContent').value);
  fdata.append('hashtags', document.getElementById('pHashtags').value);
  fdata.append('midias_meta', JSON.stringify(curMedia.map((m, i) => ({ordem: i + 1, arquivo: m._pending ? null : m.data, pendente: m._pending ? m.name : null, duplicar_de: m.duplicateOf || null, caption: m.caption || '', content: m.content || ''}))));
  fdata.append('status', editPid ? document.getElementById('pStatus').value : 'desenvolvimento');
  if (editPid) fdata.append('id_post', editPid);
  curMedia.forEach(m => { if (m._pending) fdata.append('midias[]', m.file); else fdata.append('midias_existentes[]', m.data); });
  const r = await persist('posts/salvar.php', 'POST', fdata);
  if (!r.sucesso) return;
  toast(editPid ? 'Post atualizado!' : 'Post criado!');
  closeMo('moPost');
  renderKanban(); if (CU) renderClients();
}
async function deletePost() {
  if (!editPid || !confirm('Excluir?')) return;
  const r = await api('posts/excluir.php', 'POST', { id_post: editPid });
  if (!r.sucesso) return;
  closeMo('moPost'); renderKanban(); toast('Post excluído.');
}
async function copyPostLink() {
  const id = editPid;
  if (!id) return;
  const input = document.getElementById('pLink');
  if (!input.value) {
    const result = await api('posts/link.php', 'POST', { acao: 'gerar', id_post: id });
    if (!result.sucesso || editPid !== id) return;
    const link = new URL(location.pathname, location.origin);
    link.hash = 'approve=' + result.token;
    input.value = link.href;
  }
  try {
    await navigator.clipboard.writeText(input.value);
    toast('Link copiado! Válido por 48 horas e uma resposta.');
  } catch {
    input.select();
    toast('Selecione e copie o link manualmente.', 'warn');
  }
}
