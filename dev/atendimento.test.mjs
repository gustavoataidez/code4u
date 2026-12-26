import assert from 'node:assert/strict';
const base = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || '8084') + '/api/';
async function login(usuario) {
  const r = await fetch(base + 'auth/login.php', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ usuario, senha: 'dev-only-login' }),
  });
  assert.equal(r.status, 200);
  return r.headers.getSetCookie().at(-1).split(';')[0];
}
const portal = await login('cliente-a');
const staff = await login('master-funcionario');
const other = await login('empresa-admin');
async function request(path, cookie, body, status = 200) {
  const response = await fetch(base + path, {
    method: body ? 'POST' : 'GET', headers: { cookie }, body,
  });
  assert.equal(response.status, status, path);
  return response.json();
}
async function send(cookie, fields, status = 200, attachment = false) {
  const form = new FormData();
  for (const [key, value] of Object.entries(fields)) form.set(key, value);
  if (attachment) form.set('anexo', new Blob(['Anexo sintético']), 'teste.txt');
  return request('atendimento/salvar.php', cookie, form, status);
}
const { id_ticket } = await send(portal, { tipo: 'demanda', texto: 'Dúvida de teste', id_cliente: 21 }, 200, true);
const path = 'atendimento/listar.php?id_ticket=' + id_ticket;
await request(path, other, null, 403);
await send(other, { id_ticket, texto: 'Outra empresa' }, 403);
await send(portal, { id_ticket, status: 'resolvido' }, 403);
const inbox = await request(path, staff);
assert.equal(Number(inbox.tickets[0].id_cliente), 11);
const file = inbox.mensagens[0].anexo;
const url = base + 'arquivos/entregar.php?arquivo=' + file;
assert.equal((await fetch(url, { headers: { cookie: other } })).status, 404);
assert.equal(await (await fetch(url, { headers: { cookie: staff } })).text(), 'Anexo sintético');
const notifications = await request('notificacoes/listar.php', staff);
assert.ok(notifications.notificacoes.some(n => n.ticket === id_ticket));
await send(staff, { id_ticket, texto: 'Resposta da equipe' });
await send(staff, { id_ticket, status: 'resolvido', escopo: 'fora' });
const thread = await request(path, portal);
assert.equal(thread.mensagens.length, 2);
assert.equal(thread.tickets[0].escopo, 'fora');
await send(portal, { id_ticket, texto: 'Conversa fechada' }, 409);
const survey = (id_relatorio, nota, status = 200) => request('relatorios/satisfacao.php', portal,
  JSON.stringify({ id_relatorio, nota }), status);
await survey(2, 5, 403);
await survey(1, 11, 400);
await survey(1, 0);
assert.equal((await request('relatorios/listar.php', portal)).relatorios[0].nota, 0);
await survey(1, 10);
assert.equal((await request('relatorios/listar.php', portal)).relatorios[0].nota, 10);
console.log('Conversas, anexos, notificações, escopo e avaliação de 0 a 10 verificados.');
