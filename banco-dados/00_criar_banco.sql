-- Cria apenas o banco separado. Não apaga nem recria bancos existentes.
-- Executar conectado ao banco administrativo postgres, fora de transação.
\set ON_ERROR_STOP on
SELECT current_database()='postgres' AS conexao_administrativa \gset
\if :conexao_administrativa
 SELECT 'CREATE DATABASE ecommerce_livros_entrega_final TEMPLATE template0 ENCODING ''UTF8'''
 WHERE NOT EXISTS(SELECT 1 FROM pg_database WHERE datname='ecommerce_livros_entrega_final') \gexec
\else
 \echo 'Conecte ao banco administrativo postgres para criar o destino separado.'
 \quit 3
\endif
