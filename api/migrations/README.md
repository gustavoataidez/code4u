# Migrações SaaS

As migrações desta pasta são versionadas e devem ser executadas manualmente em homologação, após backup, nunca pelo request web.

Fluxo recomendado:

1. Exportar o banco completo.
2. Executar `001_saas_foundation.sql` em uma cópia de homologação.
3. Validar contagens, registros órfãos e funcionamento atual.
4. Só então repetir em produção, com janela de manutenção e plano de restauração.
5. Registrar a versão aplicada.

O rollback remove as tabelas novas, mas não remove automaticamente `id_empresa` das tabelas existentes, pois isso poderia causar perda de vínculos criados depois da migração.

Para execução controlada no phpMyAdmin, use os arquivos `production_preflight.sql`, `production_migration.sql`, `production_post_validation.sql` e o procedimento em `PRODUCAO.md`.

## Parte 1

Em homologação, sobre a fundação SaaS e os perfis já existentes, aplicar
em ordem os arquivos 003 a 008 antes de ativar a aplicação atualizada.
Validar tipos e índices de tabelas existentes, permissões, backup e
restauração. O MySQL 5.7 faz commit implícito nas alterações de estrutura.

- 003 cria armazenamento de hash, links de acesso, revisão da sessão
  e último acesso. As contas legadas migram no primeiro login válido.
  Confirmar que o campo antigo aceita string vazia. O login exige
  nomes de usuário únicos entre contas ativas. Conferir duplicidades
  antes da atualização. Sessões anteriores precisam de novo login.
- 004 registra mudanças manuais de estado de faturas com ator e data UTC.
- 005 persiste pastas e arquivos do Drive. O ZIP exige ZipArchive,
  espaço temporário e limites compatíveis com o cPanel. A aplicação
  limita a operação a 500 arquivos e 256 MiB. Validar a configuração
  de uploads e o bloqueio de acesso direto a api/src/img/.
- 006 cria atendimento, anexos, referência de notificação e avaliação
  de relatórios. Preserva as tabelas históricas de feedback e sugestões.
- 007 cria modelos e tarefas por serviço. O checklist antigo permanece
  para clientes sem serviços selecionados.
- 008 cria preferências de idioma e fuso, com padrão PT e Brasília.

A entrega dos links de acesso é manual. Convites duram 24 horas,
redefinições 60 minutos e links mágicos 15 minutos. Links públicos de
aprovação duram 48 horas e são vinculados ao conteúdo salvo. Substituir
links legados baseados somente em ID. Validar o serviço de e-mail e
WhatsApp separadamente antes de habilitar envios externos.

## Notificações e financeiro

Aplique em homologação, após as migrations anteriores, 009, 010 e 011.
A 010 permite ator nulo no histórico de faturas para baixas automáticas.
Conferir engine InnoDB, backup, restauração e tipos antes da aplicação.
Não executar o cron enquanto a base e o código estiverem em versões diferentes.

### Agendamento

Configure o cron do cPanel com o executável PHP CLI do servidor, a cada
5 minutos, apontando para o caminho absoluto de `api/notificacoes/cron.php`.
O processo usa um lock MySQL. Ele gera as faturas locais das recorrências
ativas, materializa os avisos vencidos e só envia com `CODE4U_ENVIO=ativo`.
Deixar o envio desativado não impede a criação das faturas locais.

No ADM, em Lembretes, informe os canais e os intervalos por empresa.
A configuração é por cliente e exige que a agência tenha autorização de
contato. Reunião, contrato e briefing são agendados manualmente. Há um
evento ativo de cada um desses tipos por cliente. Encerrar o lembrete
interrompe as próximas entregas. A leitura do relatório é registrada ao
abrir ou baixar no portal. Os demais eventos são gerados ao salvar
o recurso ou mudar seu estado. As datas são armazenadas em UTC.
A recorrência gera apenas a competência atual, com dia limitado ao
último dia do mês. Não emite cobrança externa automaticamente.

Defina no ambiente do PHP CLI, fora do repositório:

