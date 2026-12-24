# Continuação do Code4U Social Hub — Segurança, SaaS e melhorias

Use este documento como prompt de continuação no Codex. Trabalhe no projeto existente e preserve as alterações locais já presentes.

## Objetivo

Concluir a preparação do Code4U Social Hub para as melhorias descritas neste arquivo, priorizando segurança e compatibilidade com os dados atuais. A aplicação é PHP puro + JavaScript puro, hospedada em cPanel/HostGator, usando MySQL/Percona. Não introduza framework ou build sem necessidade.

## Estado conhecido

- Frontend modularizado em `js/core`, `js/modules` e `css/`; `index.html` carrega scripts clássicos em ordem para manter funções globais dos eventos inline.
- Backend possui APIs PHP por módulo em `api/`.
- O banco de produção usa Percona Server 5.7; não publique nomes de banco, hosts ou resultados detalhados de produção neste documento.
- Nunca use `api/config.local.php` para testes, nem conecte ao banco remoto/produção.
- A tabela `empresa` já existia com colunas `id_empresa` e `nome`; foi relatada uma linha `id_empresa = 1`, `Agencia Code4U`.
- Segundo resultados fornecidos pelo usuário, após migration existem `slug=code4u`, `status=ATIVA`; tabela `empresa` foi ampliada.
- O usuário relatou que os vínculos existentes foram preenchidos e as verificações de integridade executadas sem inconsistências. Não reproduzir contagens ou detalhes do banco em documentação pública.
- Usuário informou que tabelas `plano`, `plano_funcionalidade`, `empresa_plano` e `auditoria_saas` existem. A consulta via `information_schema` no phpMyAdmin mostrou comportamento inconsistente, mas `SHOW TABLES LIKE` confirmou as quatro.
- O código local contém helpers iniciais de tenant, validação de empresa ativa e auditoria; login atribui papéis SaaS e verifica empresa ativa.
- Foram adicionadas verificações locais nas rotas de clientes e permissões. Tudo ainda precisa de revisão integral e teste cruzado; não declarar isolamento completo.
- O frontend tem exportação/cópia de briefing e melhorias parciais no Drive. Conferir estado e sintaxe antes de prosseguir.
- Há alterações locais prévias. Não sobrescreva nem reverta trabalho sem necessidade. Não faça deploy. Commits e push só quando o usuário pedir explicitamente.

## Restrições absolutas

1. Não conectar ao banco de produção, não abrir `config.local.php` para obter credenciais e não configurar conexão remota.
2. Não executar SQL/migrations no banco real. O usuário aplicará manualmente um único SQL final pelo phpMyAdmin.
3. Não usar dados de clientes/produção em testes locais.
4. Não remover ou alterar mídias, uploads, documentos ou registros existentes.
5. Não declarar a solução pronta apenas por telas ou lint. O isolamento tem de ser demonstrado em testes locais com tenants sintéticos.
6. Não inventar valores de multa/juros, políticas de senha, contatos, credenciais ou regras de cobrança.
7. Não incluir segredos reais em arquivos versionáveis.

## Primeira tarefa obrigatória: auditoria e ambiente local

1. Inspecione a árvore atual, mudanças locais, APIs, schema/migrations e módulos JS/CSS antes de editar.
2. Confirme o Docker disponível. Se o daemon estiver desligado, não tente usar produção como alternativa. Crie um ambiente local Docker Compose isolado com versão próxima do Percona 5.7 (ou MySQL 5.7 compatível), persistência somente em volume local e senha fake exclusiva de desenvolvimento.
3. Prepare um schema sintético baseado no contrato inferido do código e em `api/_schema.sql`/migrations. Use nomes e dados claramente fictícios: `Empresa A`, `Empresa B`, clientes/posts/mídias/usuários sintéticos. Não copie dump de produção.
4. O compose e seeds devem ser seguros e claramente rotulados como DEV. Não expor a porta do banco além de loopback. Documentar inicialização, reset do volume de teste e encerramento.
5. Se o Docker não puder ser executado, documente a limitação e ainda prepare testes que possam ser executados quando estiver disponível.

## Revisão e correção da fundação SaaS

Revise todos os arquivos em `api/migrations/`, principalmente a migration de produção e scripts de validação. Corrija SQL para Percona 5.7/phpMyAdmin. Não assumir que `CREATE TABLE IF NOT EXISTS` ajusta estruturas existentes. A migration final deve:

- detectar/validar a linha Code4U existente em `empresa` e manter `id_empresa=1`;
- preservar nomes e valores existentes, sem `REPLACE`, `TRUNCATE`, deletes ou sobrescrita de dados;
- acrescentar apenas objetos/colunas necessários e ainda ausentes;
- validar pré-condições e abortar com clareza se houver conflito;
- preencher somente vínculos sem empresa usando as relações pai existentes;
- ser idempotente ou detectar execução parcial antes de continuar;
- registrar versão aplicada;
- não criar empresa, plano ou perfil duplicado;
- vir acompanhada de preflight, post-validation e rollback/documentação.

Prepare um único arquivo de migration final para o usuário executar manualmente, mas nunca o execute contra produção. Teste-o primeiro no banco sintético local, inclusive execução interrompida/repetida e rollback possível. Para produção, documente backup, janela de manutenção, locks e critérios objetivos de aprovação.

