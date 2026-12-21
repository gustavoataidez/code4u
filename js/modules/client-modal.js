// ── CLIENT MODAL ──────────────────────────────────────────────────────
function toggleCliAdminFields() {
  const isAdmin = CU && CU.role === 'admin';
  ['cUserWrap', 'cPassWrap', 'cContactWrap', 'cApWrap'].forEach(id => { const el = document.getElementById(id); if (el) el.style.display = isAdmin ? '' : 'none'; });
}
function openCliModal() {
  editCid = null; tempColors = []; window._cliLogoFile = null;
  document.getElementById('btnDelCli').style.display = 'none';
  ['cName', 'cUser', 'cPass', 'cSeg', 'cContact', 'cTom', 'cPersona', 'cPublico', 'cConc', 'cFontes'].forEach(id => document.getElementById(id).value = '');
  document.getElementById('cAp').value = 'client';
  document.getElementById('cLogoPrev').style.display = 'none'; document.getElementById('cLogoPrev').dataset.d = '';
  document.getElementById('cColors').innerHTML = '';
  document.getElementById('cSocial').innerHTML = mkLinkRow('Instagram: https://...');
  document.getElementById('cLinks').innerHTML = mkLinkRow('Site, Drive, Canva...');
  document.getElementById('moCliT').textContent = 'Novo cliente';
  toggleCliAdminFields();
  document.getElementById('moCli').classList.add('open');
}
function openCliEdit(cid) {
  editCid = cid; window._cliLogoFile = null; const c = clients.find(x => x.id === cid); if (!c) return;
  const isAdmin = CU && CU.role === 'admin';
  document.getElementById('btnDelCli').style.display = isAdmin ? '' : 'none';
  tempColors = [...(c.bib?.cores || [])];
  document.getElementById('cName').value = c.name;
  document.getElementById('cUser').value = c.user || '';
  document.getElementById('cSeg').value = c.seg || ''; document.getElementById('cContact').value = c.contact || '';
  document.getElementById('cAp').value = snToAp(c.ap);
  document.getElementById('cTom').value = c.bib?.tom || ''; document.getElementById('cPersona').value = c.bib?.persona || '';
  document.getElementById('cPublico').value = c.bib?.publico || ''; document.getElementById('cConc').value = c.bib?.conc || '';
  document.getElementById('cFontes').value = c.bib?.fontes || '';
  const lp = document.getElementById('cLogoPrev'); if (c.logo) { lp.src = imgUrl(c.logo); lp.style.display = 'block'; lp.dataset.d = c.logo; } else { lp.style.display = 'none'; lp.dataset.d = ''; }
  renderSwatches();
  document.getElementById('cSocial').innerHTML = (c.bib?.social || ['']).map(l => mkLinkRow('https://...', l)).join('');
  document.getElementById('cLinks').innerHTML = (c.bib?.links || ['']).map(l => mkLinkRow('https://...', l)).join('');
  document.getElementById('moCliT').textContent = 'Editar cliente';
  toggleCliAdminFields();
  document.getElementById('moCli').classList.add('open');
}
const mkLinkRow = (ph, val = '') => `<div style="display:flex;gap:5px;margin-bottom:5px;"><input type="text" value="${esc(val)}" placeholder="${ph}" style="flex:1;padding:7px 10px;background:var(--s2);border:1.5px solid var(--b);border-radius:7px;color:var(--tx);font-size:13px;font-family:inherit;outline:none;"><button class="btn dn" onclick="this.parentElement.remove()">×</button></div>`;
function addSocialRow() { document.getElementById('cSocial').insertAdjacentHTML('beforeend', mkLinkRow('https://...')); }
function addLinkRow() { document.getElementById('cLinks').insertAdjacentHTML('beforeend', mkLinkRow('https://...')); }
function renderSwatches() { document.getElementById('cColors').innerHTML = tempColors.map((c, i) => `<div role="button" tabindex="0" style="width:26px;height:26px;border-radius:6px;background:${c};border:1.5px solid var(--b);cursor:pointer;position:relative;display:inline-block;margin-right:4px;" title="Clique para copiar ${c}" onclick="copyColor('${c}')" onkeydown="if(event.key==='Enter')copyColor('${c}')"><button type="button" aria-label="Excluir ${c}" style="position:absolute;top:-5px;right:-5px;background:#dc2626;color:#fff;border:0;border-radius:50%;width:14px;height:14px;font-size:10px;line-height:12px;cursor:pointer;padding:0;" onclick="event.stopPropagation();removeColor(${i})">×</button></div>`).join(''); }
async function copyColor(color) { try { await navigator.clipboard.writeText(color); toast(`${color} copiada!`); } catch (_) { toast('Não foi possível copiar a cor.', 'err'); } }
function addColor(v) { tempColors.push(v); renderSwatches(); }
function addColorHex() { const el = document.getElementById('colorHex'); let v = el.value.trim(); if (!v) return; if (v[0] !== '#') v = '#' + v; if (!/^#([0-9a-fA-F]{3}|[0-9a-fA-F]{6})$/.test(v)) { toast('Cor inválida. Use #RRGGBB.', 'warn'); return; } tempColors.push(v); el.value = ''; renderSwatches(); }
function removeColor(i) { tempColors.splice(i, 1); renderSwatches(); }
async function deleteCli() {
  if (!editCid || !confirm('Excluir este cliente e todos os seus dados? Esta ação não pode ser desfeita.')) return;
  const r = await api('clientes/excluir.php', 'POST', { id_cliente: editCid });
  if (!r.sucesso) return;
  toast('Cliente excluído.');
  closeMo('moCli'); await loadClients(); fillSelects(); renderClients();
}
async function saveCli() {
  const isAdmin = CU && CU.role === 'admin';
  const name = document.getElementById('cName').value.trim();
  const pass = document.getElementById('cPass').value.trim();
  if (!name) { toast('Preencha o nome.', 'warn'); return; }
  if (isAdmin && !editCid && !pass) { toast('Preencha a senha.', 'warn'); return; }
  const social = [...document.querySelectorAll('#cSocial input')].map(i => i.value.trim()).filter(Boolean);
  const links = [...document.querySelectorAll('#cLinks input')].map(i => i.value.trim()).filter(Boolean);
  const bib = { tom: document.getElementById('cTom').value, persona: document.getElementById('cPersona').value, publico: document.getElementById('cPublico').value, conc: document.getElementById('cConc').value, fontes: document.getElementById('cFontes').value, cores: tempColors, social, links };
  const fdata = new FormData();
  fdata.append('nome', name);
  fdata.append('segmento', document.getElementById('cSeg').value);
  fdata.append('bib', JSON.stringify(bib));
  if (isAdmin) {
    const user = (document.getElementById('cUser').value.trim() || name.split(' ')[0]).toLowerCase();
    fdata.append('usuario', user); fdata.append('senha', pass);
    fdata.append('contato', document.getElementById('cContact').value);
    fdata.append('aprovacao', apToSN(document.getElementById('cAp').value));
  }
  if (editCid) fdata.append('id_cliente', editCid);
  if (window._cliLogoFile) fdata.append('logo', window._cliLogoFile);
  const r = await persist('clientes/salvar.php', 'POST', fdata);
  if (!r.sucesso) return;
  toast(editCid ? 'Cliente atualizado!' : 'Cliente adicionado!');
  await loadClients(); fillSelects(); renderClients(); closeMo('moCli');
}
