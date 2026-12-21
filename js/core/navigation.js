// ── TAB NAVIGATION ────────────────────────────────────────────────────
const TABS = ['kanban', 'stories', 'feed', 'agenda', 'clientes', 'drive', 'onboarding', 'briefings', 'contratos', 'faturas', 'relatorios', 'permissoes'];
async function goTab(t, btn) {
  if (t === 'permissoes' && (!CU || CU.role !== 'admin')) return;
  TABS.forEach(x => document.getElementById('tab-' + x).style.display = x === t ? '' : 'none');
  document.querySelectorAll('#hNav button').forEach(b => b.classList.remove('active'));
  const b = btn || document.getElementById('nt-' + t); if (b) b.classList.add('active');
  if (t === 'kanban') renderKanban();
  if (t === 'stories') { fillStCli(); renderStories(); }
  if (t === 'feed') { fillSelects(); renderFeed(); }
  if (t === 'agenda') renderAgenda();
  if (t === 'clientes') { fillSelects(); renderClients(); }
  if (t === 'drive') { fillDriveSelect(); renderTeamDrive(); }
  if (t === 'onboarding') { fillOnbSelect(); renderOnboarding(); }
  if (t === 'briefings') { fillBfSelect(); renderBriefings(); }
  if (t === 'contratos') { fillCtSelect(); renderTeamContracts(); }
  if (t === 'faturas') renderFaturas();
  if (t === 'relatorios') { fillSelects(); renderRptTab(); }
  if (t === 'permissoes') renderPermissions();
}

