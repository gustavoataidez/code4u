// ── CONFIG API ───────────────────────────────────────────────────────
// Mantém API e arquivos no mesmo host da aplicação; evita que o ambiente de
// desenvolvimento busque mídias em outra instalação.
const API_BASE = new URL('api/', location.href).href;
const IMG_BASE = new URL('api/src/img/', location.href).href;

// Wrapper central de chamadas à API.
// method: GET/POST | path: ex 'posts/listar.php' | data: objeto (POST=JSON) ou FormData
// silencioso=true: suprime toast (usado em me.php e checks internos onde erro não é anomalia)
async function api(path, method = 'GET', data = null, silencioso = false) {
  const opts = { method, credentials: 'include', headers: {} };
  if (data instanceof FormData) {
    opts.body = data;
  } else if (data) {
    opts.headers['Content-Type'] = 'application/json';
    opts.body = JSON.stringify(data);
  }
  try {
    const res = await fetch(API_BASE + path, opts);
    const json = await res.json().catch(() => ({ sucesso: false, erro: 'Resposta inválida do servidor.' }));
    if (!json.sucesso && !silencioso && res.status !== 401) {
      toast(json.erro || json.mensagem || 'Erro na operação.', 'err');
    }
    return json;
  } catch (e) {
    if (!silencioso) toast('Falha de conexão com o servidor.', 'err');
    return { sucesso: false, erro: 'network' };
  }
}
function saveStatus(state) { const el = document.getElementById('saveState'); if (!el) return; el.textContent = state === 'saving' ? 'Salvando...' : state === 'saved' ? 'Salvo' : 'Não salvo'; el.className = `saveState ${state}`; if (state === 'saved') setTimeout(() => { if (el.textContent === 'Salvo') el.textContent = ''; }, 1800); }
async function persist(path, method, data) { saveStatus('saving'); const r = await api(path, method, data); saveStatus(r && r.sucesso ? 'saved' : 'failed'); return r; }
// GET com querystring a partir de um objeto de params
function qs(params) {
  const p = Object.entries(params || {}).filter(([, v]) => v !== undefined && v !== null && v !== '').map(([k, v]) => encodeURIComponent(k) + '=' + encodeURIComponent(v));
  return p.length ? '?' + p.join('&') : '';
}
// Resolve caminho de imagem: aceita nome de arquivo (vindo da API) e monta a URL completa.
// Se já vier como URL completa (http) ou base64 (legado), usa direto.
function imgUrl(name) {
  if (!name) return '';
  if (/^https?:\/\//i.test(name) || /^data:/i.test(name)) return name;
  return IMG_BASE + name;
}
const isVideo = media => !!media && (/^video\//i.test(media.type || '') || /\.(mp4|mov|webm|m4v)(?:$|[?#])/i.test(media.data || media.name || ''));

// Logo da agência: ajuste o nome do arquivo conforme o que estiver salvo em src/img/ no servidor.
const LOGO = imgUrl('logo-code4u.png');
['aLogo', 'appLogo', 'pc4uLogo', 'apubLogo'].forEach(id => { const e = document.getElementById(id); if (e) e.src = LOGO; });

// ── ESTADO EM MEMÓRIA (populado via API) ───────────────────────────────
let clients = [];
let posts = [];
let reports = [], invoices = [];
let contracts = [], driveFiles = {}, briefings = {}, onbState = {}, stories = [];
let notifs = [];
let teamUsers = [], teamProfiles = [], selectedPermissionUser = null;
let CU = null, CCID = null, editPid = null, curMedia = [], editCid = null, tempColors = [], driveFolder = null, pendRpt = null, agV = 'list', calM = new Date().getMonth(), calY = new Date().getFullYear();

// ── SESSÃO (mantém apenas login + tema no localStorage) ────────────────
function saveSession() {
  try {
    if (CU) localStorage.setItem('c4u_session', JSON.stringify({ type: 'team', data: CU }));
    else if (CCID) localStorage.setItem('c4u_session', JSON.stringify({ type: 'client', data: CCID }));
  } catch (e) { }
}
function clearSession() { try { localStorage.removeItem('c4u_session'); } catch (e) { } }

async function restoreSession() {
  // me.php verifica se a sessão PHP ainda está ativa e devolve os dados do usuário.
  // Usamos silencioso=true para não disparar toast de erro quando não há sessão (situação normal).
  const sess = await api('auth/me.php', 'GET', null, true);

  if (!sess.sucesso || !sess.logado) {
    clearSession();
    return false;
  }

  const usuario = sess.usuario;
  const perfil = (usuario.perfil || '').toUpperCase();

  if (perfil === 'CLIENTE') {
    // Login de cliente: id_cliente vem como "c3" ou número inteiro da API
    CCID = usuario.id_cliente || usuario.id_usuario;
    await enterClientPortal(usuario);
    return true;
  }

  // Login de equipe: monta CU no mesmo formato que doLogin() monta, para que
  // enterTeamApp() possa acessar CU.name, CU.role e CU.color sem erros.
  CU = {
    key:   usuario.id_usuario,
    name:  usuario.nome,
    role:  roleFromUser(usuario),
    color: usuario.cor || '#18A89A',
    raw:   usuario,
  };
  await enterTeamApp();

  return true;
}

// ── TEMA ──────────────────────────────────────────────────────────────
const THEMES = ['claro', 'branco', 'escuro'];
const THEME_LBL = { claro: 'Claro', branco: 'Branco', escuro: 'Escuro (azul)' };
function applyTheme(t) { if (!THEMES.includes(t)) t = 'claro'; document.documentElement.setAttribute('data-theme', t); try { localStorage.setItem('c4u_theme', t); } catch (e) { } }
function cycleTheme() { let cur = 'claro'; try { cur = localStorage.getItem('c4u_theme') || 'claro'; } catch (e) { } const next = THEMES[(THEMES.indexOf(cur) + 1) % THEMES.length]; applyTheme(next); toast('Tema: ' + THEME_LBL[next]); }
applyTheme((function () { try { return localStorage.getItem('c4u_theme') || 'claro'; } catch (e) { return 'claro'; } })());

// ── HELPERS ───────────────────────────────────────────────────────────
const esc = s => (s || '').replace(/&/g, '&amp;').replace(/</g, '&lt;').replace(/>/g, '&gt;').replace(/\n/g, '<br>');
const fd = d => { if (!d) return '—'; const [y, m, day] = d.split('-'); return `${day}/${m}/${y}`; };
const fdt = iso => { const d = new Date(iso); return d.toLocaleDateString('pt-BR') + ' ' + d.toLocaleTimeString('pt-BR', { hour: '2-digit', minute: '2-digit' }); };
const sl = s => ({ desenvolvimento: 'Em desenv.', criacao: 'Em criação', aprovacao: 'Aguardando', alteracao: 'Alteração', aprovado: 'Aprovado', agendar: 'Agendar', agendado: 'Agendado', publicado: 'Publicado' })[s] || s;
const curMonth = () => { const n = new Date(); return `${n.getFullYear()}-${String(n.getMonth() + 1).padStart(2, '0')}`; };
const toast = (msg, type = 'ok') => { const e = document.createElement('div'); e.className = `toast ${type}`; e.textContent = msg; document.getElementById('tcnt').appendChild(e); setTimeout(() => e.remove(), 3000); };
const closeMo = id => document.getElementById(id).classList.remove('open');
const getNets = () => [...document.querySelectorAll('#pNets .nchip.on')].map(e => e.dataset.n);
const setNets = ns => document.querySelectorAll('#pNets .nchip').forEach(e => e.classList.toggle('on', ns && ns.includes(e.dataset.n)));
const getCliLink = cid => location.href.split('?')[0] + '?cliente=' + cid;
document.querySelectorAll('.mo').forEach(e => e.addEventListener('click', ev => { if (ev.target === e) e.classList.remove('open'); }));

// ── MOBILE MENU ───────────────────────────────────────────────────────
function openMobMenu() { document.getElementById('mobMenu').style.display = 'block'; }
function closeMobMenu() { document.getElementById('mobMenu').style.display = 'none'; }

// ── AUTH ──────────────────────────────────────────────────────────────
function checkClientRoute() {
  const slug = new URLSearchParams(location.search).get('cliente'); if (!slug) return false;
  // Preenche o campo de usuário se soubermos o usuário do cliente; caso contrário deixa em branco.
  api('clientes/detalhe.php' + qs({ id_cliente: slug })).then(r => {
    if (r.sucesso && r.cliente) {
      document.getElementById('aUser').value = r.cliente.usuario || '';
      const ap = document.getElementById('aPass'); if (ap) ap.focus();
    }
  });
  return false;
}
async function checkApprovalRoute() {
  const pid = new URLSearchParams(location.search).get('approve'); if (!pid) return false;
  document.getElementById('authScreen').style.display = 'none';
  document.getElementById('apub').style.display = 'block';
  const con = document.getElementById('apubContent');
  const r = await api('posts/detalhe.php' + qs({ id_post: pid }));
  const p = r.sucesso ? r.post : null;
  if (!p) { con.innerHTML = '<div class="apubCard"><div style="text-align:center;color:var(--ml);padding:20px;">Post não encontrado.</div></div>'; return true; }
  const cli = p.cliente || null; const nets = (p.nets || []).join(', ');
  const img = p.media && p.media[0] ? `<img class="apubImg" src="${imgUrl(p.media[0].data)}" alt="">` : '';
  con.innerHTML = `<div class="apubCard" id="apubMain">
    <div class="apubCli">${cli ? esc(cli.name) : ''}</div>
    <div class="apubInfo"><div class="apubII"><strong>${nets || '—'}</strong>Rede</div><div class="apubII"><strong>${fd(p.date)}</strong>Data</div><div class="apubII"><strong>${p.time}</strong>Hora</div></div>
    <hr class="apubDiv">${img}<div style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--ml);margin-bottom:6px;">Texto</div>
    <div class="apubCap">${esc(p.cap)}</div><hr class="apubDiv">
    <div style="font-size:13px;font-weight:600;margin-bottom:9px;">Seu nome e comentário:</div>
    <input class="apubNI" id="apName" type="text" placeholder="Seu nome">
    <textarea class="apubCA" id="apCm" placeholder="Comentários..."></textarea>
    <button class="bApubOK" onclick="submitApub('${pid}','aprovado')">✅ Aprovar</button>
    <button class="bApubAlt" onclick="submitApub('${pid}','alteracao')">✏️ Solicitar alteração</button>
  </div>`;
  return true;
}
async function submitApub(pid, status) {
  const name = document.getElementById('apName').value.trim() || 'Cliente';
  const cm = document.getElementById('apCm').value.trim();
  const endpoint = status === 'aprovado' ? 'posts/aprovar.php' : 'posts/solicitar_alteracao.php';
  const r = await api(endpoint, 'POST', { id_post: pid, nome: name, comentario: cm || null });
  if (!r.sucesso) return;
  document.getElementById('apubMain').innerHTML = `<div class="sucMsg"><div class="ico">${status === 'aprovado' ? '🎉' : '✏️'}</div><h2>${status === 'aprovado' ? 'Post aprovado!' : 'Alteração solicitada!'}</h2><p>${status === 'aprovado' ? 'Obrigado! A equipe Code4U foi notificada.' : 'Em breve você receberá o conteúdo revisado.'}</p></div>`;
}
async function doLogin() {
  const errEl = document.getElementById('aErr'); errEl.textContent = '';
  const u = document.getElementById('aUser').value.trim();
  const pass = document.getElementById('aPass').value;
  if (!u) { errEl.textContent = 'Digite o usuário.'; return; }
  const r = await api('auth/login.php', 'POST', { usuario: u, senha: pass });
  if (!r.sucesso) { errEl.textContent = r.erro || 'Usuário ou senha incorretos.'; return; }
  if (r.usuario) {
    // Login de equipe (perfil ADM/CONTEUDO/DESIGNER) ou cliente (perfil CLIENTE), conforme retorno da API.
    const perfil = (r.usuario.perfil || '').toUpperCase();
    if (perfil === 'CLIENTE') {
      CCID = r.usuario.id_cliente || r.usuario.id_usuario;
      await enterClientPortal(r.usuario);
    } else {
      CU = { key: r.usuario.id_usuario, name: r.usuario.nome, role: roleFromUser(r.usuario), color: r.usuario.cor || '#18A89A', raw: r.usuario };
      await enterTeamApp();
    }
  }
}
function roleFromPerfil(perfil) {
  if (perfil === 'ADM') return 'admin';
  if (perfil === 'SOCIALMEDIA') return 'content';
  if (perfil === 'DESIGNER') return 'designer';
  return 'content';
}
function roleFromUser(usuario) {
  return Number(usuario?.id_perfil) === 1 ? 'admin' : roleFromPerfil((usuario?.perfil || '').toUpperCase());
}
function toggleUserMenu() {
  if (!CU || CU.role !== 'admin') return;
  const menu = document.getElementById('uMenu');
  menu.style.display = menu.style.display === 'none' ? 'block' : 'none';
}
function closeUserMenu() { const menu = document.getElementById('uMenu'); if (menu) menu.style.display = 'none'; }
document.addEventListener('click', ev => { if (!ev.target.closest('#uChip') && !ev.target.closest('#uMenu')) closeUserMenu(); });
async function loadClientData() {
  await Promise.all([
    fillMonths(), renderPApproval(), renderPFeed(), renderDrive(), renderPBriefing(), renderPContracts(), renderPRpts(), renderPFin()
  ]);
}
async function enterClientPortal(userData) {
  CCID = userData ? (userData.id_cliente || userData.id_usuario) : CCID;
  if (!CCID) return;
  const r = await api('clientes/detalhe.php' + qs({ id_cliente: CCID }));
  const c = r.sucesso ? r.cliente : null;
  document.getElementById('authScreen').style.display = 'none';
  const por = document.getElementById('portal'); por.style.display = 'flex'; por.style.flexDirection = 'column';
  document.getElementById('pc4uLogo').src = LOGO;
  const pl = document.getElementById('pCliLogo');
  if (c && c.logo) { pl.src = imgUrl(c.logoPortal || c.logo); pl.style.display = 'block'; } else { pl.style.display = 'none'; }
  saveSession();
  await loadClientData();
}
async function enterTeamApp() {
  document.getElementById('authScreen').style.display = 'none';
  const app = document.getElementById('app'); app.style.display = 'flex'; app.style.flexDirection = 'column';
  const displayName = CU.name || 'Usuário';
  document.getElementById('uName').textContent = displayName;
  const av = document.getElementById('uAv'); av.textContent = displayName[0]; av.style.background = CU.color;
  const avM = document.getElementById('uAvMob'); avM.textContent = displayName[0]; avM.style.background = CU.color;
  document.getElementById('uNameMob').textContent = displayName;
  const isA = CU.role === 'admin';
  document.getElementById('btnNP').style.display = (isA || CU.role === 'content' || CU.role === 'designer') ? '' : 'none';
  document.getElementById('btnNC').style.display = isA ? '' : 'none';
  document.getElementById('btnRep').style.display = isA ? '' : 'none';
  document.getElementById('btnInv').style.display = isA ? '' : 'none';
  document.getElementById('mobRep').style.display = isA ? '' : 'none';
  document.getElementById('mobInv').style.display = isA ? '' : 'none';
  document.getElementById('nt-contratos').style.display = isA ? '' : 'none';
  document.getElementById('mobContratos').style.display = isA ? '' : 'none';
  document.getElementById('nt-faturas').style.display = isA ? '' : 'none';
  document.getElementById('mobFaturas').style.display = isA ? '' : 'none';
  document.getElementById('nt-onboarding').style.display = isA ? '' : 'none';
  document.getElementById('mobOnboarding').style.display = isA ? '' : 'none';
  document.getElementById('nt-permissoes').style.display = isA ? '' : 'none';
  document.getElementById('mobPermissoes').style.display = isA ? '' : 'none';
  document.getElementById('btnManageUsers').style.display = isA ? '' : 'none';
  const relNav = document.getElementById('nt-relatorios'); if (relNav) relNav.style.display = isA ? '' : 'none';
  const relMob = document.getElementById('mobRelatorios'); if (relMob) relMob.style.display = isA ? '' : 'none';
  document.getElementById('nt-stories').style.display = '';
  document.getElementById('mobStories').style.display = '';
  saveSession();
  await loadClients();
  fillSelects(); fillMonths(); renderKanban(); renderNotifs();
}
async function doLogout() {
  await api('auth/logout.php', 'POST', {});
  CU = null; CCID = null; clearSession();
  ['app', 'portal'].forEach(id => { document.getElementById(id).style.display = 'none'; });
  document.getElementById('authScreen').style.display = 'flex';
  document.getElementById('aPass').value = ''; document.getElementById('aErr').textContent = '';
  document.getElementById('aUser').value = '';
}

// ── CARREGAMENTO DE DADOS (API) ─────────────────────────────────────────
async function loadClients() {
  const r = await api('clientes/listar.php');
  clients = r.sucesso ? (r.clientes || []) : [];
}
async function loadPosts(filters) {
  const params = Object.assign({ limit: 100 }, filters || {});
  const r = await api('posts/listar.php' + qs(params));
  if (!r.sucesso) return [];
  const sorted = (r.posts || []).sort((a, b) => {
    const ad = `${a.date || ''} ${a.time || ''}`;
    const bd = `${b.date || ''} ${b.time || ''}`;
    const cmp = bd.localeCompare(ad);
    return cmp || (Number(b.id || 0) - Number(a.id || 0));
  });
  return params.ordem_data === 'asc' ? sorted.reverse() : sorted;
}
async function loadStories(filters) {
  const r = await api('stories/listar.php' + qs(filters));
  return r.sucesso ? (r.stories || []) : [];
}
async function loadNotifs() {
  const r = await api('notificacoes/listar.php');
  notifs = r.sucesso ? (r.notificacoes || []) : [];
}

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
function fillSelects() {
  ['fltCli', 'fltAgenda', 'pCli', 'feedCli', 'rCli', 'rptCli', 'iCli'].forEach(id => {
    const el = document.getElementById(id); if (!el) return;
    const isF = !['pCli', 'rCli', 'iCli'].includes(id);
    el.innerHTML = isF ? `<option value="">${id === 'feedCli' ? 'Selecione um cliente' : 'Todos os clientes'}</option>` : '';
    clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); });
  });
}
function fillDriveSelect() { const el = document.getElementById('driveCli'); if (!el) return; el.innerHTML = '<option value="">Selecione um cliente</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); }
function fillOnbSelect() { const el = document.getElementById('onbCli'); if (!el) return; el.innerHTML = '<option value="">Selecione um cliente</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); }
function fillBfSelect() { const el = document.getElementById('bfCli'); if (!el) return; el.innerHTML = '<option value="">Selecione um cliente</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); }
function fillCtSelect() { const el = document.getElementById('ctCli'); if (!el) return; const cur = el.value; el.innerHTML = '<option value="">Selecione um cliente</option>'; clients.forEach(c => { const o = document.createElement('option'); o.value = c.id; o.textContent = c.name; el.appendChild(o); }); el.value = cur; }
function renderTeamContracts() {
  const con = document.getElementById('ctTeamContent'); if (!con) return;
  const cid = document.getElementById('ctCli').value;
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">👆</div>Selecione um cliente.</div>'; return; }
  const cc = contracts.filter(c => c.cid === cid).sort((a, b) => b.date.localeCompare(a.date));
  let h = `<div style="margin-bottom:14px;"><div class="dup" style="max-width:350px;position:relative;"><input type="file" accept=".pdf,.doc,.docx,image/*" onchange="uploadTeamContract(event)" style="position:absolute;inset:0;opacity:0;cursor:pointer;width:100%;height:100%;"><div style="font-size:18px;margin-bottom:2px;">📄</div><div style="font-size:12px;color:var(--ml);">Anexar contrato ou proposta</div></div></div>`;
  if (!cc.length) h += '<div class="empty"><div class="empty-ico">📄</div>Nenhum documento.</div>';
  else cc.forEach(c => { h += `<div class="ctItem"><div class="ctIco">📄</div><div style="flex:1;"><div class="ctName">${esc(c.name)}</div><div class="ctDate">${fd(c.date)}</div></div><a href="${c.data}" download="${c.name}" style="padding:5px 11px;background:rgba(24,168,154,.08);border:1.5px solid rgba(24,168,154,.25);border-radius:7px;color:#18A89A;font-size:12px;font-weight:600;text-decoration:none;margin-right:6px;">⬇ Baixar</a><button class="btn dn" onclick="delTeamContract('${c.id}')">Excluir</button></div>`; });
  con.innerHTML = h;
}
function uploadTeamContract(e) { const f = e.target.files[0]; if (!f) return; const cid = document.getElementById('ctCli').value; if (!cid) { toast('Selecione um cliente.', 'err'); return; } const r = new FileReader(); r.onload = ev => { contracts.push({ id: 'ct' + Date.now(), cid: cid, name: f.name, data: ev.target.result, date: new Date().toISOString().slice(0, 10) }); renderTeamContracts(); toast('Documento enviado!'); }; r.readAsDataURL(f); }
function delTeamContract(id) { if (!confirm('Excluir este documento?')) return; contracts = contracts.filter(c => c.id !== id); renderTeamContracts(); toast('Documento excluído.'); }
function fillMonths() { ['feedMonth', 'pfMonth'].forEach(id => { const el = document.getElementById(id); if (!el) return; el.innerHTML = ''; const now = new Date(); for (let i = -2; i < 5; i++) { const d = new Date(now.getFullYear(), now.getMonth() + i, 1); const val = `${d.getFullYear()}-${String(d.getMonth() + 1).padStart(2, '0')}`; const lbl = d.toLocaleString('pt-BR', { month: 'long', year: 'numeric' }); const o = document.createElement('option'); o.value = val; o.textContent = lbl.charAt(0).toUpperCase() + lbl.slice(1); if (i === 0) o.selected = true; el.appendChild(o); } }); }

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
        capLine = `<div class="cCap">${esc(p.cap)}</div>`;
      }
      card.innerHTML = `${visual}<div class="cCli">${cli ? esc(cli.name) : '—'}</div>${capLine}<div class="cMeta"><div class="cDate">📅${fd(p.date)} ${p.time}</div><div style="display:flex;gap:2px;align-items:center;">${hasCliCm ? '<div class="cBadge">💬</div>' : ''}<div class="cNets">${nets}</div></div></div>`;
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
  const cmsH = viewCms.map(c => `<div class="cmItem"><div class="cmAuth">${esc(c.auth)}</div><div class="cmTxt">${esc(c.txt)}</div><div class="cmDate">${fdt(c.date)}</div></div>`).join('') || '<div style="color:var(--ml);font-size:13px;">Sem comentários.</div>';
  document.getElementById('moFCellT').textContent = fd(p.date);
  const imgSrc = p.media && p.media[0] ? p.media[0].data : p.img;
  const m0 = p.media && p.media[0];
  const isVid = isVideo(m0);
  const fcUrl = imgUrl(imgSrc);
  let h = imgSrc ? (isVid
    ? `<video src="${fcUrl}" style="width:100%;max-height:230px;object-fit:cover;border-radius:9px;margin-bottom:10px;" controls playsinline preload="metadata"></video>`
    : `<img src="${fcUrl}" style="width:100%;max-height:230px;object-fit:cover;border-radius:9px;margin-bottom:10px;cursor:pointer;" onclick="openLightbox('${fcUrl}',false)" alt="">`) : '';
  h += `<div style="font-size:12px;color:var(--ml);margin-bottom:6px;">📅${fd(p.date)} · ${p.time} · ${(p.nets || []).join(', ')}</div>`;
  h += `<div style="font-size:14px;line-height:1.55;white-space:pre-wrap;margin-bottom:11px;">${esc(p.cap)}</div>${p.hashtags ? `<div style="font-size:13px;line-height:1.5;color:var(--m);white-space:pre-wrap;margin-bottom:11px;">${esc(p.hashtags)}</div>` : ''}`;
  if (isTeam) h += `<span class="sb s-${p.status}" style="margin-bottom:11px;display:inline-flex;">${sl(p.status)}</span>`;
  h += `<div class="cmSec" style="margin-top:0;"><div class="cmTitle">${isTeam ? 'Comentários internos' : 'Seus comentários'}</div>${cmsH}`;
  h += `<div class="cmInput" style="margin-top:7px;"><input type="text" id="fCellCm" placeholder="Comentário..." style="flex:1;padding:7px 10px;background:var(--s2);border:1.5px solid var(--b);border-radius:7px;color:var(--tx);font-size:13px;font-family:inherit;outline:none;"><button class="btn ac" onclick="submitFCellCm('${pid}')">Enviar</button></div></div>`;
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

// ── CLIENTS ───────────────────────────────────────────────────────────
async function renderClients() {
  const isAdmin = CU && CU.role === 'admin';
  await loadClients();
  const allPosts = await loadPosts({});
  document.getElementById('cgrid').innerHTML = clients.map(c => {
    const cp = allPosts.filter(p => p.cid === c.id);
    const pend = cp.filter(p => p.status === 'aprovacao').length;
    const sched = cp.filter(p => ['agendado', 'agendar'].includes(p.status)).length;
    const logoEl = c.logo ? `<img class="clogoimg" src="${imgUrl(c.logo)}" alt="">` : `<div class="cinit" style="background:${c.color}">${c.name[0]}</div>`;
    if (isAdmin) {
      return `<div class="ccard" onclick="openCliEdit('${c.id}')">${logoEl}<div class="cname">${esc(c.name)}</div><div class="cpass">Usuário: <code>${esc(cliUser(c))}</code></div><div class="cstats"><div class="cstat"><span>${pend}</span>Pendentes</div><div class="cstat"><span>${sched}</span>Agendados</div><div class="cstat"><span>${cp.length}</span>Total</div></div></div>`;
    } else {
      const bib = c.bib || {};
      return `<div class="ccard" onclick="openCliEdit('${c.id}')">${logoEl}<div class="cname">${esc(c.name)}</div>${bib.tom ? `<div style="font-size:11px;color:var(--ml);margin-bottom:4px;"><b style="color:var(--m);">Tom:</b> ${esc(bib.tom.substring(0, 50))}${bib.tom.length > 50 ? '...' : ''}</div>` : ''}<div style="display:flex;gap:4px;flex-wrap:wrap;margin-bottom:8px;">${(bib.cores || []).map(cor => `<div style="width:18px;height:18px;border-radius:4px;background:${cor};border:1px solid var(--b);" title="${cor}"></div>`).join('')}</div><div class="cstats"><div class="cstat"><span>${pend}</span>Pendentes</div><div class="cstat"><span>${cp.length}</span>Total</div></div></div>`;
    }
  }).join('');
}
const cliUser = c => c.user || (c.name || '').split(' ')[0] || '';
function copyCliLink(cid) { navigator.clipboard.writeText(getCliLink(cid)).then(() => toast('Link copiado!')); }
function openBibModal(cid) {
  const c = clients.find(x => x.id === cid); if (!c) return;
  const bib = c.bib || {};
  document.getElementById('moBibT').textContent = `Biblioteca — ${c.name}`;
  const sec = (t, v) => v ? `<div class="bibCard"><h4>${t}</h4><p>${esc(v)}</p></div>` : '';
  let h = `<div class="bibGrid">`;
  h += sec('Tom de voz', bib.tom); h += sec('Persona', bib.persona); h += sec('Público-alvo', bib.publico); h += sec('Concorrentes', bib.conc); h += sec('Fontes', bib.fontes);
  if ((bib.cores || []).length) h += `<div class="bibCard"><h4>Paleta de cores</h4><div style="display:flex;gap:5px;flex-wrap:wrap;">${bib.cores.map(cor => `<div style="width:26px;height:26px;border-radius:6px;background:${cor};border:1.5px solid var(--b);" title="${cor}"></div>`).join('')}</div></div>`;
  const socH = (bib.social || []).filter(Boolean).map(l => `<a href="${esc(l)}" target="_blank" style="color:#18A89A;font-size:13px;display:block;">${esc(l)}</a>`).join('');
  if (socH) h += `<div class="bibCard"><h4>Redes sociais</h4>${socH}</div>`;
  const lksH = (bib.links || []).filter(Boolean).map(l => `<a href="${esc(l)}" target="_blank" style="color:#18A89A;font-size:13px;display:block;">${esc(l)}</a>`).join('');
  if (lksH) h += `<div class="bibCard"><h4>Links importantes</h4>${lksH}</div>`;
  h += '</div>';
  if (c.logo) h += `<div class="bibCard" style="margin-top:10px;"><h4>Logo</h4><img src="${imgUrl(c.logo)}" style="max-height:60px;max-width:160px;object-fit:contain;"></div>`;
  document.getElementById('moBibBody').innerHTML = h;
  document.getElementById('moBib').classList.add('open');
}

// ── POST MODAL ────────────────────────────────────────────────────────
// O HTML usa <select> com value "client"/"internal"; o banco usa char "S"/"N" (S = precisa aprovação do cliente).
const apToSN = v => v === 'client' ? 'S' : 'N';
const snToAp = v => v === 'S' ? 'client' : 'internal';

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
  document.getElementById('pLink').value = genApprLink(id);
  document.getElementById('pLinkSec').style.display = ''; document.getElementById('pEditSec').style.display = '';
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
function genApprLink(pid) { return location.href.split('?')[0] + '?approve=' + pid; }
function copyPostLink() { navigator.clipboard.writeText(document.getElementById('pLink').value).then(() => toast('Link copiado!')); }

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

// ── PORTAL APPROVAL ───────────────────────────────────────────────────
function apMediaHtml(m, elId) {
  if (!m) return '<div class="apImgPh">🖼️</div>';
  const isVid = isVideo(m);
  const url = imgUrl(m.data);
  return isVid
    ? `<video id="${elId}" class="apImg" src="${url}" style="width:100%;object-fit:cover;cursor:pointer;" controls playsinline preload="metadata" onclick="event.stopPropagation();openLightbox('${url}',true)"></video>`
    : `<img id="${elId}" class="apImg" src="${url}" style="width:100%;object-fit:cover;cursor:pointer;" onclick="openLightbox('${url}',false)" alt="">`;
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
  const allPosts = await loadPosts({ id_cliente: CCID });
  const pend = allPosts.filter(p => p.status === 'aprovacao');
  window._apMedia = {}; pend.forEach(p => { window._apMedia[p.id] = p.media || []; });
  const con = document.getElementById('apList');
  con.innerHTML = `<div id="apSubNav" style="display:flex;gap:8px;margin-bottom:14px;padding-bottom:12px;border-bottom:1px solid var(--b);">
    <button class="apTabBtn active" style="background:#18A89A;color:#fff;border-color:#18A89A;" onclick="goApTab('feed',this)">Aprovação Feed</button>
    <button class="apTabBtn" onclick="goApTab('stories',this)">Aprovação Stories</button>
  </div><div id="apPaneFeed"></div><div id="apPaneStories" style="display:none;"></div>`;
  const feedCon = document.getElementById('apPaneFeed');
  let h = '';
  if (!pend.length) { h += '<div class="empty" style="margin-top:8px"><div class="empty-ico">✅</div>Nenhum post aguardando aprovação.</div>'; }
  else h += pend.map(p => {
    const media = p.media || [];
    const isCar = media.length > 1;
    const elId = `apImgEl${p.id}`;
    const imgHtml = media.length ? `<div class="apImgWrap" id="apImgWrap${p.id}" data-idx="0" style="position:relative;">
      ${apMediaHtml(media[0], elId)}
      ${isCar ? `<div style="position:absolute;top:6px;right:6px;background:rgba(0,0,0,.6);color:#fff;font-size:10px;padding:2px 7px;border-radius:9px;">🎠 Carrossel · ${media.length}</div>
      <button id="apPrev${p.id}" onclick="event.stopPropagation();apCarNav('${p.id}',-1)" style="display:none;position:absolute;left:5px;top:50%;transform:translateY(-50%);background:rgba(0,0,0,.5);color:#fff;border:none;border-radius:50%;width:24px;height:24px;cursor:pointer;font-size:14px;">‹</button>
      <button onclick="event.stopPropagation();apCarNav('${p.id}',1)" style="position:absolute;right:5px;top:50%;transform:translateY(-50%);background:rgba(0,0,0,.5);color:#fff;border:none;border-radius:50%;width:24px;height:24px;cursor:pointer;font-size:14px;">›</button>` : ''}
    </div>` : '<div class="apImgPh">🖼️</div>';
    return `<div class="apcard" id="apc${p.id}">${imgHtml}<div class="apBody"><div class="apMeta">📅${fd(p.date)} · ${p.time} · ${(p.nets || []).join(', ')}</div><div class="apCap">${esc(p.cap)}</div><div class="apActs"><button class="bAppr" onclick="pApprove('${p.id}')">✅ Aprovar</button><button class="bReq" onclick="pReqChange('${p.id}')">✏️ Alterar</button></div></div></div>`;
  }).join('');
  feedCon.innerHTML = h;
  const stCon = document.getElementById('apPaneStories');
  const cs = (await loadStories({ id_cliente: CCID })).sort((a, b) => (b.date || '').localeCompare(a.date || ''));
  if (!cs.length) { stCon.innerHTML = '<div class="empty" style="margin-top:8px"><div class="empty-ico">📱</div>Nenhum story.</div>'; }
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
  toast('Post aprovado!');
  const remaining = document.getElementById('apList').querySelectorAll('.apcard').length;
  if (!remaining) renderPApproval();
}
function pReqChange(pid) {
  document.getElementById('changeCm').value = '';
  document.getElementById('changeBtnOk').onclick = async () => {
    const txt = document.getElementById('changeCm').value.trim();
    const r = await api('posts/solicitar_alteracao.php', 'POST', { id_post: pid, comentario: txt || null });
    if (!r.sucesso) return;
    closeMo('moChange'); document.getElementById('apc' + pid)?.remove(); toast('Alteração solicitada!');
    const remaining = document.getElementById('apList').querySelectorAll('.apcard').length;
    if (!remaining) renderPApproval();
  };
  document.getElementById('moChange').classList.add('open');
}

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
    pi.forEach(p => { const img = p.media && p.media[0] ? p.media[0].data : p.img; h += `<div class="dfile"><img src="${imgUrl(img)}" alt=""><div class="dfile-name">Post ${fd(p.date)}</div></div>`; });
    files.forEach(f => { h += `<div class="dfile">${driveResource(imgUrl(f.data), f.name, f.type)}<div class="dfile-name">${esc(f.name)}</div></div>`; });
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

// ── ONBOARDING ────────────────────────────────────────────────────────
const ONB = [
  { l: 'Contrato assinado', r: 'Comercial' }, { l: 'Pagamento confirmado', r: 'Financeiro' }, { l: 'Formulário de briefing preenchido', r: 'Cliente' },
  { l: 'Logo recebida', r: 'Cliente' }, { l: 'Manual da marca recebido', r: 'Cliente' }, { l: 'Fotos e vídeos enviados', r: 'Cliente' },
  { l: 'Acessos ao Instagram', r: 'Cliente' }, { l: 'Acesso ao Facebook Business', r: 'Cliente' }, { l: 'Acesso ao Google Ads', r: 'Cliente' },
  { l: 'Acesso ao Google Analytics', r: 'Equipe' }, { l: 'Acesso ao Tag Manager', r: 'Equipe' }, { l: 'Acesso ao domínio', r: 'Cliente' },
  { l: 'Acesso à hospedagem', r: 'Cliente' }, { l: 'Grupo de WhatsApp criado', r: 'Equipe' }, { l: 'Pasta do Google Drive criada', r: 'Equipe' },
  { l: 'Projeto criado no sistema', r: 'Equipe' }, { l: 'Primeira reunião agendada', r: 'Equipe' }, { l: 'Estratégia aprovada', r: 'Cliente' },
];
async function renderOnboarding() {
  const cid = document.getElementById('onbCli').value; const con = document.getElementById('onbContent'); if (!con) return;
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">✅</div>Selecione um cliente.</div>'; return; }
  if (!onbState[cid]) {
    const r = await api('onboarding/listar.php' + qs({ id_cliente: cid }), 'GET', null, true);
    const state = new Array(ONB.length).fill(false);
    if (r.sucesso) (r.concluidos || []).forEach(i => { if (i >= 0 && i < ONB.length) state[i] = true; });
    onbState[cid] = state;
  }
  const state = onbState[cid]; const done = state.filter(Boolean).length; const pct = Math.round(done / ONB.length * 100);
  let h = `<div class="onbCard"><div style="display:flex;align-items:center;justify-content:space-between;"><div style="font-family:'Montserrat',sans-serif;font-weight:800;">${done}/${ONB.length} concluídos</div><div style="font-family:'Montserrat',sans-serif;font-weight:800;font-size:18px;color:${pct === 100 ? '#16a34a' : '#18A89A'};">${pct}%</div></div><div class="onbBar"><div class="onbFill" style="width:${pct}%;background:${pct === 100 ? '#16a34a' : '#18A89A'};"></div></div></div>`;
  const rColors = { Comercial: '#7c3aed', Financeiro: '#d97706', Cliente: '#18A89A', Equipe: '#2563eb' };
  ['Comercial', 'Financeiro', 'Cliente', 'Equipe'].forEach(grp => {
    const steps = ONB.map((s, i) => ({ ...s, i })).filter(s => s.r === grp);
    const gDone = steps.filter(s => state[s.i]).length;
    h += `<div class="onbCard"><div style="display:flex;align-items:center;justify-content:space-between;margin-bottom:10px;"><div style="display:flex;align-items:center;gap:7px;"><div style="width:7px;height:7px;border-radius:50%;background:${rColors[grp] || '#888'};"></div><div style="font-weight:700;font-size:13px;">${grp}</div></div><div style="font-size:12px;color:var(--ml);">${gDone}/${steps.length}</div></div>`;
    steps.forEach(s => { const ck = state[s.i]; h += `<div class="onbItem" onclick="toggleOnb('${cid}',${s.i})"><div class="onbCheck ${ck ? 'done' : ''}"></div><div class="onbLabel ${ck ? 'done' : ''}">${esc(s.l)}</div></div>`; });
    h += '</div>';
  });
  con.innerHTML = h;
}
async function toggleOnb(cid, idx) {
  if (!onbState[cid]) onbState[cid] = new Array(ONB.length).fill(false);
  const novo = !onbState[cid][idx];
  onbState[cid][idx] = novo; renderOnboarding();
  await persist('onboarding/salvar.php', 'POST', { id_cliente: cid, indice: idx, concluido: novo });
}

// ── BRIEFINGS ─────────────────────────────────────────────────────────
const BF = {
  'Social Media': { icon: '📱', fields: [{ id: 'empresa', l: 'Nome da Empresa', t: 'text' }, { id: 'email', l: 'E-mail', t: 'email' }, { id: 'telefone', l: 'Telefone', t: 'text' }, { id: 'atividades', l: 'Principais atividades da empresa', t: 'ta' }, { id: 'tempo', l: 'Há quanto tempo no mercado?', t: 'text' }, { id: 'produtos', l: 'Produtos e/ou serviços', t: 'ta' }, { id: 'sobre', l: 'Conte mais sobre a empresa', t: 'ta' }, { id: 'termos', l: 'Termos que demonstram o que vende', t: 'ta' }, { id: 'vista', l: 'Como quer ser vista?', t: 'ta' }, { id: 'problemas', l: 'Problemas que resolve', t: 'ta' }, { id: 'mvv', l: 'Missão, Visão e Valor', t: 'ta' }, { id: 'fortes', l: 'Pontos fortes', t: 'ta' }, { id: 'fracos', l: 'Pontos fracos', t: 'ta' }, { id: 'diferenciais', l: 'Diferenciais', t: 'ta' }, { id: 'clientes', l: 'Perfil dos clientes (idade, sexo, classe social, etc.)', t: 'ta' }, { id: 'preocupacoes', l: 'Principais preocupações do público', t: 'ta' }, { id: 'mensagens', l: 'Mensagens mais importantes', t: 'ta' }, { id: 'admira', l: 'Empresas do ramo que admira (@ Instagram)', t: 'ta' }, { id: 'concorrentes', l: 'Principais concorrentes (mínimo 3)', t: 'ta' }, { id: 'outros', l: 'Outras informações', t: 'ta' }] },
  'Tráfego Pago': { icon: '💰', fields: [{ id: 'empresa', l: 'Nome da Empresa', t: 'text' }, { id: 'email', l: 'E-mail', t: 'email' }, { id: 'telefone', l: 'Telefone', t: 'text' }, { id: 'atividades', l: 'Principais atividades', t: 'ta' }, { id: 'produtos', l: 'Produtos e/ou serviços', t: 'ta' }, { id: 'ticket', l: 'Ticket médio', t: 'text' }, { id: 'objetivo', l: 'Objetivo com tráfego pago', t: 'sel', opts: ['Gerar mais vendas', 'Gerar mais engajamento', 'Enviar pessoas para site/WhatsApp', 'Crescer perfil', 'Captação de leads'] }, { id: 'metas', l: 'Metas específicas', t: 'ta' }, { id: 'plataformas', l: 'Plataformas para anunciar', t: 'sel', opts: ['Google Ads', 'Meta Ads', 'TikTok Ads', 'LinkedIn Ads'] }, { id: 'orcamento', l: 'Orçamento mensal', t: 'text' }, { id: 'clientes', l: 'Perfil dos clientes', t: 'ta' }, { id: 'criativos', l: 'Possui criativos prontos?', t: 'ta' }, { id: 'tom', l: 'Tom de comunicação', t: 'text' }, { id: 'relatorios', l: 'Como acompanhar resultados?', t: 'sel', opts: ['Relatórios semanais', 'Relatórios quinzenais', 'Relatórios mensais'] }, { id: 'outros', l: 'Outras informações', t: 'ta' }] },
  'Desenvolvimento de Site': { icon: '🌐', fields: [{ id: 'empresa', l: 'Nome da Empresa', t: 'text' }, { id: 'email', l: 'E-mail', t: 'email' }, { id: 'telefone', l: 'Telefone', t: 'text' }, { id: 'atividades', l: 'Principais atividades', t: 'ta' }, { id: 'produtos', l: 'Produtos e/ou serviços', t: 'ta' }, { id: 'sobre', l: 'Conte mais sobre a empresa', t: 'ta' }, { id: 'mvv', l: 'Missão, Visão e Valor', t: 'ta' }, { id: 'fortes', l: 'Pontos fortes', t: 'ta' }, { id: 'fracos', l: 'Pontos fracos', t: 'ta' }, { id: 'diferenciais', l: 'Diferenciais', t: 'ta' }, { id: 'cores', l: 'Cores da empresa', t: 'text' }, { id: 'dominio', l: 'Possui domínio?', t: 'sel', opts: ['Sim', 'Não'] }, { id: 'plataforma_dominio', l: 'Plataforma do domínio', t: 'text' }, { id: 'hospedagem', l: 'Possui hospedagem?', t: 'sel', opts: ['Sim', 'Não'] }, { id: 'site_atual', l: 'Link do site atual', t: 'text' }, { id: 'clientes', l: 'Perfil dos clientes', t: 'ta' }, { id: 'admira', l: 'Sites que admira', t: 'ta' }, { id: 'concorrentes', l: 'Principais concorrentes', t: 'ta' }, { id: 'aparencia', l: 'Aparência esperada', t: 'sel', opts: ['Popular', 'Moderno', 'Minimalista', 'Clean', 'Artístico/Colorido'] }, { id: 'outros', l: 'Outras informações', t: 'ta' }] },
  'Identidade Visual': { icon: '🎨', fields: [{ id: 'empresa', l: 'Nome da Empresa', t: 'text' }, { id: 'significado', l: 'O nome possui algum significado?', t: 'ta' }, { id: 'segmento', l: 'Segmento de atuação', t: 'text' }, { id: 'produtos', l: 'Produtos ou serviços', t: 'ta' }, { id: 'slogan', l: 'A marca possui slogan?', t: 'text' }, { id: 'caracteristicas', l: 'Características da marca', t: 'sel', opts: ['Moderna', 'Premium', 'Sofisticada', 'Minimalista', 'Elegante', 'Jovem', 'Criativa', 'Tecnológica', 'Tradicional', 'Acolhedora'] }, { id: 'cores_usar', l: 'Cores que deseja usar', t: 'text' }, { id: 'cores_nao', l: 'Cores que NÃO deseja usar', t: 'text' }, { id: 'simbolo', l: 'Símbolo ou elemento que gostaria de incluir', t: 'ta' }, { id: 'nao_quer', l: 'O que NÃO quer de forma alguma', t: 'ta' }, { id: 'admira', l: 'Marcas/logotipos que admira', t: 'ta' }, { id: 'historia', l: 'História ou inspiração importante', t: 'ta' }, { id: 'outros', l: 'Outras informações', t: 'ta' }] },
};
async function renderBriefings() {
  const cid = document.getElementById('bfCli').value; const con = document.getElementById('bfContent'); if (!con) return;
  if (!cid) { con.innerHTML = '<div class="empty"><div class="empty-ico">📋</div>Selecione um cliente.</div>'; return; }
  const loaded = await api('briefing/listar.php' + qs({id_cliente: cid}), 'GET', null, true); if (loaded.sucesso) briefings[cid] = loaded.briefings || {};
  const cb = briefings[cid] || {};
  let h = '<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(200px,1fr));gap:11px;">';
  Object.entries(BF).forEach(([type, form]) => { const filled = cb[type]; const done = !!filled; h += `<div style="background:var(--w);border:1.5px solid ${done ? '#18A89A' : 'var(--b)'};border-radius:12px;padding:16px;cursor:pointer;" onclick="openBfForm('${cid}','${type}')"><div style="font-size:26px;margin-bottom:7px;">${form.icon}</div><div style="font-family:'Montserrat',sans-serif;font-weight:800;font-size:14px;margin-bottom:4px;">${type}</div><div style="font-size:12px;color:${done ? '#16a34a' : 'var(--ml)'};">${done ? '✅ Preenchido em ' + fd(filled.date) : 'Não preenchido'}</div></div>`; });
  h += '</div>'; con.innerHTML = h;
}
async function renderPBriefing() {
  if (!CCID) return;
  const loaded = await api('briefing/listar.php' + qs({id_cliente: CCID}), 'GET', null, true); if (loaded.sucesso) briefings[CCID] = loaded.briefings || {};
  const cb = briefings[CCID] || {}; const con = document.getElementById('pBfContent'); if (!con) return;
  let h = '<div style="display:grid;grid-template-columns:repeat(auto-fill,minmax(160px,1fr));gap:10px;">';
  Object.entries(BF).forEach(([type, form]) => { const filled = cb[type]; const done = !!filled; h += `<div style="background:var(--w);border:1.5px solid ${done ? '#18A89A' : 'var(--b)'};border-radius:12px;padding:14px;cursor:pointer;" onclick="openBfForm('${CCID}','${type}')"><div style="font-size:24px;margin-bottom:6px;">${form.icon}</div><div style="font-family:'Montserrat',sans-serif;font-weight:800;font-size:13px;margin-bottom:3px;">${type}</div><div style="font-size:12px;color:${done ? '#16a34a' : 'var(--ml)'};">${done ? '✅ Preenchido' : 'Clique para preencher'}</div></div>`; });
  h += '</div>'; con.innerHTML = h;
}
async function openBfForm(cid, type) {
  const form = BF[type]; if (!form) return;
  const loaded = await api('briefing/listar.php' + qs({id_cliente: cid}), 'GET', null, true);
  if (loaded.sucesso) briefings[cid] = loaded.briefings || {};
  const ans = (briefings[cid] || {})[type]?.answers || {};
  let h = '';
  form.fields.forEach(f => {
    const val = ans[f.id] || '';
    h += `<div class="fd"><label>${esc(f.l)}</label>`;
    if (f.t === 'ta') h += `<textarea id="bff_${f.id}" style="min-height:65px;">${esc(val)}</textarea>`;
    else if (f.t === 'sel') h += `<select id="bff_${f.id}">${(f.opts || []).map(o => `<option ${val === o ? 'selected' : ''}>${esc(o)}</option>`).join('')}</select>`;
    else h += `<input type="${f.t || 'text'}" id="bff_${f.id}" value="${esc(val)}">`;
    h += '</div>';
  });
  document.getElementById('moBfT').textContent = `${form.icon} Briefing — ${type}`;
  document.getElementById('moBfBody').innerHTML = h;
  document.getElementById('moBfSave').onclick = async () => {
    const answers = {}; form.fields.forEach(f => { const el = document.getElementById('bff_' + f.id); if (el) answers[f.id] = el.value; });
    const saved = await persist('briefing/salvar.php','POST',{id_cliente:cid,tipo:type,answers});
    if (!saved.sucesso) return;
    if (!briefings[cid]) briefings[cid] = {}; briefings[cid][type] = { answers, date: new Date().toISOString().slice(0, 10) };
    closeMo('moBf'); toast('Briefing salvo!'); renderBriefings(); renderPBriefing();
  };
  document.getElementById('moBf').classList.add('open');
}

async function renderFeedback() {
  const con=document.getElementById('feedbackContent'); if(!con||!CCID)return;
  const r=await api('feedback/listar.php'+qs({id_cliente:CCID}),'GET',null,true); const rows=r.feedbacks||[];
  con.innerHTML=`<div class="feedbackForm"><label>Nota</label><select id="fbNota"><option value="5">★★★★★</option><option value="4">★★★★☆</option><option value="3">★★★☆☆</option><option value="2">★★☆☆☆</option><option value="1">★☆☆☆☆</option></select><label>Comentário</label><textarea id="fbTexto" placeholder="Conte como foi sua experiência..."></textarea><button class="btn ac" onclick="saveFeedback()">Enviar feedback</button></div><h3>Feedbacks enviados</h3>${rows.map(x=>`<div class="fbItem"><strong>${'★'.repeat(x.nota)}${'☆'.repeat(5-x.nota)}</strong><div>${esc(x.comentario||'')}</div><small>${fdt(x.criado_em)}</small></div>`).join('')||'<div class="empty">Nenhum feedback enviado.</div>'}`;
}
async function saveFeedback(){const r=await persist('feedback/salvar.php','POST',{id_cliente:CCID,nota:+document.getElementById('fbNota').value,comentario:document.getElementById('fbTexto').value});if(r.sucesso){toast('Feedback enviado!');renderFeedback();}}
async function renderSugestoes(){const con=document.getElementById('sugestoesContent');if(!con||!CCID)return;const r=await api('sugestoes/listar.php'+qs({id_cliente:CCID}),'GET',null,true);con.innerHTML=`<div class="feedbackForm"><label>Sugestão</label><textarea id="sugTexto" placeholder="Escreva sua sugestão..."></textarea><label>Anexos</label><input id="sugAnexos" type="file" multiple accept="image/*,video/*,.pdf,.doc,.docx,.zip"><button class="btn ac" onclick="saveSugestao()">Enviar sugestão</button></div>${(r.sugestoes||[]).map(s=>`<div class="fbItem"><strong>${fdt(s.criado_em)}</strong><div>${esc(s.texto)}</div><div>${(s.anexos||[]).map(a=>`<a href="${imgUrl(a.arquivo)}" target="_blank">📎 ${esc(a.nome)}</a>`).join(' ')}</div></div>`).join('')||'<div class="empty">Nenhuma sugestão enviada.</div>'}`;}
async function saveSugestao(){const txt=document.getElementById('sugTexto').value.trim();if(!txt){toast('Escreva uma sugestão.','warn');return;}const fdta=new FormData();fdta.append('id_cliente',CCID);fdta.append('texto',txt);[...document.getElementById('sugAnexos').files].forEach(f=>fdta.append('anexos[]',f));const r=await persist('sugestoes/salvar.php','POST',fdta);if(r.sucesso){toast('Sugestão enviada!');renderSugestoes();}}

// ── CONTRACTS ─────────────────────────────────────────────────────────
function renderPContracts() {
  if (!CCID) return;
  const cc = contracts.filter(c => c.cid === CCID).sort((a, b) => b.date.localeCompare(a.date));
  const con = document.getElementById('pCtContent'); if (!con) return;
  let h = '';
  if (!cc.length) h += '<div class="empty"><div class="empty-ico">📄</div>Nenhum documento.</div>';
  else cc.forEach(c => { h += `<div class="ctItem"><div class="ctIco">📄</div><div style="flex:1;"><div class="ctName">${esc(c.name)}</div><div class="ctDate">${fd(c.date)}</div></div><a href="${c.data}" download="${c.name}" style="padding:5px 11px;background:rgba(24,168,154,.08);border:1.5px solid rgba(24,168,154,.25);border-radius:7px;color:#18A89A;font-size:12px;font-weight:600;text-decoration:none;">⬇ Baixar</a></div>`; });
  con.innerHTML = h;
}

// ── REPORTS ───────────────────────────────────────────────────────────
async function loadReports(filters) {
  const r = await api('relatorios/listar.php' + qs(filters || {}));
  return r.sucesso ? (r.relatorios || []) : [];
}
let pendRptFile = null, editRid = null;
async function openRptModal() {
  fillSelects(); editRid = null; pendRptFile = null;
  document.getElementById('rFname').textContent = '';
  document.getElementById('rCli').value = ''; document.getElementById('rType').value = 'social';
  document.getElementById('rMonth').value = curMonth();
  await renderRptList();
  document.getElementById('moRpt').classList.add('open');
}
async function renderRptList() {
  let box = document.getElementById('rptListBox');
  if (!box) {
    box = document.createElement('div'); box.id = 'rptListBox'; box.style.cssText = 'max-height:220px;overflow-y:auto;margin-bottom:14px;border-bottom:1px solid var(--b);padding-bottom:10px;';
    document.querySelector('#moRpt .md').insertBefore(box, document.querySelector('#moRpt .fd'));
  }
  const list = await loadReports({});
  box.innerHTML = !list.length ? '<div style="color:var(--ml);font-size:12px;">Nenhum relatório cadastrado.</div>' : list.map(r => {
    const c = clients.find(x => x.id === r.cid);
    const [y, m] = (r.month || '').split('-'); const ml = y ? new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'short', year: 'numeric' }) : '';
    return `<div style="display:flex;align-items:center;gap:8px;padding:6px 0;font-size:12px;border-bottom:1px solid var(--b);"><span style="flex:1;">${r.type === 'social' ? '📱' : '📈'} ${c ? esc(c.name) : '—'} · ${ml}</span><a href="${imgUrl(r.file)}" target="_blank" style="color:#18A89A;">Ver</a><button class="btn" style="padding:2px 8px;" onclick="editRpt('${r.id}')">Editar</button><button class="btn dn" style="padding:2px 8px;" onclick="delRpt('${r.id}')">Excluir</button></div>`;
  }).join('');
}
async function editRpt(id) {
  const list = await loadReports({}); const r = list.find(x => x.id === id); if (!r) return;
  editRid = id; pendRptFile = null;
  document.getElementById('rCli').value = r.cid; document.getElementById('rType').value = r.type;
  document.getElementById('rMonth').value = r.month; document.getElementById('rFname').textContent = r.name || '';
}
async function delRpt(id) {
  if (!confirm('Excluir este relatório?')) return;
  const r = await api('relatorios/excluir.php', 'POST', { id_relatorio: id });
  if (!r.sucesso) return;
  toast('Relatório excluído.'); renderRptList(); if (CCID) renderPRpts();
}
function handleRptFile(e) { const f = e.target.files[0]; if (!f) return; pendRptFile = f; document.getElementById('rFname').textContent = f.name; }
async function saveRpt() {
  const cid = document.getElementById('rCli').value, type = document.getElementById('rType').value, month = document.getElementById('rMonth').value;
  if (!cid || !month) { toast('Preencha todos os campos.', 'warn'); return; }
  if (!editRid && !pendRptFile) { toast('Selecione um arquivo.', 'warn'); return; }
  const fdata = new FormData();
  fdata.append('id_cliente', cid); fdata.append('tipo', type); fdata.append('mes', month);
  if (editRid) fdata.append('id_relatorio', editRid);
  if (pendRptFile) fdata.append('arquivo', pendRptFile);
  const r = await persist('relatorios/salvar.php', 'POST', fdata);
  if (!r.sucesso) return;
  toast('Relatório salvo!');
  editRid = null; pendRptFile = null; document.getElementById('rFname').textContent = '';
  closeMo('moRpt'); renderRptList(); renderRptTab(); if (CCID) renderPRpts();
}
async function renderRptTab() {
  const con = document.getElementById('rptTeamContent'); if (!con) return;
  const cid = document.getElementById('rptCli')?.value || '';
  const list = await loadReports({ id_cliente: cid || undefined });
  if (!list.length) { con.innerHTML = '<div class="empty"><div class="empty-ico">📊</div>Nenhum relatório.</div>'; return; }
  con.innerHTML = list.sort((a, b) => b.month.localeCompare(a.month)).map(r => {
    const c = clients.find(x => x.id === r.cid);
    const [y, m] = r.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' });
    const url = imgUrl(r.file);
    return `<div class="ritem"><div class="rico">${r.type === 'social' ? '📱' : '📈'}</div><div class="rinfo"><div class="rname">${c ? esc(c.name) : '—'} · ${r.type === 'social' ? 'Social Media' : 'Tráfego Pago'} — ${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="rmeta">${esc(r.name || '')}</div></div><a class="rdl" href="${url}" target="_blank">👁 Ver</a><button class="btn" onclick="openRptModal();setTimeout(()=>editRpt('${r.id}'),300)">Editar</button><button class="btn dn" onclick="delRpt('${r.id}');renderRptTab()">Excluir</button></div>`;
  }).join('');
}
async function renderPRpts() {
  if (!CCID) return; const cr = (await loadReports({ id_cliente: CCID })).sort((a, b) => b.month.localeCompare(a.month));
  const con = document.getElementById('pRptContent'); if (!con) return;
  if (!cr.length) { con.innerHTML = '<div class="empty"><div class="empty-ico">📊</div>Nenhum relatório.</div>'; return; }
  con.innerHTML = cr.map(r => {
    const [y, m] = r.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' });
    const url = imgUrl(r.file); const isPdf = /\.pdf$/i.test(r.file || '');
    return `<div class="ritem" style="cursor:pointer;" onclick="${isPdf ? `openLightbox('${url}',false,true)` : `window.open('${url}','_blank')`}"><div class="rico">${r.type === 'social' ? '📱' : '📈'}</div><div class="rinfo"><div class="rname">${r.type === 'social' ? 'Social Media' : 'Tráfego Pago'} — ${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="rmeta">${esc(r.name || '')}</div></div><a class="rdl" href="${url}" download="${esc(r.name || '')}" onclick="event.stopPropagation()">⬇ Baixar</a></div>`;
  }).join('');
}

