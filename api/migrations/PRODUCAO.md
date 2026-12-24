# Migration SaaS no Percona 5.7

O arquivo único de aplicação é `production_migration.sql`. Esta revisão
passou na fixture sintética com MySQL 5.7.44. Ainda é necessário validar a importação no phpMyAdmin e a compatibilidade com o schema e o Percona da hospedagem antes de aplicar.
Os arquivos `001_saas_*` são históricos e não integram a sequência abaixo.

1. Confirme a versão 5.7 e as permissões para criar, executar e remover
   procedures, criar e alterar tabelas e ler e atualizar os registros
   envolvidos. Confirme que a versão do phpMyAdmin processa `DELIMITER`
   ao importar um arquivo SQL.
2. Faça backup completo e verifique a restauração num ambiente isolado.
   Suspenda as escritas da aplicação e mantenha a janela de manutenção
   até concluir a validação.
3. Execute `production_preflight.sql`. Confirme as tabelas operacionais,
   a identidade da Code4U no ID 1 e os resultados de execuções anteriores.
   Guarde as contagens para comparação privada.
4. Importe `production_migration.sql` inteiro. Se houver erro, guarde
   a mensagem e investigue a causa antes de repetir. O preenchimento
   de clientes e funcionários sem empresa só é automático em uma base
   com um único tenant. Vínculos ambíguos exigem mapeamento prévio.
5. Execute `production_post_validation.sql`. Aceite somente com a versão
   registrada, contagens iguais ao preflight, Code4U no ID 1 com slug
   `code4u`, empresa ativa e zero empresas inválidas ou relações
   inconsistentes. Valide o login e as operações da aplicação antes de
   reabrir as escritas.

## Interrupções e recuperação

DDL faz commit implícito e pode esperar por metadata locks no Percona 5.7.
Se a procedure abortar depois de um ALTER, colunas e tabelas adicionadas
podem permanecer. O backfill e o registro da versão estão na mesma
transação InnoDB. A reexecução pula colunas presentes, valida os vínculos
e preserva valores preenchidos. Inspecione o schema existente antes de
retomar, especialmente tabelas de planos ou auditoria criadas por outra
revisão. A procedure verifica a presença de suas colunas e deixa os
índices, tipos e demais definições existentes para revisão no preflight.

Para reverter uma importação concluída, restaure o backup validado com
escritas suspensas. Não remova colunas ou tabelas compartilhadas por script,
pois elas podem ser anteriores à migration ou já conter dados válidos.
