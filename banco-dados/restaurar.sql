-- Coordenador: tabelas, dados e restrições são restaurados na mesma transação.
-- Qualquer erro encerra o psql e desfaz esta restauração.
\set ON_ERROR_STOP on
BEGIN;
\ir 01_tabelas.sql
\ir 02_carga_demonstracao.sql
\ir 03_restricoes_indices.sql
\ir 04_conferir.sql
COMMIT;
\echo 'Estrutura e carga acadêmica restauradas no banco separado.'
