-- Consultas e verificações da massa inicial. Não altera dados.
\set ON_ERROR_STOP on
DO $conferencia$
DECLARE r record; seq text; maior bigint; ultimo bigint; chamado boolean;
BEGIN
 IF current_database()<>'ecommerce_livros_entrega_final' THEN
  RAISE EXCEPTION 'Conferência reservada ao banco separado ecommerce_livros_entrega_final.';
 END IF;
 IF (SELECT count(*) FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE')<>28 THEN
  RAISE EXCEPTION 'Quantidade de tabelas diferente das 28 esperadas.';
 END IF;
 IF (SELECT count(*) FROM public.cliente)<4 OR (SELECT count(*) FROM public.livro)<8
 OR (SELECT count(*) FROM public.pedido_compra)<16 THEN RAISE EXCEPTION 'Massa inicial incompleta.'; END IF;
 IF (SELECT count(DISTINCT cliente_id) FROM public.pedido_compra WHERE status='ENTREGUE')<2 THEN
  RAISE EXCEPTION 'São necessários ao menos dois clientes com compras entregues.';
 END IF;
 IF (SELECT count(*) FROM public.feedback_chat)<3 OR (SELECT count(*) FROM public.mensagem_chat)<24 THEN
  RAISE EXCEPTION 'Mensagens ou avaliações históricas da demonstração não foram restauradas.';
 END IF;
 IF EXISTS(SELECT 1 FROM public.feedback_chat f LEFT JOIN public.mensagem_chat m ON m.id=f.mensagem_id WHERE m.id IS NULL) THEN
  RAISE EXCEPTION 'Avaliação sem mensagem de origem.';
 END IF;
 IF EXISTS(SELECT 1 FROM pg_constraint c JOIN pg_namespace n ON n.oid=c.connamespace WHERE n.nspname='public' AND NOT c.convalidated) THEN
  RAISE EXCEPTION 'Há restrição não validada.';
 END IF;
 IF EXISTS(SELECT 1 FROM public.livro l WHERE l.sinopse IS NOT NULL AND NOT EXISTS(SELECT 1 FROM pg_largeobject_metadata m WHERE m.oid=l.sinopse)) THEN
  RAISE EXCEPTION 'Sinopse ausente: objetos grandes não restaurados.';
 END IF;
 IF EXISTS(SELECT 1 FROM public.livro WHERE estoque<0) THEN RAISE EXCEPTION 'Estoque negativo.'; END IF;
 IF EXISTS(SELECT 1 FROM public.cliente WHERE senha NOT LIKE 'pbkdf2$%') THEN RAISE EXCEPTION 'Formato de senha inesperado.'; END IF;
 FOR r IN SELECT table_name,column_name FROM information_schema.columns WHERE table_schema='public' AND is_identity='YES' LOOP
  seq:=pg_get_serial_sequence(format('public.%I',r.table_name),r.column_name);
  EXECUTE format('SELECT coalesce(max(%I),0) FROM public.%I',r.column_name,r.table_name) INTO maior;
  EXECUTE format('SELECT last_value,is_called FROM %s',seq) INTO ultimo,chamado;
  IF ultimo<maior OR (ultimo=maior AND maior>0 AND NOT chamado) THEN
   RAISE EXCEPTION 'Sequência desatualizada: %',seq;
  END IF;
 END LOOP;
END
$conferencia$;

\echo 'Contagens da base (podem crescer após novas operações):'
SELECT 'clientes' AS item,count(*) AS quantidade FROM public.cliente
UNION ALL SELECT 'livros',count(*) FROM public.livro
UNION ALL SELECT 'pedidos',count(*) FROM public.pedido_compra
UNION ALL SELECT 'mensagens_chat',count(*) FROM public.mensagem_chat
UNION ALL SELECT 'avaliacoes_chat',count(*) FROM public.feedback_chat;

\echo 'Históricos distintos dos dois perfis de apresentação:'
SELECT c.nome,l.titulo,sum(i.quantidade) AS unidades_entregues
FROM public.cliente c JOIN public.pedido_compra p ON p.cliente_id=c.id
JOIN public.item_pedido i ON i.pedido_id=p.id JOIN public.livro l ON l.id=i.livro_id
WHERE c.email IN ('ana.chatbot@livraria.example','bruno.chatbot@livraria.example') AND p.status='ENTREGUE'
GROUP BY c.nome,l.titulo ORDER BY c.nome,l.titulo;

\echo 'Gráfico: 10/11/2025 a 15/03/2026, somente ENTREGUE, sem frete:'
WITH vendas AS (
 SELECT date_trunc('month',p.data_hora) AS mes,c.categoria,sum(i.quantidade*i.preco_unitario) AS valor
 FROM public.pedido_compra p JOIN public.item_pedido i ON i.pedido_id=p.id
 JOIN public.item_pedido_categoria c ON c.item_pedido_id=i.id
 WHERE p.status='ENTREGUE' AND p.data_hora>=timestamp '2025-11-10' AND p.data_hora<timestamp '2026-03-16'
 GROUP BY 1,2
)
SELECT to_char(m,'MM/YYYY') AS mes,c.categoria,coalesce(v.valor,0)::numeric(19,2) AS vendas
FROM generate_series(timestamp '2025-11-01',timestamp '2026-03-01',interval '1 month') m
CROSS JOIN (VALUES('História'),('Literatura'),('Tecnologia')) c(categoria)
LEFT JOIN vendas v ON v.mes=m AND v.categoria=c.categoria ORDER BY m,c.categoria;

-- Oráculo da carga inicial. Novas vendas datadas dentro desse período alteram o resultado.
DO $grafico$
DECLARE total numeric;
BEGIN
 SELECT coalesce(sum(i.quantidade*i.preco_unitario),0) INTO total
 FROM public.pedido_compra p JOIN public.item_pedido i ON i.pedido_id=p.id
 WHERE p.status='ENTREGUE' AND p.data_hora>=timestamp '2025-11-10' AND p.data_hora<timestamp '2026-03-16';
 IF total<>198.00 THEN RAISE EXCEPTION 'Histórico inicial do período divergente: R$ %, esperado R$ 198,00.',total; END IF;
END
$grafico$;