## Isolamento de APIs

Faça inventário de cada endpoint de leitura/criação/edição/exclusão. O tenant deve vir exclusivamente da sessão autenticada; nunca confiar em `id_empresa` recebido do browser.

Cobrir no mínimo:

- clientes e contas de usuário cliente;
- posts, status, comentários, aprovações e ordenação;
- stories;
- mídia dos posts/stories e arquivos anexos;
- relatórios e faturas;
- notificações e marcação como lida;
- briefing, onboarding, feedback e sugestões;
- permissões e gestão de funcionários;
- recursos públicos de aprovação: manter fluxo existente, mas tratar token/ação com autorização explícita e segura.

Toda leitura por ID e mutação deve validar empresa antes da operação. Inserts devem derivar `id_empresa` da sessão, inclusive registros filhos. Evite check-then-update inseguro quando possível: use SQL com condição de tenant ou transação apropriada. Revisar também joins, exclusões em cascata/apagamento de arquivos e endpoints que retornam sucesso vazio.

Papéis: `MASTER_ADMIN`, `MASTER_FUNCIONARIO`, `EMPRESA_ADMIN`, `EMPRESA_FUNCIONARIO`. Criar regras claras no backend. Master pode administrar tenants; funcionário Master deve respeitar permissões; admin/funcionário de empresa ficam no tenant. Não inferir papel apenas por `id_perfil=1` se isso causar escalada. Preservar operação da Code4U e mapear perfis antigos com regra explícita e documentada.

## Arquivos e mídia

Uploads ficam em `api/src/img/`. Hoje as URLs são estáticas; helpers de autorização PHP não protegem um arquivo acessado diretamente por URL. Projetar proteção compatível com cPanel sem quebrar caminhos atuais: alternativa de endpoint autenticado de entrega, validação de titularidade e rota de download. Testar tentativa de acessar arquivo de Empresa B como usuário A. Não migrar para S3/R2 sem credenciais/decisão explícita.

## Melhorias funcionais do prompt original

Implementar, reaproveitando APIs e UI existentes:

- Senhas: bcrypt/Argon2 com migração gradual compatível com senhas antigas; nunca retornar/renderizar senha; convite/reset/magic link com hash de token, expiração e uso único. Criar migration e tarefas para reset dos usuários. Não apagar usuário “Gabriel/teste” sem localizar e preservar/transferir relações com plano explícito; preferir relatório de identificação e bloqueio para execução controlada.
- Notificações: tabela/fila idempotente, eventos, link de destino, agendador documentado para cron cPanel, tentativas/estado e deduplicação. Adaptadores Resend/SendGrid e Meta WhatsApp via variáveis de ambiente, sem chamadas externas até configuração.
- Financeiro: preservar tabela/API atual; registrar baixa manual com ator/data; estados e histórico; vencimento; Asaas preparado por adapter, webhook com autenticação/assinatura conforme API oficial e idempotência. Não calcular juros/multa sem configuração contratual. Não solicitar pagamentos reais em teste.
- Drive: download por arquivo, todos os cards de carrossel, vídeos com player/preload/thumbnail fallback, downloads ZIP individual e mensal; verifique disponibilidade de ZipArchive e limite de recursos do cPanel. Não armazenar apenas em memória se o usuário espera persistência.
- Briefing: exportar PDF imprimível e copiar perguntas/respostas completas no ADM e portal, com escaping e sem depender de dados desatualizados.
- Home do cliente e navegação mobile; PWA manifest/service worker sem cache de dados privados; push preparado sem ativar sem chaves.
- “Fale com a gente”: conversas/tickets e anexos, status, escopo e pesquisa 0–10, com isolamento e migration.
- Onboarding configurável por serviço, itens comuns deduplicados, responsável/prazo e acesso de portal.
- Fuso e idioma por cliente, IANA e PT/EN; clientes encerrados ficam sem login preservando histórico.

Priorize blocos completos que possam ser validados localmente; cada mudança DB deve entrar na migration final consolidada, evitando vários SQL soltos para execução manual.

## Testes obrigatórios no ambiente sintético

1. Login de cada um dos quatro papéis e bloqueio de empresa suspensa.
2. Acesso A→A permitido conforme papel; A→B negado para get/list/create/update/delete.
3. Alterar manualmente todos IDs nas requisições não cruza tenant.
4. Admin empresa não acessa endpoints Master; funcionário tem escopo/papel esperado.
5. Clientes/posts/stories/mídias/relatórios/faturas/notificações/briefing/onboarding/feedback/sugestões/permissões.
6. URLs diretas de arquivo e downloads/ZIP.
7. Idempotência de webhook/fila e tokens de convite/reset expirados/reutilizados.
8. Migration preserva contagens e associa todos os dados sintéticos da Code4U ao tenant 1.
9. Executar `php -l` e `node --check`; testes de API automatizados com fixtures locais.
10. Registrar resultados reais, falhas e limitações; sem afirmar testes não executados.

## Entrega

Trabalhe no projeto, não apenas descreva. Ao concluir, reporte arquivos alterados/criados, migration final para execução manual, como iniciar o Docker, testes executados e resultados, integrações aguardando segredos/contas, limitações do cPanel e checklist exato que o usuário deve executar. Pare antes de SQL/deploy/push em produção.