- `CODE4U_URL` com a URL HTTPS da aplicação.
- `RESEND_API_KEY` e `RESEND_FROM` com o remetente verificado.
- `META_WHATSAPP_TOKEN`, `META_PHONE_ID`, `META_GRAPH_VERSION` e
  `META_TEMPLATE`. Usar um modelo aprovado em pt_BR com dois parâmetros
  no corpo, título e URL.
- `CODE4U_ENVIO=ativo` somente após configuração e homologação.

O cron registra entregas por versão, canal e horário. Há até três
tentativas para falhas transitórias, com intervalo de 15 minutos.
Envios interrompidos ou incertos do WhatsApp ficam para revisão manual.
Verificar a fila antes de reprocessar. O Resend recebe uma chave de
idempotência. Não há entrega externa habilitada por padrão.

### Asaas

No ambiente do PHP web, configurar `ASAAS_AMBIENTE=sandbox`,
`ASAAS_API_KEY` e `ASAAS_WEBHOOK_TOKEN` com valores de homologação.
O webhook é `api/financeiro/webhook.php` e usa o cabeçalho
`asaas-access-token`. Assinar PAYMENT_CONFIRMED, PAYMENT_RECEIVED e
PAYMENT_OVERDUE. O código confere a cobrança vinculada, cliente, valor
original, vencimento, modalidade e referência. O primeiro evento de
pagamento efetua a baixa e os seguintes não repetem o histórico.

Vincular o cadastro Asaas no ADM e emitir Pix ou boleto explicitamente.
Antes de emitir, conferir a configuração de juros e multa da conta
Asaas. A aplicação não envia valores próprios desses encargos.
Se o resultado for incerto, consultar a referência em `asaas_cobranca`
e conciliar manualmente antes de qualquer nova emissão. A reserva
previne duplicidade. Estornos, chargebacks e emissão de nota fiscal
exigem tratamento separado. O ambiente real depende de seleção explícita
e credenciais próprias. Não usar as credenciais de homologação nele.

## Documentos e acesso por e-mail

Após 011, aplicar 012 e 013. A 012 cria documentos de contrato, anexos
de nota fiscal em PDF e resumo de resultados do relatório. A confirmação
de assinatura é administrativa, sem assinatura eletrônica. A nota é
anexada pela equipe e não é emitida pelo sistema. A 013 guarda o e-mail
de acesso separado dos contatos comerciais. A equipe deve verificar o
titular antes de associar o endereço. A solicitação de link mágico ou
redefinição por e-mail exige `CODE4U_ENVIO=ativo`, `CODE4U_URL`,
`RESEND_FROM` e `RESEND_API_KEY` no PHP web. A resposta pública não
confirma se o endereço existe.

Eventos de estorno e contestação do Asaas sinalizam revisão manual e
preservam o histórico da fatura. O service worker pode exibir avisos
push, mas o cadastro de assinaturas e o envio VAPID ainda estão pendentes.

## Encargos e push

Aplicar 014 e 015 após a 013. A 014 mantém regras por cliente e uma
cópia por fatura. No ADM, em Faturas, informe os percentuais previstos
em contrato e escolha a base de 30 ou 365 dias. A taxa é simples,
proporcional aos dias corridos de atraso, com multa única e arredondamento
de cada componente em centavos. Faturas antigas só recebem uma regra por
ação expressa. A emissão Asaas com juros exige a base mensal. Sem uma
regra local, o adaptador não transmite encargos e o Asaas pode aplicar
os padrões da conta. Confira essas condições antes de emitir.

A 015 cadastra assinaturas por dispositivo e acrescenta o canal push.
Execute `composer install --no-dev --no-plugins --no-scripts` antes de
construir a imagem. Configure VAPID_PUBLIC_KEY, VAPID_PRIVATE_KEY e
VAPID_SUBJECT no PHP web e no cron, com a chave privada fora do código.
A entrega usa o cron e CODE4U_ENVIO=ativo. O navegador pede consentimento
quando o usuário ativa o canal. Sem chaves, o localhost permite apenas
um teste de notificação no próprio navegador. O canal externo depende
de HTTPS, suporte do navegador e homologação com o provedor de push.
