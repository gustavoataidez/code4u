# Execução manual no phpMyAdmin

## Antes de começar

1. Confirmar que o banco selecionado é exatamente `age16937_agenciacode`.
2. Exportar um backup completo pelo phpMyAdmin, incluindo estrutura, dados, triggers, views e eventos, se existirem.
3. Baixar o arquivo `.sql` do backup e confirmar que ele pode ser aberto e que o tamanho é plausível.
4. Guardar uma cópia fora do servidor.
5. Confirmar uma janela de baixa utilização. A migration executa `ALTER TABLE` e vários `UPDATE`; pode bloquear ou aumentar o tempo de resposta.
6. Não executar enquanto houver deploy ou manutenção concorrente.

## Ordem

1. Executar `production_preflight.sql` e salvar todos os resultados.
2. Se faltar tabela, houver conflito com `empresa.id_empresa = 1`, ou existirem registros inconsistentes, parar.
3. Executar `production_migration.sql` por blocos, acompanhando cada resultado.
4. Se um bloco falhar, parar e registrar o erro; não repetir cegamente o arquivo inteiro.
5. Executar `production_post_validation.sql`.
6. Comparar as contagens com o preflight.
7. Testar login e leitura da aplicação antes de liberar o uso normal.

## Bloqueios e indisponibilidade

`CREATE TABLE` e `ALTER TABLE` podem obter metadata locks. Os `UPDATE` podem bloquear linhas e consumir recursos conforme o volume. Não há garantia de transação única para DDL no MySQL/MariaDB; por isso o backup e a execução por blocos são obrigatórios.

Se o banco for grande ou houver tráfego ativo, colocar a aplicação em manutenção reduz risco de dados mudarem durante o preenchimento. No mínimo, impedir cadastros/uploads durante os `UPDATE`.

## Critério de aprovação

- `empresa.id_empresa = 1` existe e representa a Code4U;
- nenhuma tabela possui registros com `id_empresa IS NULL`;
- não existem vínculos pai/filho inconsistentes;
- nenhum usuário aponta para empresa inexistente;
- contagens de dados permanecem iguais;
- tabelas SaaS foram criadas;
- aplicação continua respondendo após a migration.

Não avançar para o isolamento das APIs até todos os critérios serem atendidos.
