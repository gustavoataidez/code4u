// ── CONFIG API ───────────────────────────────────────────────────────
// Mantém API e arquivos no mesmo host da aplicação; evita que o ambiente de
// desenvolvimento busque mídias em outra instalação.
const API_BASE = new URL('api/', location.href).href;
const IMG_BASE = new URL('api/arquivos/entregar.php', location.href).href;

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
  return IMG_BASE + '?arquivo=' + encodeURIComponent(name).replace(/'/g, '%27');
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
