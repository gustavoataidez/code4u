const ticketTypes = { sugestao: 'Sugestão', feedback: 'Feedback', duvida: 'Dúvida', demanda: 'Nova demanda' };
const ticketStates = { recebido: 'Recebido', andamento: 'Em andamento', resolvido: 'Resolvido' };

async function renderAtendimento(id = null) {
  const portal = !!CCID && !CU;
  const types = portal && portalLocale() === 'en-US' ? {sugestao:'Suggestion',feedback:'Feedback',duvida:'Question',demanda:'New request'} : ticketTypes;
  const states = portal && portalLocale() === 'en-US' ? {recebido:'Received',andamento:'In progress',resolvido:'Resolved'} : ticketStates;
  const container = document.getElementById(portal ? 'portalTickets' : 'teamTickets');
  const r = await api('atendimento/listar.php' + qs({ id_ticket: id }));
  if (!r.sucesso) return;
  const ticket = r.tickets.find(t => Number(t.id_ticket) === Number(id));
  const list = r.tickets.map(t => `<button class="btn" onclick="renderAtendimento(${Number(t.id_ticket)})">
    ${portal ? '' : esc(t.nome) + ' · '}${types[t.tipo]} · ${states[t.status]}</button>`).join('');
  const options = (values, current) => Object.entries(values).map(([key, label]) =>
    `<option value="${key}" ${key === current ? 'selected' : ''}>${label}</option>`).join('');
  const messages = r.mensagens.map(m => `<div class="fbItem"><strong>${esc(m.autor)}</strong>
    <div>${esc(m.texto)}</div>${m.anexo ? `<a href="${imgUrl(m.anexo)}" download>${esc(m.nome_original)}</a>` : ''}</div>`).join('');
  const form = ticket?.status === 'resolvido' || (!portal && !ticket) ? '' :
    `<form class="feedbackForm" onsubmit="salvarAtendimento(event,${Number(id) || 0})">
      ${ticket ? '' : `<label>${tr('Tipo','Type')}<select name="tipo">${options(types)}</select></label>`}
      <label>${tr('Mensagem','Message')}<textarea name="texto"></textarea></label>
      <label>${tr('Anexo','Attachment')}<input type="file" name="anexo"></label>
      <button class="btn ac">${tr('Enviar','Send')}</button>
    </form>`;
  const controls = !portal && ticket ? `<form class="feedbackForm" onsubmit="salvarAtendimento(event,${Number(id)})">
    <label>Status<select name="status">${options(ticketStates, ticket.status)}</select></label>
    <label>Escopo<select name="escopo">${options({'':'A definir', dentro:'Dentro do contrato', fora:'Fora do contrato'}, ticket.escopo || '')}</select></label>
    <button class="btn">Salvar status e escopo</button></form>` : '';
  container.innerHTML = `<div class="homeCards">${list || tr('Nenhuma conversa.','No conversations yet.')}</div>
    ${portal && ticket ? `<button class="btn" onclick="renderAtendimento()">${tr('Nova conversa','New conversation')}</button>` : ''}
    ${messages}${controls}${form}`;
}

async function salvarAtendimento(event, id) {
  event.preventDefault();
  const form = event.currentTarget;
  const data = new FormData(form);
  if (id) data.set('id_ticket', id);
  const button = form.querySelector('button');
  button.disabled = true;
  const response = await persist('atendimento/salvar.php', 'POST', data);
  button.disabled = false;
  if (response.sucesso) await renderAtendimento(response.id_ticket);
}