// ── PERMISSÕES DE USUÁRIOS (somente administradores) ──────────────────
async function renderPermissions() {
  if (!CU || CU.role !== 'admin') return;
  await loadClients();
  const r = await api('permissoes/listar.php');
  if (!r.sucesso) return;
  teamUsers = r.usuarios || [];
  teamProfiles = r.perfis || [];
  if (!teamUsers.some(u => u.id === selectedPermissionUser)) selectedPermissionUser = teamUsers[0]?.id || null;
  const selected = teamUsers.find(u => u.id === selectedPermissionUser);
  const userList = teamUsers.length ? teamUsers.map(u => `<button class="btn ${u.id === selectedPermissionUser ? 'ac' : ''}" style="text-align:left;white-space:normal;" onclick="selectPermissionUser(${u.id})"><strong>${esc(u.nome)}</strong><br><span style="font-size:11px;opacity:.8;">${esc(u.usuario)}${u.perfil ? ' · ' + esc(u.perfil) : ''}</span></button>`).join('') : '<div class="empty">Nenhum usuário da equipe encontrado.</div>';
  const allowed = new Set(selected?.clientes || []);
  const profileOptions = selected ? teamProfiles.map(p => `<option value="${p.id_perfil}" ${Number(p.id_perfil) === Number(selected.id_perfil) ? 'selected' : ''}>${esc(p.nome)}</option>`).join('') : '';
  const checks = selected ? clients.map(c => `<label style="display:flex;align-items:center;gap:9px;padding:9px 0;border-bottom:1px solid var(--b);cursor:pointer;"><input type="checkbox" class="permClient" value="${c.id}" ${allowed.has(c.id) ? 'checked' : ''}><span style="width:11px;height:11px;border-radius:50%;background:${c.color || '#18A89A'};"></span>${esc(c.name)}</label>`).join('') : '';
  document.getElementById('permContent').innerHTML = `<div style="display:grid;grid-template-columns:minmax(210px, .7fr) minmax(260px, 1.3fr);gap:18px;align-items:start;" class="permGrid"><div class="card" style="padding:14px;"><div style="display:flex;justify-content:space-between;align-items:center;font-size:12px;font-weight:700;color:var(--m);text-transform:uppercase;margin-bottom:10px;">Usuários da equipe <button class="btn ac" onclick="createTeamUser()">+ Novo</button></div><div style="display:grid;gap:7px;">${userList}</div></div><div class="card" style="padding:16px;"><div style="font-weight:700;font-size:15px;margin-bottom:4px;">${selected ? esc(selected.nome) : 'Selecione um usuário'}</div>${selected ? `<div style="display:flex;gap:7px;margin:8px 0;flex-wrap:wrap;"><button class="btn" onclick="editTeamUser()">Editar dados</button><button class="btn" style="color:#dc2626;" onclick="deleteTeamUser()">Excluir</button></div><label style="display:block;font-size:12px;font-weight:700;color:var(--m);margin:12px 0 5px;">Perfil</label><select id="permProfile" class="fsel" style="width:100%;margin-bottom:10px;">${profileOptions}</select>` : ''}<div style="font-size:12px;color:var(--ml);margin-bottom:14px;">Defina os clientes que este usuário poderá visualizar.</div>${selected ? `<div style="display:flex;gap:7px;flex-wrap:wrap;margin-bottom:8px;"><button class="btn" onclick="setAllPermissionClients(true)">Selecionar todos</button><button class="btn" onclick="setAllPermissionClients(false)">Desmarcar todos</button><button class="btn ac" onclick="savePermissions()">Salvar alterações</button></div><div>${checks || '<div class="empty">Não há clientes cadastrados.</div>'}</div>` : ''}</div></div>`;
}
function selectPermissionUser(id) { selectedPermissionUser = id; renderPermissions(); }
function setAllPermissionClients(checked) { document.querySelectorAll('.permClient').forEach(el => { el.checked = checked; }); }
async function savePermissions() {
  const clientes = [...document.querySelectorAll('.permClient:checked')].map(el => el.value);
  const id_perfil = document.getElementById('permProfile')?.value;
  const r = await persist('permissoes/salvar.php', 'POST', { id_usuario: selectedPermissionUser, id_perfil, clientes });
  if (!r.sucesso) return;
  const user = teamUsers.find(u => u.id === selectedPermissionUser); if (user) { user.clientes = r.clientes || clientes; user.id_perfil = r.id_perfil ?? id_perfil; }
  toast('Usuário atualizado.');
  renderPermissions();
}
let editingTeamUser = null;
function openConfirmModal(text, action) { document.getElementById('confirmText').textContent = text; const btn = document.getElementById('confirmOk'); btn.onclick = async () => { closeMo('moConfirm'); await action(); }; document.getElementById('moConfirm').classList.add('open'); }
function openTeamUserModal(user = null) { editingTeamUser = user; document.getElementById('moUserT').textContent = user ? 'Editar usuário' : 'Novo usuário'; document.getElementById('userNameField').value = user?.nome || ''; document.getElementById('uLogin').value = user?.usuario || ''; document.getElementById('uPass').value = ''; document.getElementById('uPassHint').textContent = user ? '(vazio mantém)' : '(obrigatória)'; document.getElementById('uProfile').innerHTML = teamProfiles.map(p => `<option value="${p.id_perfil}" ${Number(p.id_perfil) === Number(user?.id_perfil) ? 'selected' : ''}>${esc(p.nome)}</option>`).join(''); document.getElementById('uErr').textContent = ''; document.getElementById('moUser').classList.add('open'); }
function createTeamUser() { openTeamUserModal(); }
function editTeamUser() { const u = teamUsers.find(x => x.id === selectedPermissionUser); if (u) openTeamUserModal(u); }
async function submitTeamUser() { const nome = document.getElementById('userNameField').value.trim(), usuario = document.getElementById('uLogin').value.trim(), senha = document.getElementById('uPass').value, id_perfil = document.getElementById('uProfile').value, err = document.getElementById('uErr'); if (!nome || !usuario || (!editingTeamUser && !senha) || !id_perfil) { err.textContent = 'Preencha nome, usuário, perfil e senha para novo cadastro.'; return; } const payload = { acao: editingTeamUser ? 'editar' : 'criar', nome, usuario, senha, id_perfil }; if (editingTeamUser) payload.id_usuario = editingTeamUser.id; const r = await persist('permissoes/usuarios.php', 'POST', payload); if (!r.sucesso) { err.textContent = r.erro || 'Não foi possível salvar.'; return; } closeMo('moUser'); selectedPermissionUser = r.id_usuario || selectedPermissionUser; toast(editingTeamUser ? 'Usuário atualizado.' : 'Usuário criado.'); renderPermissions(); }
async function deleteTeamUser() { const u = teamUsers.find(x => x.id === selectedPermissionUser); if (!u) return; openConfirmModal(`Excluir ${u.nome}?`, async () => { const r = await persist('permissoes/usuarios.php', 'POST', { acao: 'excluir', id_usuario: u.id }); if (r.sucesso) { selectedPermissionUser = null; renderPermissions(); } }); }
const PTABS = ['aprovacao', 'feed', 'arquivo', 'briefing', 'contratos', 'relatorios', 'financeiro', 'feedback', 'sugestoes'];
function goPTab(t, btn) {
  PTABS.forEach(x => document.getElementById('pane-' + x).style.display = x === t ? '' : 'none');
  document.querySelectorAll('#pNav button').forEach(b => b.classList.remove('active'));
  const b = btn || document.getElementById('pt-' + t); if (b) b.classList.add('active');
  if (t === 'feed') renderPFeed();
  if (t === 'arquivo') renderDrive();
  if (t === 'briefing') renderPBriefing();
  if (t === 'contratos') renderPContracts();
  if (t === 'relatorios') renderPRpts();
  if (t === 'financeiro') renderPFin();
  if (t === 'feedback') renderFeedback();
  if (t === 'sugestoes') renderSugestoes();
}

// ── FILL SELECTS ──────────────────────────────────────────────────────
