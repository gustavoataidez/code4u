import assert from 'node:assert/strict';
const base = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || 8084) + '/api/';
async function call(path, body, cookie, expected = 200) {
  const res = await fetch(base + path, {
    method: body ? 'POST' : 'GET', headers: { 'Content-Type':'application/json', ...(cookie ? {cookie} : {}) },
    body: body ? JSON.stringify(body) : undefined,
  });
  assert.equal(res.status, expected, path);
  return { data: await res.json(), cookie: res.headers.getSetCookie().at(-1)?.split(';')[0] };
}
async function login(usuario) {
  return (await call('auth/login.php',{ usuario, senha:'dev-only-login' })).cookie;
}
const admin = await login('master-admin');
const portal = await login('cliente-a');
const other = await login('empresa-admin');
const config = 'notificacoes/configurar.php';
await call(config,{ id_cliente:11, email:'a@example.test' },portal,403);
await call(config,{ id_cliente:11, email:'a@example.test' },other,403);
await call(config,{ id_cliente:11, email:'a@example.test', whatsapp:'+15550101111' },admin);
await call(config,{ evento:'aprovacao', horas:[-1] },admin,400);
await call(config,{ evento:'aprovacao', horas:[24,48] },admin);
await call('posts/status.php',{id_post:31,status:'alteracao'},admin);
await call('posts/status.php',{id_post:31,status:'aprovacao'},admin);
await call('posts/status.php',{id_post:31,status:'aprovacao'},admin);
await call('notificacoes/agenda.php',{evento:'reuniao',id_cliente:11,data:'2099-01-01T15:00'},admin);
await call('notificacoes/agenda.php',{evento:'briefing',id_cliente:11},admin);
const alerts = (await call('notificacoes/portal.php',null,portal)).data.avisos;
assert.deepEqual(alerts.map(a=>a.evento).sort(),['ajuste','briefing','reuniao']);
await call('notificacoes/agenda.php',{evento:'reuniao',id_cliente:11,acao:'encerrar'},admin);
await call('relatorios/abrir.php',{id_relatorio:2},portal,403);
await call('relatorios/abrir.php',{id_relatorio:1},portal);
assert.equal((await call('relatorios/listar.php',null,portal)).data.relatorios[0].aberto,true);
console.log('Contatos, regras, eventos, cancelamento e leitura verificados.');
