import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
const base = 'http://127.0.0.1:' + (process.env.CODE4U_DEV_PORT || '8084') + '/api/';
async function session(usuario) {
  const response = await fetch(base + 'auth/login.php', {
    method: 'POST', headers: { 'Content-Type': 'application/json' },
    body: JSON.stringify({ usuario, senha: 'dev-only-login' }),
  });
  assert.equal(response.status, 200);
  return response.headers.getSetCookie().at(-1).split(';')[0];
}
const cookie = await session('cliente-a');
const other = await session('empresa-admin');
const url = base + 'arquivos/drive.php';
async function upload(client, folder, file) {
  const form = new FormData();
  form.set('id_cliente', client);
  form.set('pasta', folder);
  if (file) form.set('arquivos[]', file, 'imagem.png');
  else form.set('acao', 'criar');
  return fetch(url, { method: 'POST', headers: { cookie }, body: form });
}
const image = await readFile(new URL('../brand/code4u-192.png', import.meta.url));
assert.equal((await upload(21, 'Empresa B')).status, 403);
assert.equal((await upload(11, '../teste')).status, 400);
assert.equal((await upload(11, 'Imagem', new Blob(['arquivo inválido'], { type: 'image/png' }))).status, 400);
assert.equal((await upload(11, 'Pasta vazia')).status, 200);
assert.equal((await upload(11, '2026-01', new Blob([image]))).status, 200);
const list = await fetch(url + '?id_cliente=11', { headers: { cookie: await session('cliente-a') } });
const folders = (await list.json()).pastas;
assert.deepEqual(folders['Pasta vazia'], []);
const file = folders['2026-01'].at(-1);
assert.equal(file.type, 'image/png');
const download = base + 'arquivos/entregar.php?arquivo=' + file.data;
assert.equal((await fetch(download, { headers: { cookie: other } })).status, 404);
assert.equal((await fetch(download)).status, 401);
assert.deepEqual(Buffer.from(await (await fetch(download, { headers: { cookie } })).arrayBuffer()), image);
const zip = await fetch(base + 'arquivos/zip.php?id_cliente=11&mes=2026-01', { headers: { cookie } });
assert.equal(zip.status, 200);
assert.ok(Buffer.from(await zip.arrayBuffer()).includes(image));
console.log('Drive persistente, validação de upload, isolamento e ZIP mensal verificados.');
