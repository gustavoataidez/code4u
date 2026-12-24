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
  const p = (perfil || '').toUpperCase();
  if (p === 'ADMIN_MASTER' || p === 'MASTER_ADMIN' || p === 'ADM' || p === 'ADMIN' || p === 'EMPRESA_ADMIN') return 'admin';
  if (p === 'SOCIALMEDIA') return 'content';
  if (p === 'DESIGNER') return 'designer';
  return 'content';
}
function roleFromUser(usuario) {
  const saasRole = (usuario?.saas_role || usuario?._saas_role || '').toUpperCase();
  if (saasRole === 'MASTER_ADMIN' || saasRole === 'EMPRESA_ADMIN') return 'admin';
  if (saasRole === 'MASTER_FUNCIONARIO' || saasRole === 'EMPRESA_FUNCIONARIO') {
    return (usuario?.perfil || '').toUpperCase() === 'DESIGNER' ? 'designer' : 'content';
  }
  return roleFromPerfil(usuario?.perfil || '');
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
