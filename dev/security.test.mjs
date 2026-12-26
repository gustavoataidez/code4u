import assert from 'node:assert/strict';
const base = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || '8084') + '/api/';

async function post(path, data, cookie, expected = 200) {
    const response = await fetch(base + path, {
        method: 'POST', headers: { 'Content-Type': 'application/json', ...(cookie ? { cookie } : {}) },
        body: JSON.stringify(data),
    });
    const result = await response.json();
    assert.equal(response.status, expected, path + ' ' + (result.erro || ''));
    assert.equal(result.sucesso, expected === 200);
    return { result, cookie: response.headers.getSetCookie().at(-1)?.split(';')[0] };
}
const login = (usuario, senha, expected) => post('auth/login.php', { usuario, senha }, null, expected);
const admin = await login('master-admin', 'dev-only-login');
assert.ok(!JSON.stringify(admin.result).includes('senha'));
await login('master-admin', 'errada', 401);
await login('master-admin', 'dev-only-login');
const portal = await login('cliente-a', 'dev-only-login');
const issue = (finalidade, data, cookie, expected) => post('auth/link.php', { finalidade, ...data }, cookie, expected);
const consume = (finalidade, token, senha, expected) => post('auth/login.php', { finalidade, token, senha }, null, expected);
await consume('reset', 'a'.repeat(64), 'dev-new-password', 401);
await issue('reset', { id_usuario: 1 }, portal.cookie, 403);
await issue('reset', { id_usuario: 3 }, admin.cookie, 404);
const { result: staff } = await post('permissoes/usuarios.php', {
    acao: 'criar', usuario: 'dev-invite', nome: 'Convite sintético', id_perfil: 3, convite: true,
}, admin.cookie);
const { result: invite } = await issue('convite', { id_usuario: staff.id_usuario }, admin.cookie);
await consume('magico', invite.token, '', 401);
const firstSession = await consume('convite', invite.token, 'dev-new-password');
await consume('convite', invite.token, 'dev-new-password', 401);
await login('dev-invite', 'dev-new-password');
const { result: magic } = await issue('magico', { id_usuario: 1 }, firstSession.cookie);
const magicSession = await consume('magico', magic.token, '');
assert.equal(magicSession.result.usuario.id_usuario, staff.id_usuario);
await consume('magico', magic.token, '', 401);
const { result: reset } = await issue('reset', { id_usuario: staff.id_usuario }, admin.cookie);
await consume('reset', reset.token, 'dev-replaced-password');
await login('dev-invite', 'dev-new-password', 401);
await login('dev-invite', 'dev-replaced-password');
const check = await fetch(base + 'auth/me.php', { headers: { cookie: firstSession.cookie } });
assert.equal((await check.json()).logado, false);
console.log('Convite, redefinição, revogação de sessão e link mágico verificados.');
const link = (acao, data, cookie, expected) => post('posts/link.php', { acao, ...data }, cookie, expected);
await link('gerar', { id_post: 31 }, null, 401);
await link('gerar', { id_post: 31 }, portal.cookie, 403);
await link('gerar', { id_post: 32 }, admin.cookie, 403);
await link('gerar', { id_post: 33 }, admin.cookie, 404);
await link('consultar', { token: '31' }, null, 404);
await link('consultar', { token: 'b'.repeat(64) }, null, 404);
const zip = query => fetch(base + 'arquivos/zip.php?' + query, { headers: { cookie: portal.cookie } });
assert.equal((await zip('id_post=32')).status, 403);
assert.equal((await zip('id_cliente=21&mes=2026-01')).status, 403);
assert.equal((await zip('id_cliente=11&mes=2026-13')).status, 400);
for (const query of ['id_post=31', 'id_cliente=11&mes=2026-01']) {
    const response = await zip(query);
    assert.equal(response.status, 200);
    assert.equal(response.headers.get('content-type'), 'application/zip');
    const data = Buffer.from(await response.arrayBuffer());
    assert.equal(data.readUInt32LE(), 0x04034b50);
    assert.ok(data.includes('DEV approval media'));
    assert.ok(data.includes('DEV synthetic card 2'));
    assert.ok(!data.includes('DEV synthetic media for B'));
}
console.log('ZIP por post e por mês verificados.');

const first = await link('gerar', { id_post: 31 }, admin.cookie);
const { result: { token } } = await link('gerar', { id_post: 31 }, admin.cookie);
assert.match(token, /^[a-f0-9]{64}$/);
await link('consultar', { token: first.result.token }, null, 404);
const preview = await link('consultar', { token, id_post: 32, id_empresa: 2 });
assert.equal(preview.result.post.cap, 'Legenda sintética');
assert.ok(!JSON.stringify(preview.result).includes('Nota privada'));
const media = name => fetch(base + 'arquivos/entregar.php?arquivo=' + name, { headers: { 'X-Approval-Token': token } });
assert.equal((await media('media-b.txt')).status, 404);
assert.equal(await (await media('approval.txt')).text(), 'DEV approval media\n');
const actions = await Promise.all(['aprovar', 'alterar'].map(acao => fetch(base + 'posts/link.php', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ acao, token, id_post: 32, id_empresa: 2, comentario: 'Resposta sintética' }),
})));
assert.deepEqual(actions.map(r => r.status).sort(), [200, 404]);
await link('consultar', { token }, null, 404);
assert.equal((await media('approval.txt')).status, 404);
console.log('Login, geração, autorização de mídia, isolamento e uso único verificados.');