// ── INVOICES ──────────────────────────────────────────────────────────
function openInvModal() { fillSelects(); document.getElementById('moInv').classList.add('open'); }
async function saveInv() {
  const cid = document.getElementById('iCli').value, month = document.getElementById('iMonth').value, val = document.getElementById('iVal').value, due = document.getElementById('iDue').value;
  if (!cid || !month || !val || !due) { toast('Preencha todos os campos.', 'warn'); return; }
  const r = await persist('faturas/salvar.php', 'POST', { id_cliente: cid, mes: month, valor: parseFloat(val), vencimento: due, status: document.getElementById('iStatus').value });
  if (!r.sucesso) return;
  closeMo('moInv'); renderFaturas(); toast('Fatura salva!');
}
async function renderFaturas() {
  const con = document.getElementById('fatContent'); if (!con) return;
  const r = await api('faturas/listar.php');
  invoices = r.sucesso ? (r.faturas || []) : [];
  if (!invoices.length) { con.innerHTML = '<div class="empty"><div class="empty-ico">💰</div>Nenhuma fatura.</div>'; return; }
  const sorted = [...invoices].sort((a, b) => (b.month || '').localeCompare(a.month || ''));
  con.innerHTML = sorted.map(inv => {
    const c = clients.find(x => x.id === inv.cid);
    const [y, m] = inv.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' });
    const paid = inv.status === 'pago';
    return `<div class="invitem ${paid ? 'pago' : ''}"><div class="invico">${paid ? '✅' : '💳'}</div><div class="invinfo"><div class="invref">${c ? esc(c.name) : '—'} · ${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="invmeta">Vence: ${fd(inv.due)} · ${paid ? 'Pago' : 'Pendente'}</div></div><div class="invval" style="color:${paid ? '#16a34a' : 'var(--tx)'};">R$&nbsp;${Number(inv.val).toLocaleString('pt-BR', { minimumFractionDigits: 2 })}</div><button class="btn ${paid ? '' : 'ac'}" style="flex-shrink:0;" onclick="toggleInvStatus('${inv.id}')">${paid ? '↩ Pendente' : '✅ Pago'}</button><button class="btn dn" style="flex-shrink:0;" onclick="delInv('${inv.id}')">Excluir</button></div>`;
  }).join('');
}
async function toggleInvStatus(id) {
  const inv = invoices.find(x => x.id === id); if (!inv) return;
  const novoStatus = inv.status === 'pago' ? 'pendente' : 'pago';
  const r = await persist('faturas/status.php', 'POST', { id_fatura: id, status: novoStatus });
  if (!r.sucesso) return;
  inv.status = novoStatus; renderFaturas(); if (CCID) renderPFin(); toast('Fatura marcada como ' + (novoStatus === 'pago' ? 'paga' : 'pendente') + '.');
}
async function delInv(id) {
  if (!confirm('Excluir esta fatura?')) return;
  const r = await api('faturas/excluir.php', 'POST', { id_fatura: id });
  if (!r.sucesso) return;
  renderFaturas(); toast('Fatura excluída.');
}
async function renderPFin() {
  if (!CCID) return;
  const r = await api('faturas/listar.php' + qs({ id_cliente: CCID }));
  const ci = (r.sucesso ? (r.faturas || []) : []).sort((a, b) => b.month.localeCompare(a.month));
  const con = document.getElementById('pFinContent'); if (!con) return;
  const today = new Date(); today.setHours(0, 0, 0, 0);
  if (!ci.length) { con.innerHTML = '<div class="empty"><div class="empty-ico">💰</div>Nenhuma fatura.</div>'; return; }
  con.innerHTML = ci.map(inv => {
    const due = new Date(inv.due + 'T12:00:00'), diff = Math.ceil((due - today) / 864e5);
    let cc = '', alertH = '';
    if (inv.status === 'pago') cc = 'pago'; else if (diff < 0) { cc = 'venc'; alertH = `<div class="invalert venc">⚠️ Vencida há ${Math.abs(diff)} dia(s)</div>`; } else if (diff <= 5) { cc = 'prox'; alertH = `<div class="invalert prox">⏰ Vence em ${diff} dia(s)</div>`; }
    const [y, m] = inv.month.split('-'); const ml = new Date(y, m - 1, 1).toLocaleString('pt-BR', { month: 'long', year: 'numeric' });
    const ico = inv.status === 'pago' ? '✅' : '💳'; const vc = inv.status === 'pago' ? '#16a34a' : diff < 0 ? '#dc2626' : diff <= 5 ? '#d97706' : '#111';
    return `<div class="invitem ${cc}"><div class="invico">${ico}</div><div class="invinfo"><div class="invref">${ml.charAt(0).toUpperCase() + ml.slice(1)}</div><div class="invmeta">Vence: ${fd(inv.due)} · ${inv.status === 'pago' ? 'Pago' : 'Pendente'}</div>${alertH}</div><div class="invval" style="color:${vc};">R$&nbsp;${Number(inv.val).toLocaleString('pt-BR', { minimumFractionDigits: 2 })}</div></div>`;
  }).join('');
}

