import assert from 'node:assert/strict';

const base = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || '8084') + '/api';
const accounts = [
    ['master-admin', 'MASTER_ADMIN', [11, 12], 21],
    ['master-funcionario', 'MASTER_FUNCIONARIO', [11], 21],
    ['empresa-admin', 'EMPRESA_ADMIN', [21], 11],
    ['empresa-funcionario', 'EMPRESA_FUNCIONARIO', [21], 11],
    ['cliente-a', 'CLIENTE', [11], 12],
];

function login(usuario) {
    return fetch(base + '/auth/login.php', {
        method: 'POST',
        headers: { 'Content-Type': 'application/json' },
        body: JSON.stringify({ usuario, senha: 'dev-only-login' }),
    });
}

function sessionCookie(response) {
    const cookies = response.headers.getSetCookie?.()
        ?? response.headers.get('set-cookie')?.split(/, (?=[^;,]+=)/)
        ?? [];
    return cookies.at(-1)?.split(';')[0];
}

for (const [account, role, allowed, denied] of accounts) {
    const response = await login(account);
    assert.equal(response.status, 200, account);
    const session = sessionCookie(response);
    assert.ok(session, account);
    const headers = { cookie: session };
    const me = await fetch(base + '/auth/me.php', { headers });
    assert.equal((await me.json()).usuario._saas_role, role, account);
    const list = await fetch(base + '/clientes/listar.php?id_empresa=2', { headers });
    assert.equal(list.status, 200, account);
    assert.deepEqual((await list.json()).clientes.map(row => row.id), allowed.map(id => 'c' + id), account);
    for (const id of allowed) {
        const detail = await fetch(base + '/clientes/detalhe.php?id_cliente=' + id, { headers });
        assert.equal(detail.status, 200, account);
        assert.equal((await detail.json()).cliente.id, 'c' + id, account);
    }
    const blocked = await fetch(base + '/clientes/detalhe.php?id_cliente=' + denied, { headers });
    assert.equal(blocked.status, 403, account);
}
assert.equal((await login('suspenso')).status, 403);
console.log('Papéis, suspensão e leitura de clientes verificados.');

const anonymous = await fetch(base + '/posts/detalhe.php?id_post=11');
assert.equal(anonymous.status, 401);
const employee = await login('master-funcionario');
const cookie = sessionCookie(employee);
const deniedPost = await fetch(base + '/posts/detalhe.php?id_post=21', { headers: { cookie } });
assert.equal(deniedPost.status, 403);

async function notifications() {
    const result = await fetch(base + '/notificacoes/listar.php', { headers: { cookie } });
    assert.equal(result.status, 200);
    return (await result.json()).notificacoes;
}

assert.deepEqual((await notifications()).map(row => row.id).sort(), ['n1', 'n4']);
const mark = await fetch(base + '/notificacoes/marcar_lidas.php', {
    method: 'POST',
    headers: { cookie, 'Content-Type': 'application/json' },
    body: JSON.stringify({ ids: ['n1', 'n2', 'n3'], id_empresa: 2 }),
});
assert.equal(mark.status, 200);
const read = await notifications();
assert.equal(read.find(row => row.id === 'n1').read, true);
assert.equal(read.find(row => row.id === 'n4').read, false);

const otherEmployee = await login('empresa-funcionario');
assert.equal(otherEmployee.status, 200);
const otherCookie = sessionCookie(otherEmployee);
const media = file => base + '/arquivos/entregar.php?arquivo=' + encodeURIComponent(file);
const ownMedia = await fetch(media('media-a.txt'), { headers: { cookie } });
assert.equal(ownMedia.status, 200);
assert.match(ownMedia.headers.get('content-disposition'), /^attachment/);
assert.equal(await ownMedia.text(), 'DEV synthetic media for A\n');
const foreignMedia = await fetch(media('media-b.txt'), { headers: { cookie } });
assert.equal(foreignMedia.status, 404);
assert.equal((await fetch(media('media-b.txt'), { headers: { cookie: otherCookie } })).status, 200);
assert.equal((await fetch(base + '/src/img/media-b.txt', { headers: { cookie } })).status, 403);
assert.equal((await fetch(media('media-a.txt'))).status, 401);
assert.equal((await fetch(media('../helpers.php'), { headers: { cookie } })).status, 404);
const slice = await fetch(media('media-a.txt'), { headers: { cookie, Range: 'bytes=0-2' } });
assert.equal(slice.status, 206);
assert.equal(await slice.text(), 'DEV');

async function mutate(endpoint, body) {
    return fetch(base + '/posts/' + endpoint + '.php', {
        method: 'POST',
        headers: { cookie, 'Content-Type': 'application/json' },
        body: JSON.stringify(body),
    });
}
assert.equal((await mutate('ordenar', { posts: [11, 21] })).status, 403);
assert.equal((await mutate('ordenar', { posts: [11] })).status, 200);
assert.equal((await mutate('excluir', { id_post: 21 })).status, 403);
assert.equal((await mutate('excluir', { id_post: 11 })).status, 200);
assert.equal((await fetch(media('media-a.txt'), { headers: { cookie } })).status, 404);
assert.equal((await fetch(media('media-b.txt'), { headers: { cookie: otherCookie } })).status, 200);
assert.equal((await fetch(base + '/src/img/media-a.txt', { headers: { cookie } })).status, 403);
console.log('Notificações, ordenação, exclusão e entrega de mídia verificadas.');
