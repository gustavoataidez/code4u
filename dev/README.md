# Ambiente sintético DEV

Requer Docker com Compose e Node.js 18 ou superior. Se o Compose estiver instalado como binário independente, use `docker-compose` no lugar de `docker compose`. O perfil Colima desta validação usa o contexto `colima-code4u-dev`. O MySQL 5.7 usa
imagem amd64. Em ARM, o Docker precisa oferecer emulação. O banco fica
na rede interna do Compose, sem porta publicada. A API é publicada apenas
em loopback. A imagem inclui somente o código listado no
`.dockerignore` e usa a base fictícia criada pelo Compose.

```sh
docker compose -f dev/compose.yaml up -d --build
node dev/clientes.test.mjs
node dev/atendimento.test.mjs
node dev/financeiro.test.mjs
node dev/drive.test.mjs
node dev/onboarding.test.mjs
node dev/security.test.mjs
docker compose -f dev/compose.yaml exec -T app sh -c 'find api -name "*.php" -exec php -l {} \;'
```

Para encerrar e preservar a fixture:

```sh
docker compose -f dev/compose.yaml down
```

Para remover somente os dados sintéticos deste projeto e recriar a fixture:

```sh
docker compose -f dev/compose.yaml down --volumes
docker compose -f dev/compose.yaml up -d --build
```

## Escopo atual

A fixture cobre autenticação, empresa suspensa, listagem e detalhe de clientes.
Os quatro papéis da equipe e o portal são representados. Na empresa 1, o
perfil legado `ADM` de ID 1 é aceito para contas sem vínculo de portal. Nas
outras empresas, o perfil precisa ser explicitamente `EMPRESA_ADMIN` para
administrar. Acesso a clientes da equipe é restrito à própria empresa e
funcionários precisam de vínculo. Funções de administração da plataforma
devem usar `exigir_master()`. Recomenda-se renovar as sessões existentes
ao implantar a nova interpretação dos perfis.

O schema sintético cobre os casos descritos abaixo. As demais operações
da aplicação ainda precisam de fixtures e testes próprios.

A validação local em Colima usou MySQL 5.7.44 e PHP 8.2.37 no
Apache. Passaram a suite HTTP, a migration sintética e os linters PHP,
JavaScript e Bash. A validação de importação no phpMyAdmin e no Percona
da hospedagem continua pendente.

## Migration e notificações

Com os serviços ativos, execute `bash dev/migration.test.sh`. O script cria
uma base separada e aborta se ela já existir. Ele testa identidade
incorreta, rollback do preenchimento em caso de conflito, retomada após
DDL parcial e repetição bem-sucedida da migration. A fixture HTTP inclui
notificações com empresa e post incompatíveis. Recrie o volume sintético
se ele foi inicializado antes da adição dessas fixtures.

As rotas comuns de aprovação e detalhe exigem sessão. A rota
`posts/link.php` aceita tokens de uso único para a aprovação pública.

## Arquivos protegidos

O contêiner usa Apache para exercitar a regra de bloqueio de
`api/src/img/` em `api/.htaccess`. O teste HTTP verifica acesso do titular,
bloqueio entre empresas, URL estática, download por intervalo, ordenação
e exclusão. O cenário de exclusão altera a fixture HTTP. Para repeti-lo,
recrie o volume sintético.

No cPanel, confirme que o Apache aplica `api/.htaccess` e que o caminho
estático retorna 403 antes de liberar a aplicação. O logo institucional
`logo-code4u.png` continua público pela rota de entrega. A remoção de
mídia no sistema desvincula o registro e preserva o arquivo físico. Isso
evita apagar um arquivo ainda compartilhado ou perder o arquivo em caso
de rollback. Arquivos desvinculados continuam em disco.

## Parte 1

A inicialização de um volume vazio aplica as migrations 003 a 008 no
MySQL 5.7, depois inclui os tokens expirados da fixture. Use uma instância
limpa por execução completa. Os testes criam contas, enviam anexos,
desvinculam um post e consomem os links. Para preservar testes anteriores,
use um nome de projeto e uma porta disponíveis, por exemplo:

```sh
export CODE4U_DEV_PORT=8089
docker-compose -p code4u-main-final -f dev/compose.yaml up -d --build --wait
```

O teste de navegador requer Playwright e Google Chrome. Instale Playwright
num diretório temporário, copie o teste e execute com o mesmo
`CODE4U_DEV_PORT`. O teste bloqueia requisições externas.

```sh
npm install --prefix /tmp/code4u-local-browser playwright --no-audit --no-fund
cp dev/portal.test.mjs /tmp/code4u-local-browser/
node /tmp/code4u-local-browser/portal.test.mjs
```

Os arquivos de upload sintéticos ficam no contêiner web. Recriá-lo
substitui esses arquivos. O volume do MySQL persiste separadamente.

## Notificações e Asaas

O Compose inicializa 009 a 011 em volumes novos. Use o mesmo projeto
e a mesma porta de teste em todos os comandos. O ambiente DEV usa um
token de webhook fictício e não configura as credenciais dos provedores.
Execute a sequência em uma fixture limpa, antes dos testes de segurança
que consomem os posts.

```sh
node dev/avisos.test.mjs
docker-compose -f dev/compose.yaml exec -T app php < dev/fila.test.php
php dev/canais.test.php
node dev/financeiro.test.mjs
docker-compose -f dev/compose.yaml exec -T app php < dev/asaas.test.php
node dev/asaas.test.mjs
docker-compose -f dev/compose.yaml exec -T app php < dev/recorrencia.test.php
```

Os testes de canais e emissão usam funções de transporte simuladas.
O teste HTTP de webhook envia dados sintéticos ao Apache local e
confere a baixa única, inclusive com eventos concorrentes.

## Interface e documentos

Para uma fixture nova, o Compose aplica também 012 e 013. Em uma base
sintética limpa, `node dev/documentos.test.mjs` verifica contratos,
nota fiscal, relatório e indisponibilidade de envio sem credenciais.
O teste cria uma nota fiscal para a fatura 1. Execute apenas uma vez
por fixture. O portal utiliza o diretório `brand/` para a marca local.

## Encargos e push

Instale as dependências PHP com `composer install --no-dev --no-plugins
--no-scripts` antes de construir a imagem. Uma fixture nova inclui 014
e 015. Para testar numa base sintética limpa:

```sh
node dev/encargos.test.mjs
docker-compose -f dev/compose.yaml exec -T app php < dev/push.test.php
```

Os percentuais usados nesses testes são exclusivamente sintéticos.
A suíte PHP gera chaves temporárias em memória, simula o transporte e
reverte o cadastro de teste. O botão de teste no localhost solicita
permissão e exibe uma notificação local sem chamar um provedor.