// ── NOTIFICATIONS ─────────────────────────────────────────────────────
async function renderNotifs() {
  await loadNotifs();
  const unread = notifs.filter(n => !n.read).length;
  document.getElementById('nDot').style.display = unread ? 'block' : 'none';
  document.getElementById('nCnt').textContent = unread || '';
  const cm = document.getElementById('nCntMob'); if (cm) cm.textContent = unread ? String(unread) : '';
  document.getElementById('nList').innerHTML = !notifs.length ? '<div class="nItem" style="color:var(--ml);">Sem notificações.</div>' : notifs.map(n => `<div class="nItem ${n.read ? '' : 'unread'}" onclick="clickNotif('${n.id}','${n.pid || ''}')"><div class="nTxt">${esc(n.txt)}</div><div class="nTime">${fdt(n.time)}</div></div>`).join('');
}
async function toggleNotif() {
  const p = document.getElementById('nPanel'); p.classList.toggle('open');
  if (p.classList.contains('open')) {
    const unreadIds = notifs.filter(n => !n.read).map(n => n.id);
    if (unreadIds.length) { await api('notificacoes/marcar_lidas.php', 'POST', { ids: unreadIds }); notifs.forEach(n => n.read = true); renderNotifs(); }
  }
}
function clickNotif(nid, pid) { document.getElementById('nPanel').classList.remove('open'); if (pid) { goTab('kanban'); openPostEdit(pid); } }
document.addEventListener('click', e => { const p = document.getElementById('nPanel'), b = document.getElementById('nToggle'); if (p && !p.contains(e.target) && b && !b.contains(e.target)) p.classList.remove('open'); });

// ── INIT ──────────────────────────────────────────────────────────────
async function initApp() {
  document.getElementById('pStatus')?.addEventListener('change', toggleMediaContent);
  try {
    const a = await checkApprovalRoute();
    const c = checkClientRoute();

    if (a) return;
    if (c) return;

    await restoreSession();
  } catch (e) {
    console.error("Erro na inicialização:", e);
  }
}

if (document.readyState === 'loading') {
  document.addEventListener('DOMContentLoaded', initApp);
} else {
  initApp();
}
