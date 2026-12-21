// ── STORIES ───────────────────────────────────────────────────────────
const STORY_COLS = [
  { k: 'criacao', l: 'Em criação', c: '#2563eb' },
  { k: 'agendar', l: 'Agendar', c: '#18A89A' },
  { k: 'agendado', l: 'Agendado', c: '#0e7a70' },
];
let editSid = null, curStMedia = [];
function fillStCli() { const el = document.getElementById('stCli'); if (!el) return; const cur = el.value; el.innerHTML = '<option value="">Todos os clientes</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); el.value = cur; }
function fillStorySelect() { const el = document.getElementById('sCli'); el.innerHTML = ''; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); }
function getStNets() { return [...document.querySelectorAll('#sNets .nchip.on')].map(e => e.dataset.n); }
function setStNets(ns) { document.querySelectorAll('#sNets .nchip').forEach(e => e.classList.toggle('on', ns && ns.includes(e.dataset.n))); }
async function renderStories() {
  const fc = document.getElementById('stCli').value;
  const board = document.getElementById('stBoard'); board.innerHTML = '';
  stories = await loadStories({ id_cliente: fc || undefined });
  STORY_COLS.forEach(col => {
    const sp = stories.filter(s => s.status === col.k && (!fc || s.cid === fc));
    const div = document.createElement('div'); div.className = 'kcol';
    div.innerHTML = `<div class="colHdr"><div class="colTitle"><div class="colDot" style="background:${col.c}"></div>${col.l}</div><div class="colCt">${sp.length}</div></div>${!sp.length ? '<div class="empty"><div class="empty-ico">📭</div>Vazio</div>' : ''}`;
    sp.forEach(s => {
      const cli = clients.find(c => c.id === s.cid);
      const card = document.createElement('div'); card.className = 'pcard'; card.onclick = () => openStoryEdit(s.id);
      const nets = (s.nets || []).map(n => `<span class="cNet">${n}</span>`).join('');
      const m = s.media && s.media[0];
      let media;
      if (m) { media = (m.type && m.type.startsWith('video/')) ? `<video class="cImg" src="${imgUrl(m.data)}"></video>` : `<img class="cImg" src="${imgUrl(m.data)}" alt="">`; }
      else media = '<div class="cImgPh">📱</div>';
      card.innerHTML = `${media}<div class="cCli">${cli ? esc(cli.name) : '—'}</div><div class="cMeta"><div class="cDate">📅${fd(s.date)} ${s.time || ''}</div><div class="cNets">${nets}</div></div>`;
      div.appendChild(card);
    });
    board.appendChild(div);
  });
}
function openStoryModal() {
  editSid = null; curStMedia = [];
  document.getElementById('moStoryT').textContent = 'Novo story';
  document.getElementById('sDate').value = ''; document.getElementById('sTime').value = '12:00';
  document.getElementById('sMediaGrid').innerHTML = '';
  document.getElementById('sEditSec').style.display = 'none'; document.getElementById('btnDelStory').style.display = 'none';
  setStNets([]); fillStorySelect(); if (clients.length) document.getElementById('sCli').value = clients[0].id;
  document.getElementById('moStory').classList.add('open');
}
function openStoryEdit(id) {
  const s = stories.find(x => x.id === id); if (!s) return;
  editSid = id; curStMedia = [...(s.media || [])];
  document.getElementById('moStoryT').textContent = 'Editar story';
  fillStorySelect(); document.getElementById('sCli').value = s.cid;
  document.getElementById('sDate').value = s.date; document.getElementById('sTime').value = s.time;
  document.getElementById('sStatus').value = s.status;
  setStNets(s.nets || []); renderStoryMediaGrid();
  document.getElementById('sEditSec').style.display = ''; document.getElementById('btnDelStory').style.display = '';
  document.getElementById('moStory').classList.add('open');
}
// curStMedia agora guarda File objects pendentes (upload via FormData) e/ou {data:nome,type} já salvos.
function handleStoryMedia(e) {
  const files = [...e.target.files]; if (!files.length) return;
  files.forEach(f => curStMedia.push({ file: f, data: URL.createObjectURL(f), type: f.type, name: f.name, _pending: true }));
  renderStoryMediaGrid();
}
function renderStoryMediaGrid() { const grid = document.getElementById('sMediaGrid'); grid.innerHTML = ''; curStMedia.forEach((m, idx) => { const wrap = document.createElement('div'); wrap.className = 'mediaTh'; const isVid = isVideo(m); const src = m._pending ? m.data : imgUrl(m.data); if (isVid) { const v = document.createElement('video'); v.src = src; wrap.appendChild(v); } else { const img = document.createElement('img'); img.src = src; wrap.appendChild(img); } const rm = document.createElement('button'); rm.className = 'mediaRm'; rm.textContent = '×'; rm.onclick = () => { curStMedia.splice(idx, 1); renderStoryMediaGrid(); }; wrap.appendChild(rm); grid.appendChild(wrap); }); }
async function saveStory() {
  const cid = document.getElementById('sCli').value, nets = getStNets();
  if (!cid) { toast('Selecione o cliente.', 'warn'); return; }
  if (!nets.length) { toast('Selecione ao menos uma rede.', 'warn'); return; }
  if (!curStMedia.length) { toast('Anexe ao menos uma mídia.', 'warn'); return; }
  const fdata = new FormData();
  fdata.append('id_cliente', cid);
  nets.forEach(n => fdata.append('redes[]', n));
  fdata.append('data', document.getElementById('sDate').value);
  fdata.append('hora', document.getElementById('sTime').value);
  fdata.append('status', editSid ? document.getElementById('sStatus').value : 'criacao');
  if (editSid) fdata.append('id_story', editSid);
  curStMedia.forEach(m => { if (m._pending) fdata.append('midias[]', m.file); else fdata.append('midias_existentes[]', m.data); });
  const r = await persist('stories/salvar.php', 'POST', fdata);
  if (!r.sucesso) return;
  toast(editSid ? 'Story atualizado!' : 'Story criado!');
  closeMo('moStory'); renderStories();
}
async function deleteStory() {
  if (!editSid || !confirm('Excluir story?')) return;
  const r = await api('stories/excluir.php', 'POST', { id_story: editSid });
  if (!r.sucesso) return;
  closeMo('moStory'); renderStories(); toast('Story excluído.');
}
