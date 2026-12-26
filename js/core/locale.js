function tr(pt, en) {
  return portalLocale() === 'en-US' ? en : pt;
}

function localizePortal() {
  const en = portalLocale() === 'en-US';
  document.documentElement.lang = en ? 'en' : 'pt-BR';
  const tabs = {
    home:['Início','Home'], aprovacao:['Aprovações','Approvals'], feed:['Feed','Feed'],
    arquivo:['Arquivo','Files'], onboarding:['Onboarding','Onboarding'], briefing:['Briefing','Briefing'],
    contratos:['Contratos','Contracts'], relatorios:['Relatórios','Reports'], financeiro:['Financeiro','Finance'],
    atendimento:['Fale com a gente','Contact us'], feedback:['Feedback','Feedback'], sugestoes:['Sugestões','Suggestions'],
  };
  const titles = {
    aprovacao:['Aguardando aprovação','Awaiting approval'], feed:['Feed do Mês','Monthly feed'],
    contratos:['Contratos e Propostas','Contracts and proposals'],
  };
  for (const [id, labels] of Object.entries(tabs)) {
    const tab = document.getElementById('pt-' + id);
    if (tab) tab.textContent = tr(...labels);
    const heading = document.querySelector('#pane-' + id + ' .ptitle');
    if (heading) heading.textContent = tr(...(titles[id] || labels));
  }
  const bottom = ['Início','Aprovar ','Conteúdos','Resultados','Mais'];
  const english = ['Home','Approve ','Content','Results','More'];
  document.querySelectorAll('#portalBottom button').forEach((button, index) => {
    button.firstChild.textContent = en ? english[index] : bottom[index];
  });
  const selectors = {
    '.pRight button:last-child':['Sair','Sign out'],
    '#pane-atendimento > button:first-of-type':['Feedback anterior','Previous feedback'],
    '#pane-atendimento > button:last-of-type':['Sugestões anteriores','Previous suggestions'],
    '#moChange .mdTitle':['Solicitar alteração','Request changes'],
    '#changeBtnOk':['Enviar','Send'],
    '#moBfSave':['Salvar','Save'],
    '#moFCell .mdFtr button':['Fechar','Close'],
    '#moBf .mdFtr button:first-child':['Cancelar','Cancel'],
    '#moChange .mdFtr button:first-child':['Cancelar','Cancel'],
  };
  for (const [selector, labels] of Object.entries(selectors)) {
    const element = document.querySelector(selector);
    if (element) element.textContent = tr(...labels);
  }
  document.getElementById('pDriveSearch').placeholder = tr('Buscar…','Search…');
  document.getElementById('changeCm').placeholder = tr('Descreva o ajuste…','Describe the requested changes…');
  document.getElementById('portalBottom').setAttribute('aria-label',tr('Navegação do portal','Portal navigation'));
}

const briefingEnglish = {
  'Tráfego Pago':'Paid advertising','Desenvolvimento de Site':'Website development','Identidade Visual':'Brand identity',
  'Nome da Empresa':'Company name','E-mail':'Email','Telefone':'Phone number',
  'Principais atividades da empresa':'Main business activities','Principais atividades':'Main activities',
  'Há quanto tempo no mercado?':'How long have you been in business?','Produtos e/ou serviços':'Products and services',
  'Produtos ou serviços':'Products or services','Conte mais sobre a empresa':'Tell us more about your business',
  'Termos que demonstram o que vende':'Keywords describing what you sell','Como quer ser vista?':'How would you like to be perceived?',
  'Problemas que resolve':'Problems you solve','Missão, Visão e Valor':'Mission, vision and values','Pontos fortes':'Strengths',
  'Pontos fracos':'Weaknesses','Diferenciais':'What sets you apart','Perfil dos clientes':'Customer profile',
  'Perfil dos clientes (idade, sexo, classe social, etc.)':'Customer profile (age, gender, socioeconomic group, etc.)',
  'Principais preocupações do público':'Main audience concerns','Mensagens mais importantes':'Key messages',
  'Empresas do ramo que admira (@ Instagram)':'Businesses you admire in your industry (Instagram handles)',
  'Principais concorrentes (mínimo 3)':'Main competitors (at least three)','Principais concorrentes':'Main competitors',
  'Outras informações':'Additional information','Ticket médio':'Average order value','Objetivo com tráfego pago':'Paid advertising goal',
  'Metas específicas':'Specific targets','Plataformas para anunciar':'Advertising platforms','Orçamento mensal':'Monthly budget',
  'Possui criativos prontos?':'Do you have creative assets ready?','Tom de comunicação':'Tone of voice',
  'Como acompanhar resultados?':'How would you like to track results?','Cores da empresa':'Company colors',
  'Possui domínio?':'Do you own a domain?','Plataforma do domínio':'Domain registrar','Possui hospedagem?':'Do you have hosting?',
  'Link do site atual':'Current website URL','Sites que admira':'Websites you admire','Aparência esperada':'Preferred look',
  'O nome possui algum significado?':'Does the name have a special meaning?','Segmento de atuação':'Industry',
  'A marca possui slogan?':'Does the brand have a tagline?','Características da marca':'Brand attributes',
  'Cores que deseja usar':'Preferred colors','Cores que NÃO deseja usar':'Colors to avoid',
  'Símbolo ou elemento que gostaria de incluir':'Symbols or elements to include','O que NÃO quer de forma alguma':'What must be avoided?',
  'Marcas/logotipos que admira':'Brands or logos you admire','História ou inspiração importante':'Relevant story or inspiration',
  'Gerar mais vendas':'Increase sales','Gerar mais engajamento':'Increase engagement',
  'Enviar pessoas para site/WhatsApp':'Drive traffic to the website or WhatsApp','Crescer perfil':'Grow your following',
  'Captação de leads':'Generate leads','Relatórios semanais':'Weekly reports','Relatórios quinzenais':'Biweekly reports',
  'Relatórios mensais':'Monthly reports','Sim':'Yes','Não':'No','Moderna':'Modern','Moderno':'Modern',
  'Sofisticada':'Sophisticated','Minimalista':'Minimalist','Elegante':'Elegant','Jovem':'Youthful',
  'Criativa':'Creative','Tecnológica':'Tech-focused','Tradicional':'Traditional','Acolhedora':'Welcoming',
  'Artístico/Colorido':'Artistic and colorful',
};
function briefingLabel(value) {
  return tr(value,briefingEnglish[value] || value);
}
