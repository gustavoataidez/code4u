import assert from 'node:assert/strict';
const base = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || '8084') + '/api/';
async function session(usuario) {
  const r = await fetch(base + 'auth/login.php', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ usuario, senha: 'dev-only-login' }),
  });
  assert.equal(r.status, 200);
  return r.headers.getSetCookie().at(-1).split(';')[0];
}
const admin = await session('master-admin');
const portal = await session('cliente-a');
const status = (cookie, id_fatura, status) => fetch(base + 'faturas/status.php', {
  method: 'POST', headers: { cookie, 'Content-Type': 'application/json' },
  body: JSON.stringify({ id_fatura, status, id_empresa: 2 }),
});
const list = async cookie => (await (await fetch(base + 'faturas/listar.php', { headers: { cookie } })).json()).faturas;
assert.equal((await status(portal, 1, 'pago')).status, 403);
assert.equal((await status(admin, 2, 'pago')).status, 403);
assert.equal((await status(admin, 1, 'invalido')).status, 400);
const paid = await Promise.all([status(admin, 1, 'pago'), status(admin, 1, 'pago')]);
assert.deepEqual(paid.map(r => r.status), [200, 200]);
const invoices = await list(admin);
assert.equal(invoices.length, 1);
assert.equal(invoices[0].historico.length, 1);
assert.equal(invoices[0].historico[0].ator, 1);
assert.equal((await list(portal))[0].historico[0].ator, undefined);
assert.equal((await status(admin, 1, 'pendente')).status, 200);
assert.deepEqual((await list(admin))[0].historico.map(e => e.status), ['pendente', 'pago']);
assert.equal((await list(await session('empresa-admin')))[0].historico.length, 0);
console.log('Baixa manual, concorrência, reabertura e isolamento financeiro verificados.');
