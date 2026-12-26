async function renderPortalHome() {
  const cid = CCID;
  const container = document.getElementById('pHome');
  const client = clients.find(c => c.id === cid);
  const english = client?.idioma === 'en';
  const label = (pt, en) => english ? en : pt;
  container.replaceChildren();
  const title = document.createElement('h1');
  title.textContent = client?.name ? label('Olá, ', 'Hello, ') + client.name : label('Olá!', 'Hello!');
  const header = document.createElement('header');
  header.className = 'homeIntro';
  const date = document.createElement('p');
  date.textContent = new Intl.DateTimeFormat(portalLocale(), {
    weekday:'long', day:'numeric', month:'long', timeZone:client?.fuso || 'America/Sao_Paulo',
  }).format(new Date());
  header.append(date, title);
  const contact = document.createElement('button');
  contact.className = 'btn';
  contact.textContent = label('Fale com a gente', 'Contact us');
  contact.onclick = () => goPTab('atendimento');
  header.append(contact);
  container.append(header);
  const result = document.createElement('div');
  result.className = 'homeCards';
  const heading = document.createElement('h2');
  heading.textContent = label('Suas pendências', 'Your tasks');
  container.append(heading);
  result.textContent = label('Carregando pendências…', 'Loading tasks…');
  container.append(result);
  const query = qs({ id_cliente: cid });
  const [postData, invoicesData, reportsData, briefingData, onboardingData, avisos] = await Promise.all([
    api('posts/listar.php' + qs({ id_cliente: cid, limit: 1000 })),
    api('faturas/listar.php' + query),
    api('relatorios/listar.php' + query),
    api('briefing/listar.php' + query),
    api('onboarding/listar.php' + query),
    api('notificacoes/portal.php'),
  ]);
  if (cid !== CCID) return;
  result.replaceChildren();
  const add = (label, tab) => {
    const button = document.createElement('button');
    button.className = 'btn';
    button.dataset.tab = tab;
    const [text, value] = label.split(' · ');
    const heading = document.createElement('span');
    heading.textContent = text;
    const count = document.createElement('strong');
    count.textContent = value || '↗';
    button.append(heading, count);
    button.onclick = () => goPTab(tab);
    result.append(button);
  };
  const posts = postData.posts || [];
  const pending = posts.filter(p => p.status === 'aprovacao' && p.ap === 'client').length;
  document.getElementById('mobilePending').textContent = pending || '';
  const open = (invoicesData.faturas || []).filter(f => f.status !== 'pago').length;
  if (pending) add(label('Posts aguardando aprovação · ', 'Posts awaiting approval · ') + pending, 'aprovacao');
  if (open) add(label('Faturas em aberto · ', 'Open invoices · ') + open, 'financeiro');
  const unread = (reportsData.relatorios || []).filter(r => !r.aberto).length;
  if (unread) add(label('Relatórios não visualizados · ', 'Unread reports · ') + unread, 'relatorios');
  for (const aviso of avisos.avisos || []) {
    if (aviso.evento === 'contrato' || aviso.evento === 'briefing') add(aviso.evento === 'contrato' ? label('Contrato aguardando assinatura','Contract awaiting signature') : label('Briefing pendente','Pending briefing'), aviso.aba);
    if (aviso.evento === 'reuniao') {
      const meeting = document.createElement('p');
      meeting.textContent = label('Próxima reunião · ', 'Next meeting · ') + fdt(aviso.referencia.replace(' UTC','Z').replace(' ','T'));
      result.append(meeting);
    }
  }
  const tasks = (onboardingData.tarefas || []).filter(task => task.concluido !== 'S').length;
  if (tasks) add('Onboarding · ' + tasks, 'onboarding');
  if (briefingData.sucesso) {
    const incomplete = Object.entries(briefingData.briefings || {}).filter(([type, saved]) =>
      BF[type]?.fields.some(field => !String(saved.answers?.[field.id] || '').trim()));
    if (incomplete.length) add(label('Briefings em andamento · ', 'Briefings in progress · ') + incomplete.length, 'briefing');
  }
  if (![postData, invoicesData, reportsData, briefingData, onboardingData, avisos].every(data => data.sucesso)) {
    const warning = document.createElement('p');
    warning.textContent = label('Alguns dados estão indisponíveis. Tente novamente.', 'Some data is unavailable. Please try again.');
    result.append(warning);
  } else if (!result.childElementCount) {
    const message = document.createElement('p');
    message.textContent = label('Tudo em dia', 'All caught up');
    result.append(message);
  }
  const now = new Date();
  const end = new Date(now);
  end.setDate(end.getDate() + 7);
  const upcoming = posts.filter(p => {
    if (!p.date || p.status === 'publicado') return false;
    const when = new Date(p.date + 'T' + (p.time || '00:00') + '-03:00');
    return when >= now && when < end;
  }).sort((a, b) => a.date.localeCompare(b.date));
  const section = document.createElement('section');
  section.className = 'homeOverview';
  const next = document.createElement('h2');
  next.textContent = label('Próximos 7 dias', 'Next 7 days');
  const list = document.createElement('div');
  list.className = 'homeList';
  section.append(next, list);
  container.append(section);
  for (const post of upcoming.slice(0, 5)) {
    const row = document.createElement('button');
    row.className = 'btn';
    row.textContent = publicationTime(post) + ' · ' + (post.cap || label('Publicação', 'Post'));
    row.onclick = () => goPTab('feed');
    list.append(row);
  }
  if (!upcoming.length) list.textContent = label('Nenhuma publicação prevista.', 'No upcoming posts.');
  const latest = document.createElement('div');
  latest.className = 'homeReport';
  const reportTitle = document.createElement('h2');
  reportTitle.textContent = label('Último relatório', 'Latest report');
  latest.append(reportTitle);
  container.append(latest);
  const report = reportsData.relatorios?.[0];
  if (report) {
    const link = document.createElement('button');
    link.className = 'btn';
    link.textContent = report.month + ' · ' + label('Ver relatório', 'View report') + ' ↗';
    link.onclick = () => goPTab('relatorios');
    if (report.resumo) {
      const summary = document.createElement('p');
      summary.textContent = report.resumo;
      latest.append(summary);
    }
    latest.append(link);
  } else latest.append(label('Nenhum relatório disponível.', 'No reports available.'));
}

function portalMenu(group) {
  const menu = document.getElementById('portalMenu');
  const open = menu.dataset.group === group && !menu.hidden;
  menu.dataset.group = group;
  menu.hidden = open;
  menu.replaceChildren();
  const tabs = group === 'conteudos' ? ['feed', 'arquivo'] : ['financeiro', 'briefing', 'onboarding', 'contratos', 'atendimento'];
  for (const tab of tabs) {
    const button = document.createElement('button');
    button.textContent = document.getElementById('pt-' + tab).textContent;
    button.onclick = () => goPTab(tab);
    menu.append(button);
  }
}
