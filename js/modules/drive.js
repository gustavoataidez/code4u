// ── DRIVE ─────────────────────────────────────────────────────────────
function drivePostCards(post) {
  const media = post.media || [];
  const zip = API_BASE + 'arquivos/zip.php' + qs({ id_post: post.id });
  return media.map((m, i) => {
    const url = imgUrl(m.data);
    const preview = isVideo(m)
      ? `<video class="drivePreview" src="${url}" controls playsinline preload="metadata" onerror="this.replaceWith(document.createTextNode('Vídeo indisponível'))"></video>`
      : `<img class="drivePreview" src="${url}" alt="Mídia ${i + 1}" onerror="this.replaceWith(document.createTextNode('Prévia indisponível'))">`;
    return `<div class="dfile">${preview}<div class="dfile-name">Post ${fd(post.date)} · ${i + 1}/${media.length}</div>
      <a class="btn" href="${url}" download>${tr('Baixar','Download')}</a>
      ${i === 0 && media.length > 1 ? `<a class="btn" href="${zip}" download>${tr('ZIP do post','Post ZIP')}</a>` : ''}</div>`;
  }).join('');
}
function driveMonthZip(cid, month) {
  if (!/^\d{4}-\d{2}$/.test(month)) return '';
  const url = API_BASE + 'arquivos/zip.php' + qs({ id_cliente: cid, mes: month });
  return `<a class="btn" href="${url}" download>${tr('Baixar mídias do mês em ZIP','Download monthly ZIP')}</a>`;
}
async function loadDriveFiles(cid) {
  const r = await api('arquivos/drive.php' + qs({ id_cliente: cid }));
  if (!r.sucesso) return false;
  driveFiles[cid] = r.pastas;
  return true;
}
function driveFileCard(file) {
  const url = imgUrl(file.data);
  const name = esc(file.name).replace(/"/g, '&quot;');
  return `<div class="dfile">${driveResource(url, name, file.type)}<div class="dfile-name">${name}</div>
    <a class="btn" href="${url}" download="${name}">${tr('Baixar','Download')}</a></div>`;
}
async function renderDrive() {
  if (!CCID) return;
  if (!await loadDriveFiles(CCID)) return;
  posts = await loadPosts({ id_cliente: CCID }); // garante que os posts do cliente estão disponíveis para o Drive, mesmo sem passar pelo Kanban
  const con = document.getElementById('driveContent'); const pathEl = document.getElementById('dpath');
  const search = (document.getElementById('pDriveSearch')?.value || '').toLowerCase().trim();
  if (search) {
    let h = '<div class="dgrid">'; let found = 0;
    posts.filter(p => p.cid === CCID && (p.img || p.media?.length) && ('post ' + fd(p.date)).includes(search)).forEach(p => { h += drivePostCards(p); found++; });
    Object.entries(driveFiles[CCID] || {}).forEach(([f, files]) => files.filter(fl => fl.name.toLowerCase().includes(search)).forEach(fl => { h += driveFileCard(fl); found++; }));
    h += '</div>'; if (!found) h = tr('Nenhum arquivo encontrado.','No files found.');
    con.innerHTML = h; return;
  }
  if (!driveFolder) {
    if (pathEl) pathEl.innerHTML = tr('Arquivo','Files');
    const months = new Set(posts.filter(p => p.cid === CCID && p.date).map(p => p.date.slice(0, 7)));
    const cf = Object.keys(driveFiles[CCID]);
    let h = '<div class="dgrid">';
    h += `<div class="dfolder bib" onclick="driveFolder='__bib__';renderDrive()"><div class="dfolder-ico">📚</div><div class="dfolder-name">${tr('Biblioteca','Library')}</div></div>`;
    months.forEach(mv => { const [y, mo] = mv.split('-'); const l = new Date(y, mo - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' }); h += `<div class="dfolder" onclick="driveFolder='${mv}';renderDrive()"><div class="dfolder-ico">📁</div><div class="dfolder-name">${l.charAt(0).toUpperCase() + l.slice(1)}</div></div>`; });
    cf.filter(f => !months.has(f) && f !== '__bib__').forEach(f => { h += `<div class="dfolder" onclick="driveFolder='${f}';renderDrive()"><div class="dfolder-ico">📁</div><div class="dfolder-name">${esc(f)}</div></div>`; });
    // Div "Nova pasta": cria pasta customizada dentro do Drive do cliente
    h += `<div class="dup" onclick="createDF()"><div style="font-size:18px;margin-bottom:2px;">➕</div><div style="font-size:11px;font-weight:600;color:var(--ml);">${tr('Nova pasta','New folder')}</div></div></div>`;
    con.innerHTML = h;
  } else if (driveFolder === '__bib__') {
    if (pathEl) pathEl.innerHTML = `<span class="crumb" onclick="driveFolder=null;renderDrive()">← ${tr('Arquivo','Files')}</span> / ${tr('Biblioteca','Library')}`;
    const cli = clients.find(c => c.id === CCID), bib = cli?.bib || {};
    const sec = (t, v) => v ? `<div class="bibCard"><h4>${t}</h4><p>${esc(v)}</p></div>` : '';
    let h = '<div class="bibGrid" style="margin-bottom:12px;">';
    h += sec(tr('Tom de voz','Tone of voice'), bib.tom); h += sec('Persona', bib.persona); h += sec(tr('Público-alvo','Target audience'), bib.publico); h += sec(tr('Concorrentes','Competitors'), bib.conc); h += sec(tr('Fontes','Fonts'), bib.fontes);
    if ((bib.cores || []).length) h += `<div class="bibCard"><h4>${tr('Paleta','Color palette')}</h4><div style="display:flex;gap:4px;flex-wrap:wrap;">${bib.cores.map(c => `<div style="width:24px;height:24px;border-radius:5px;background:${c};border:1px solid var(--b);" title="${c}"></div>`).join('')}</div></div>`;
    h += '</div>';
    if (cli?.logo) h += `<div class="bibCard" style="margin-bottom:12px;"><h4>Logo</h4><img src="${imgUrl(cli.logo)}" style="max-height:55px;object-fit:contain;"></div>`;
    const bfiles = (driveFiles[CCID]['__bib__'] || []);
    if (bfiles.length) h += `<div class="dgrid" style="margin-bottom:12px;">${bfiles.map(driveFileCard).join('')}</div>`;
    h += `<div class="dup"><input type="file" accept="image/*,video/*,.pdf" multiple onchange="uploadDF(event)"><div style="font-size:16px;margin-bottom:2px;">⬆️</div><div style="font-size:11px;font-weight:600;color:var(--ml);">${tr('Enviar para biblioteca','Upload to library')}</div></div>`;
    con.innerHTML = h;
  } else {
    if (pathEl) pathEl.innerHTML = `<span class="crumb" onclick="driveFolder=null;renderDrive()">← ${tr('Arquivo','Files')}</span> / ${esc(driveFolder)}`;
    const pi = posts.filter(p => p.cid === CCID && (p.img || p.media?.length) && p.date && p.date.startsWith(driveFolder));
    const files = (driveFiles[CCID][driveFolder] || []);
    let h = driveMonthZip(CCID, driveFolder) + '<div class="dgrid">';
    pi.forEach(p => { h += drivePostCards(p); });
    files.forEach(f => { h += driveFileCard(f); });
    h += `<div class="dup"><input type="file" accept="image/*,video/*,.pdf" multiple onchange="uploadDF(event)"><div style="font-size:16px;margin-bottom:2px;">⬆️</div><div style="font-size:11px;font-weight:600;color:var(--ml);">${tr('Enviar arquivo','Upload file')}</div></div></div>`;
    con.innerHTML = h;
  }
}
function renderDriveSearch() { renderDrive(); }
async function createDF() {
  const name = prompt(tr('Nome da pasta:','Folder name:'))?.trim();
  if (!name) return;
  const form = new FormData();
  form.append('id_cliente', CCID);
  form.append('pasta', name);
  form.append('acao', 'criar');
  if ((await persist('arquivos/drive.php', 'POST', form)).sucesso) await renderDrive();
}
function uploadDF(e) { return uploadTeamDF(CCID, driveFolder, e, true); }

async function renderTeamDrive() {
  const cid = document.getElementById('driveCli').value;
  const search = (document.getElementById('driveSearch').value || '').toLowerCase().trim();
  const con = document.getElementById('driveTeamContent');
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">📁</div>Selecione um cliente.</div>'; return; }
  if (!await loadDriveFiles(cid)) return;
  posts = await loadPosts({ id_cliente: cid });
  if (search) {
    let h = '<div class="dgrid">'; let found = 0;
    posts.filter(p => p.cid === cid && (p.img || p.media?.length) && ('post ' + fd(p.date)).includes(search)).forEach(p => { h += drivePostCards(p); found++; });
    Object.entries(driveFiles[cid] || {}).forEach(([f, files]) => files.filter(fl => fl.name.toLowerCase().includes(search)).forEach(fl => { h += driveFileCard(fl); found++; }));
    h += '</div>'; if (!found) h = tr('Nenhum arquivo encontrado.','No files found.');
    con.innerHTML = h; return;
  }
  const months = new Set(posts.filter(p => p.cid === cid && p.date).map(p => p.date.slice(0, 7)));
  const cf = Object.keys(driveFiles[cid]);
  let h = '<div class="dgrid">';
  const cli = clients.find(c => c.id === cid);
  h += `<div class="dfolder bib" onclick="openTeamDF('${cid}','__bib__')"><div class="dfolder-ico">📚</div><div class="dfolder-name">${tr('Biblioteca','Library')}</div></div>`;
  months.forEach(mv => { const [y, mo] = mv.split('-'); const l = new Date(y, mo - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' }); h += `<div class="dfolder" onclick="openTeamDF('${cid}','${mv}')"><div class="dfolder-ico">📁</div><div class="dfolder-name">${l.charAt(0).toUpperCase() + l.slice(1)}</div></div>`; });
  cf.filter(f => !months.has(f) && f !== '__bib__').forEach(f => { h += `<div class="dfolder" onclick="openTeamDF('${cid}','${f}')"><div class="dfolder-ico">📁</div><div class="dfolder-name">${esc(f)}</div></div>`; });
  h += '</div>';
  con.innerHTML = h;
}
async function openTeamDF(cid, folder) {
  if (!await loadDriveFiles(cid)) return;
  posts = await loadPosts({ id_cliente: cid });
  const con = document.getElementById('driveTeamContent');
  const back = `<button class="btn" onclick="renderTeamDrive()" style="margin-bottom:12px;">← Voltar</button>`;
  if (folder === '__bib__') {
    const cli = clients.find(c => c.id === cid), bib = cli?.bib || {};
    const sec = (t, v) => v ? `<div class="bibCard"><h4>${t}</h4><p>${esc(v)}</p></div>` : '';
    let h = back + '<div class="bibGrid" style="margin-bottom:12px;">';
    h += sec(tr('Tom de voz','Tone of voice'), bib.tom); h += sec('Persona', bib.persona); h += sec(tr('Público-alvo','Target audience'), bib.publico); h += sec(tr('Concorrentes','Competitors'), bib.conc); h += sec(tr('Fontes','Fonts'), bib.fontes);
    if ((bib.cores || []).length) h += `<div class="bibCard"><h4>${tr('Paleta','Color palette')}</h4><div style="display:flex;gap:4px;flex-wrap:wrap;">${bib.cores.map(c => `<div style="width:24px;height:24px;border-radius:5px;background:${c};border:1px solid var(--b);" title="${c}"></div>`).join('')}</div></div>`;
    h += '</div>'; if (cli?.logo) h += `<div class="bibCard" style="margin-bottom:12px;"><h4>Logo</h4><img src="${imgUrl(cli.logo)}" style="max-height:55px;object-fit:contain;"></div>`;
    const bfiles = (driveFiles[cid]['__bib__'] || []);
    if (bfiles.length) h += `<div class="dgrid" style="margin-bottom:12px;">${bfiles.map(driveFileCard).join('')}</div>`;
    h += `<div class="dup"><input type="file" accept="image/*,video/*,.pdf" multiple onchange="uploadTeamDF('${cid}','${folder}',event)"><div style="font-size:16px;margin-bottom:2px;">⬆️</div><div style="font-size:11px;font-weight:600;color:var(--ml);">${tr('Enviar arquivo','Upload file')}</div></div>`;
    con.innerHTML = h;
  } else {
    const pi = posts.filter(p => p.cid === cid && (p.img || p.media?.length) && p.date && p.date.startsWith(folder));
    const files = (driveFiles[cid][folder] || []);
    let h = back + driveMonthZip(cid, folder) + '<div class="dgrid">';
    pi.forEach(p => { h += drivePostCards(p); });
    files.forEach(f => { h += driveFileCard(f); });
    h += `<div class="dup"><input type="file" accept="image/*,video/*,.pdf" multiple onchange="uploadTeamDF('${cid}','${folder}',event)"><div style="font-size:16px;margin-bottom:2px;">⬆️</div><div style="font-size:11px;font-weight:600;color:var(--ml);">${tr('Enviar arquivo','Upload file')}</div></div></div>`;
    con.innerHTML = h;
  }
}
async function uploadTeamDF(cid, folder, e, portal = false) {
  const form = new FormData();
  form.append('id_cliente', cid);
  form.append('pasta', folder);
  for (const file of e.target.files) form.append('arquivos[]', file);
  if (!(await persist('arquivos/drive.php', 'POST', form)).sucesso) return;
  toast('Arquivos enviados.');
  if (portal) await renderDrive();
  else await openTeamDF(cid, folder);
}
