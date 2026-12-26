import assert from 'node:assert/strict';
const base = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || 8084) + '/api/';
const event = { id:'evt_test_1', event:'PAYMENT_CONFIRMED', payment:{
  id:'pay_dev_a', customer:'cus_dev_a', externalReference:'ref_dev_90',
  billingType:'PIX', value:120.50, dueDate:'2026-06-10', status:'CONFIRMED',
}};
const webhook = (body, token = 'dev-only-webhook-synthetic') => fetch(base+'financeiro/webhook.php',{
  method:'POST', headers:{'Content-Type':'application/json','asaas-access-token':token}, body:JSON.stringify(body),
});
async function login(usuario) {
  const r = await fetch(base+'auth/login.php',{method:'POST',headers:{'Content-Type':'application/json'},
    body:JSON.stringify({usuario,senha:'dev-only-login'})});
  assert.equal(r.status,200);
  return r.headers.getSetCookie().at(-1).split(';')[0];
}
const portal = await login('cliente-a');
const other = await login('empresa-admin');
async function list(cookie) {
  return (await (await fetch(base+'faturas/listar.php',{headers:{cookie}})).json()).faturas;
}
assert.equal((await list(portal)).find(f=>f.id==='inv90').pix,'DEV-PIX-SINTETICO');
assert.ok(!(await list(other)).some(f=>f.id==='inv90'));
assert.equal((await webhook(event,'invalid')).status,401);
for (const patch of [{value:120.51},{customer:'cus_dev_b'},{externalReference:'ref_dev_91'}]) {
  assert.equal((await webhook({...event,payment:{...event.payment,...patch}})).status,409);
}
const replies = await Promise.all([webhook(event),webhook(event)]);
assert.deepEqual(replies.map(r=>r.status),[200,200]);
const data = await Promise.all(replies.map(r=>r.json()));
assert.equal(data.filter(r=>r.duplicado).length,1);
const received = {...event,id:'evt_test_2',event:'PAYMENT_RECEIVED',payment:{...event.payment,status:'RECEIVED'}};
assert.equal((await webhook(received)).status,200);
assert.equal((await webhook({...event,id:'evt_test_3',event:'PAYMENT_OVERDUE',payment:{...event.payment,status:'OVERDUE'}})).status,200);
const invoice = (await list(portal)).find(f=>f.id==='inv90');
assert.equal(invoice.asaas,'RECEIVED');
assert.equal(invoice.status,'pago');
assert.equal(invoice.historico.length,1);
assert.equal(invoice.historico[0].origem,'Asaas');
console.log('Webhook autenticado, validação de vínculo, concorrência e baixa única verificados.');
