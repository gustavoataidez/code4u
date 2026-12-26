import assert from 'node:assert/strict';
const base = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || '8084') + '/api/';
async function login(usuario) {
  const response = await fetch(base + 'auth/login.php', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ usuario, senha: 'dev-only-login' }),
  });
  assert.equal(response.status, 200);
  return response.headers.getSetCookie().at(-1).split(';')[0];
}
const admin = await login('master-admin');
const portal = await login('cliente-a');
const other = await login('empresa-admin');
async function call(path, cookie, data, expected = 200) {
  const response = await fetch(base + path, {
    method: data ? 'POST' : 'GET',
    headers: { cookie, ...(data instanceof FormData ? {} : { 'Content-Type': 'application/json' }) },
    body: data instanceof FormData ? data : JSON.stringify(data),
  });
  assert.equal(response.status, expected, path);
  return response.json();
}
const model = 'onboarding/configurar.php';
const list = 'onboarding/listar.php?id_cliente=11';
const task = 'onboarding/tarefa.php';
const models = await call(model, admin);
assert.equal(Object.keys(models.modelos).length, 6);
await call(model, portal, { servico: 'Site', itens: ['Item'] }, 403);
await call(model, admin, { servico: 'Site', itens: ['Preencher briefing', 'Novo item', 'Novo item'] });
assert.notDeepEqual((await call(model, other)).modelos.Site, (await call(model, admin)).modelos.Site);
const form = new FormData();
form.set('id_cliente', '11');
form.set('nome', 'Cliente sintético A');
form.set('fuso_horario', 'Australia/Sydney');
form.set('idioma', 'en');
form.set('servicos', JSON.stringify(['Site', 'Social Media']));
await call('clientes/salvar.php', admin, form);
const customer = (await call('clientes/detalhe.php?id_cliente=11', portal)).cliente;
assert.equal(customer.fuso, 'Australia/Sydney');
assert.equal(customer.idioma, 'en');
assert.ok((await call('clientes/detalhe.php?id_cliente=11', admin)).cliente.ultimoAcesso);
assert.equal(customer.ultimoAcesso, null);
form.set('fuso_horario', 'Invalid/Zone');
await call('clientes/salvar.php', admin, form, 400);
form.set('fuso_horario', 'Australia/Sydney');
const data = await call(list, admin);
assert.equal(data.tarefas.filter(t => t.descricao === 'Preencher briefing').length, 1);
assert.equal(data.tarefas.filter(t => t.descricao === 'Novo item').length, 1);
const id_tarefa = data.tarefas[0].id_tarefa;
await call(task, portal, { id_tarefa, responsavel: 'equipe' }, 403);
await call(task, other, { id_tarefa, concluido: true }, 403);
await call(task, portal, { id_tarefa, concluido: true });
await call(task, admin, { id_tarefa, responsavel: 'equipe', prazo: '2026-12-31' });
await call('clientes/salvar.php', admin, form);
const updated = (await call(list, admin)).tarefas.find(t => t.id_tarefa === id_tarefa);
assert.equal(updated.concluido, 'S');
assert.equal(updated.prazo, '2026-12-31');
assert.ok(!(await call(list, portal)).tarefas.some(t => t.id_tarefa === id_tarefa));
await call(task, portal, { id_tarefa, concluido: false }, 409);
console.log('Modelos, deduplicação, prazos, histórico e escopo do onboarding verificados.');
