// ── DRIVE ─────────────────────────────────────────────────────────────
async function renderDrive() {
  if (!CCID) return;
  if (!driveFiles[CCID]) driveFiles[CCID] = {};
  posts = await loadPosts({ id_cliente: CCID }); // garante que os posts do cliente estão disponíveis para o Drive, mesmo sem passar pelo Kanban
  const con = document.getElementById('driveContent'); const pathEl = document.getElementById('dpath');
  const search = (document.getElementById('pDriveSearch')?.value || '').toLowerCase().trim();
  if (search) {
    let h = '<div class="dgrid">'; let found = 0;
    posts.filter(p => p.cid === CCID && (p.img || p.media?.length) && ('post ' + fd(p.date)).includes(search)).forEach(p => { const img = p.media && p.media[0] ? p.media[0].data : p.img; h += `<div class="dfile"><img src="${imgUrl(img)}" alt=""><div class="dfile-name">Post ${fd(p.date)}</div></div>`; found++; });
    Object.entries(driveFiles[CCID] || {}).forEach(([f, files]) => files.filter(fl => fl.name.toLowerCase().includes(search)).forEach(fl => { h += `<div class="dfile"><img src="${imgUrl(fl.data)}" alt=""><div class="dfile-name">${esc(fl.name)}</div></div>`; found++; }));
    h += '</div>'; if (!found) h = '<div class="empty"><div class="empty-ico">🔍</div>Nenhum arquivo encontrado.</div>';
    con.innerHTML = h; return;
  }
  if (!driveFolder) {
    if (pathEl) pathEl.innerHTML = '<span style="color:#18A89A;font-weight:600;">Arquivo</span>';
    const months = new Set(posts.filter(p => p.cid === CCID && p.date).map(p => p.date.slice(0, 7)));
    const cf = Object.keys(driveFiles[CCID]);
    let h = '<div class="dgrid">';
    h += `<div class="dfolder bib" onclick="driveFolder='__bib__';renderDrive()"><div class="dfolder-ico">📚</div><div class="dfolder-name">Biblioteca</div></div>`;
    months.forEach(mv => { const [y, mo] = mv.split('-'); const l = new Date(y, mo - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' }); h += `<div class="dfolder" onclick="driveFolder='${mv}';renderDrive()"><div class="dfolder-ico">📁</div><div class="dfolder-name">${l.charAt(0).toUpperCase() + l.slice(1)}</div></div>`; });
    cf.filter(f => !months.has(f) && f !== '__bib__').forEach(f => { h += `<div class="dfolder" onclick="driveFolder='${f}';renderDrive()"><div class="dfolder-ico">📁</div><div class="dfolder-name">${esc(f)}</div></div>`; });
    // Div "Nova pasta": cria pasta customizada dentro do Drive do cliente
    h += `<div class="dup" onclick="createDF()"><div style="font-size:18px;margin-bottom:2px;">➕</div><div style="font-size:11px;font-weight:600;color:var(--ml);">Nova pasta</div></div></div>`;
    con.innerHTML = h;
  } else if (driveFolder === '__bib__') {
    if (pathEl) pathEl.innerHTML = `<span class="crumb" onclick="driveFolder=null;renderDrive()">← Arquivo</span> / Biblioteca`;
    const cli = clients.find(c => c.id === CCID), bib = cli?.bib || {};
    const sec = (t, v) => v ? `<div class="bibCard"><h4>${t}</h4><p>${esc(v)}</p></div>` : '';
    let h = '<div class="bibGrid" style="margin-bottom:12px;">';
    h += sec('Tom de voz', bib.tom); h += sec('Persona', bib.persona); h += sec('Público-alvo', bib.publico); h += sec('Concorrentes', bib.conc); h += sec('Fontes', bib.fontes);
    if ((bib.cores || []).length) h += `<div class="bibCard"><h4>Paleta</h4><div style="display:flex;gap:4px;flex-wrap:wrap;">${bib.cores.map(c => `<div style="width:24px;height:24px;border-radius:5px;background:${c};border:1px solid var(--b);" title="${c}"></div>`).join('')}</div></div>`;
    h += '</div>';
    if (cli?.logo) h += `<div class="bibCard" style="margin-bottom:12px;"><h4>Logo</h4><img src="${imgUrl(cli.logo)}" style="max-height:55px;object-fit:contain;"></div>`;
    const bfiles = (driveFiles[CCID]['__bib__'] || []);
    if (bfiles.length) h += `<div class="dgrid" style="margin-bottom:12px;">${bfiles.map(f => `<div class="dfile">${driveResource(imgUrl(f.data), f.name, f.type)}<div class="dfile-name">${esc(f.name)}</div></div>`).join('')}</div>`;
    h += `<div class="dup"><input type="file" accept="image/*,.pdf" multiple onchange="uploadDF(event)"><div style="font-size:16px;margin-bottom:2px;">⬆️</div><div style="font-size:11px;font-weight:600;color:var(--ml);">Enviar para biblioteca</div></div>`;
    con.innerHTML = h;
  } else {
    if (pathEl) pathEl.innerHTML = `<span class="crumb" onclick="driveFolder=null;renderDrive()">← Arquivo</span> / ${esc(driveFolder)}`;
    const pi = posts.filter(p => p.cid === CCID && (p.img || p.media?.length) && p.date && p.date.startsWith(driveFolder));
    const files = (driveFiles[CCID][driveFolder] || []);
    let h = '<div class="dgrid">';
    pi.forEach(p => { (p.media || []).forEach((m, i) => { const url = imgUrl(m.data); h += `<div class="dfile">${isVideo(m) ? `<video class="drivePreview" src="${url}" controls playsinline preload="metadata"></video>` : `<img class="drivePreview" src="${url}" alt="Post ${fd(p.date)} — mídia ${i + 1}" onerror="this.style.display='none'">`}<div class="dfile-name">Post ${fd(p.date)} · ${i + 1}/${p.media.length}</div><a class="btn" href="${url}" download>Baixar</a></div>`; }); });
    files.forEach(f => { h += `<div class="dfile">${driveResource(imgUrl(f.data), f.name, f.type)}<div class="dfile-name">${esc(f.name)}</div><a class="btn" href="${imgUrl(f.data)}" download="${esc(f.name)}">Baixar</a></div>`; });
    h += `<div class="dup"><input type="file" accept="image/*,.pdf" multiple onchange="uploadDF(event)"><div style="font-size:16px;margin-bottom:2px;">⬆️</div><div style="font-size:11px;font-weight:600;color:var(--ml);">Enviar arquivo</div></div></div>`;
    con.innerHTML = h;
  }
}
function renderDriveSearch() { renderDrive(); }
function createDF() { const n = prompt('Nome da pasta:'); if (!n) return; if (!driveFiles[CCID]) driveFiles[CCID] = {}; driveFiles[CCID][n] = []; renderDrive(); }
function uploadDF(e) { const fs = [...e.target.files]; if (!driveFiles[CCID]) driveFiles[CCID] = {}; if (!driveFiles[CCID][driveFolder]) driveFiles[CCID][driveFolder] = []; let l = 0; fs.forEach(f => { const r = new FileReader(); r.onload = ev => { driveFiles[CCID][driveFolder].push({ name: f.name, data: ev.target.result }); l++; if (l === fs.length) { renderDrive(); toast('Enviado!'); } }; r.readAsDataURL(f); }); }

async function renderTeamDrive() {
  const cid = document.getElementById('driveCli').value;
  const search = (document.getElementById('driveSearch').value || '').toLowerCase().trim();
  const con = document.getElementById('driveTeamContent');
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">📁</div>Selecione um cliente.</div>'; return; }
  if (!driveFiles[cid]) driveFiles[cid] = {};
  posts = await loadPosts({ id_cliente: cid });
  if (search) {
    let h = '<div class="dgrid">'; let found = 0;
    posts.filter(p => p.cid === cid && (p.img || p.media?.length) && ('post ' + fd(p.date)).includes(search)).forEach(p => { const img = p.media && p.media[0] ? p.media[0].data : p.img; h += `<div class="dfile"><img src="${imgUrl(img)}" alt=""><div class="dfile-name">Post ${fd(p.date)}</div></div>`; found++; });
    Object.entries(driveFiles[cid] || {}).forEach(([f, files]) => files.filter(fl => fl.name.toLowerCase().includes(search)).forEach(fl => { h += `<div class="dfile"><img src="${imgUrl(fl.data)}" alt=""><div class="dfile-name">${esc(fl.name)}</div></div>`; found++; }));
    h += '</div>'; if (!found) h = '<div class="empty"><div class="empty-ico">🔍</div>Nenhum arquivo encontrado.</div>';
    con.innerHTML = h; return;
  }
  const months = new Set(posts.filter(p => p.cid === cid && p.date).map(p => p.date.slice(0, 7)));
  const cf = Object.keys(driveFiles[cid]);
  let h = '<div class="dgrid">';
  const cli = clients.find(c => c.id === cid);
  h += `<div class="dfolder bib" onclick="openTeamDF('${cid}','__bib__')"><div class="dfolder-ico">📚</div><div class="dfolder-name">Biblioteca</div></div>`;
  months.forEach(mv => { const [y, mo] = mv.split('-'); const l = new Date(y, mo - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' }); h += `<div class="dfolder" onclick="openTeamDF('${cid}','${mv}')"><div class="dfolder-ico">📁</div><div class="dfolder-name">${l.charAt(0).toUpperCase() + l.slice(1)}</div></div>`; });
  cf.filter(f => !months.has(f) && f !== '__bib__').forEach(f => { h += `<div class="dfolder" onclick="openTeamDF('${cid}','${f}')"><div class="dfolder-ico">📁</div><div class="dfolder-name">${esc(f)}</div></div>`; });
  h += '</div>';
  con.innerHTML = h;
}
async function openTeamDF(cid, folder) {
  if (!driveFiles[cid]) driveFiles[cid] = {};
  posts = await loadPosts({ id_cliente: cid });
  const con = document.getElementById('driveTeamContent');
  const back = `<button class="btn" onclick="renderTeamDrive()" style="margin-bottom:12px;">← Voltar</button>`;
  if (folder === '__bib__') {
    const cli = clients.find(c => c.id === cid), bib = cli?.bib || {};
    const sec = (t, v) => v ? `<div class="bibCard"><h4>${t}</h4><p>${esc(v)}</p></div>` : '';
    let h = back + '<div class="bibGrid" style="margin-bottom:12px;">';
    h += sec('Tom de voz', bib.tom); h += sec('Persona', bib.persona); h += sec('Público-alvo', bib.publico); h += sec('Concorrentes', bib.conc); h += sec('Fontes', bib.fontes);
    if ((bib.cores || []).length) h += `<div class="bibCard"><h4>Paleta</h4><div style="display:flex;gap:4px;flex-wrap:wrap;">${bib.cores.map(c => `<div style="width:24px;height:24px;border-radius:5px;background:${c};border:1px solid var(--b);" title="${c}"></div>`).join('')}</div></div>`;
    h += '</div>'; if (cli?.logo) h += `<div class="bibCard" style="margin-bottom:12px;"><h4>Logo</h4><img src="${imgUrl(cli.logo)}" style="max-height:55px;object-fit:contain;"></div>`;
    const bfiles = (driveFiles[cid]['__bib__'] || []);
    if (bfiles.length) h += `<div class="dgrid" style="margin-bottom:12px;">${bfiles.map(f => `<div class="dfile">${driveResource(imgUrl(f.data), f.name, f.type)}<div class="dfile-name">${esc(f.name)}</div></div>`).join('')}</div>`;
    h += `<div class="dup"><input type="file" accept="image/*,.pdf" multiple onchange="uploadTeamDF('${cid}','${folder}',event)"><div style="font-size:16px;margin-bottom:2px;">⬆️</div><div style="font-size:11px;font-weight:600;color:var(--ml);">Enviar arquivo</div></div>`;
    con.innerHTML = h;
  } else {
    const pi = posts.filter(p => p.cid === cid && (p.img || p.media?.length) && p.date && p.date.startsWith(folder));
    const files = (driveFiles[cid][folder] || []);
    let h = back + '<div class="dgrid">';
    pi.forEach(p => { const img = p.media && p.media[0] ? p.media[0].data : p.img; h += `<div class="dfile"><img src="${imgUrl(img)}" alt=""><div class="dfile-name">Post ${fd(p.date)}</div></div>`; });
    files.forEach(f => { h += `<div class="dfile">${driveResource(imgUrl(f.data), f.name, f.type)}<div class="dfile-name">${esc(f.name)}</div></div>`; });
    h += `<div class="dup"><input type="file" accept="image/*,.pdf" multiple onchange="uploadTeamDF('${cid}','${folder}',event)"><div style="font-size:16px;margin-bottom:2px;">⬆️</div><div style="font-size:11px;font-weight:600;color:var(--ml);">Enviar arquivo</div></div></div>`;
    con.innerHTML = h;
  }
}
function uploadTeamDF(cid, folder, e) { const fs = [...e.target.files]; if (!driveFiles[cid]) driveFiles[cid] = {}; if (!driveFiles[cid][folder]) driveFiles[cid][folder] = []; let l = 0; fs.forEach(f => { const r = new FileReader(); r.onload = ev => { driveFiles[cid][folder].push({ name: f.name, data: ev.target.result }); l++; if (l === fs.length) { openTeamDF(cid, folder); toast('Enviado!'); } }; r.readAsDataURL(f); }); }
