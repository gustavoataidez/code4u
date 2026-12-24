# Procedimento de homologação da Fase 2

1. Criar uma cópia completa do banco de produção em um banco de homologação separado.
2. Restaurar os arquivos de configuração apontando somente para homologação.
3. Registrar contagens pré-migration das tabelas `usuario`, `cliente`, `post`, `story`, `midia_post`, `midia_story`, `relatorio` e `fatura`.
4. Executar `001_saas_foundation.sql` usando um cliente MySQL compatível com `DELIMITER`.
5. Executar `001_saas_validation.sql`.
6. Aprovar somente se:
   - `empresa.id_empresa = 1` existir;
   - nenhuma tabela tiver registros com `id_empresa IS NULL`;
   - não existirem vínculos para empresas inexistentes;
   - todas as verificações de consistência retornarem zero;
   - as contagens de registros permanecerem iguais;
   - os dados atuais estiverem vinculados à Code4U.
7. Testar login, listagens, edição, uploads, posts, stories, relatórios, faturas e notificações na cópia.
8. Registrar a versão aplicada e guardar o backup original.

Não executar a migration na produção nesta fase. O isolamento das APIs só deve ser implementado depois que esta validação for aprovada em homologação.
