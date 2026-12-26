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
  const token = new URLSearchParams(location.hash.slice(1)).get('approve');
  if (!token && !new URLSearchParams(location.search).has('approve')) return false;
  document.getElementById('authScreen').style.display = 'none';
  document.getElementById('apub').style.display = 'block';
  const con = document.getElementById('apubContent');
  const r = token ? await api('posts/link.php', 'POST', { acao: 'consultar', token }, true) : {};
  const p = r.sucesso ? r.post : null;
  if (!p) { con.innerHTML = '<div class="apubCard"><div style="text-align:center;color:var(--ml);padding:20px;">Link inválido, expirado ou já utilizado. Solicite um novo link à equipe.</div></div>'; return true; }
  const cli = p.cliente || null; const nets = (p.nets || []).join(', ');
  const img = '<div id="apubMedia"></div>';
  con.innerHTML = `<div class="apubCard" id="apubMain">
    <div class="apubCli">${cli ? esc(cli.name) : ''}</div>
    <div class="apubInfo"><div class="apubII"><strong>${nets || '—'}</strong>Rede</div><div class="apubII"><strong>${fd(p.date)}</strong>Data</div><div class="apubII"><strong>${esc(p.time || '')}</strong>Hora</div></div>
    <hr class="apubDiv">${img}<div style="font-size:11px;font-weight:700;text-transform:uppercase;color:var(--ml);margin-bottom:6px;">Texto</div>
    <div class="apubCap">${esc(p.cap)}</div><hr class="apubDiv">
    <div style="font-size:13px;font-weight:600;margin-bottom:9px;">Seu nome e comentário:</div>
    <input class="apubNI" id="apName" type="text" placeholder="Seu nome">
    <textarea class="apubCA" id="apCm" placeholder="Comentários..."></textarea>
    <button class="bApubOK" onclick="submitApub('aprovar')">✅ Aprovar</button>
    <button class="bApubAlt" onclick="submitApub('alterar')">✏️ Solicitar alteração</button>
  </div>`;
  const container = document.getElementById('apubMedia');
  for (const media of p.media) {
    const card = document.createElement('div');
    container.appendChild(card);
    const text = document.createElement('p');
    text.textContent = [media.caption, media.content].filter(Boolean).join(' ');
    card.appendChild(text);
    try {
      const res = await fetch(IMG_BASE + '?arquivo=' + encodeURIComponent(media.data), {
        headers: { 'X-Approval-Token': token }, credentials: 'omit', cache: 'no-store',
      });
      const mime = res.headers.get('content-type') || '';
      if (!res.ok || !/^(image|video)\//.test(mime)) throw new Error();
      const element = document.createElement(mime.startsWith('video/') ? 'video' : 'img');
      element.className = 'apubImg';
      element.controls = true;
      element.src = URL.createObjectURL(await res.blob());
      card.prepend(element);
    } catch {
      card.prepend('Mídia indisponível.');
    }
  }
  return true;
}
async function submitApub(acao) {
  const token = new URLSearchParams(location.hash.slice(1)).get('approve');
  const status = acao === 'aprovar' ? 'aprovado' : 'alteracao';
  const name = document.getElementById('apName').value.trim() || 'Cliente';
  const cm = document.getElementById('apCm').value.trim();
  const r = await api('posts/link.php', 'POST', { acao, token, nome: name, comentario: cm });
  if (!r.sucesso) return;
  document.getElementById('apubMain').innerHTML = `<div class="sucMsg"><div class="ico">${status === 'aprovado' ? '🎉' : '✏️'}</div><h2>${status === 'aprovado' ? 'Post aprovado!' : 'Alteração solicitada!'}</h2><p>${status === 'aprovado' ? 'Obrigado! A equipe Code4U foi notificada.' : 'Em breve você receberá o conteúdo revisado.'}</p></div>`;
}
async function solicitarAcesso(finalidade) {
  const email = prompt('Informe o e-mail cadastrado para acesso.');
  if (!email) return;
  const response = await api('auth/solicitar.php','POST',{ email, finalidade },true);
  document.getElementById('aErr').textContent = response.sucesso
    ? 'Se o e-mail estiver cadastrado, você receberá um link de uso único.'
    : response.erro || 'Solicite um link ao administrador.';
}
async function copiarAcesso(finalidade, alvo) {
  const r = await api('auth/link.php', 'POST', { finalidade, ...alvo });
  if (!r.sucesso) return;
  const url = new URL(location.pathname, location.origin);
  url.hash = new URLSearchParams({ acesso: r.token, finalidade }).toString();
  try {
    await navigator.clipboard.writeText(url.href);
    toast('Link copiado. Uso único, válido por ' + r.minutos + ' minutos.');
  } catch {
    prompt('Copie o link de uso único', url.href);
  }
}
function checkAccessRoute() {
  const query = new URLSearchParams(location.hash.slice(1));
  if (!query.has('acesso')) return false;
  const finalidade = query.get('finalidade');
  const magic = finalidade === 'magico';
  document.getElementById('authTeam').style.display = 'none';
  const pass = document.getElementById('aPass');
  pass.previousElementSibling.textContent = 'Nova senha';
  pass.autocomplete = 'new-password';
  pass.style.display = pass.previousElementSibling.style.display = magic ? 'none' : '';
  document.getElementById('loginAction').textContent = magic ? 'Entrar com link' : 'Criar senha e entrar';
  document.getElementById('loginHelp').textContent = 'Este link só pode ser usado uma vez.';
  return true;
}
async function doLogin() {
  const errEl = document.getElementById('aErr'); errEl.textContent = '';
  const u = document.getElementById('aUser').value.trim();
  const pass = document.getElementById('aPass').value;
  const query = new URLSearchParams(location.hash.slice(1));
  const token = query.get('acesso');
  if (!u && !token) { errEl.textContent = 'Digite o usuário.'; return; }
  const payload = token ? { token, finalidade: query.get('finalidade'), senha: pass } : { usuario: u, senha: pass };
  const r = await api('auth/login.php', 'POST', payload);
  if (!r.sucesso) { errEl.textContent = r.erro || 'Usuário ou senha incorretos.'; return; }
  if (r.usuario) {
    if (token) history.replaceState(null, '', location.pathname);
    document.getElementById('aPass').value = '';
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
  if (c) clients = [c];
  localizePortal();
  setupPush().catch(() => { document.getElementById('portalPush').hidden = true; });
  saveSession();
  fillMonths();
  const aba = new URLSearchParams(location.search).get('aba');
  goPTab(PTABS.includes(aba) ? aba : 'home');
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
  document.getElementById('nt-avisos').style.display = isA ? '' : 'none';
  document.getElementById('mobAvisos').style.display = isA ? '' : 'none';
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
  localizePortal();
  document.getElementById('portalPush').hidden = true;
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
