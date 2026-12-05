-- Entrega final LES, 05/12/2026. PostgreSQL 18.
-- Base acadêmica de validação copiada; não é exportação do banco pessoal.
-- Executar por restaurar.sql, em transação única.
\set ON_ERROR_STOP on
-- Proteção: todos os scripts de restauração escrevem somente no banco dedicado abaixo.
DO $protecao$
BEGIN
 IF current_database() <> 'ecommerce_livros_entrega_final' THEN
  RAISE EXCEPTION 'Destino recusado: %. Use apenas ecommerce_livros_entrega_final; o banco atual deve ser preservado.',current_database();
 END IF;
END
$protecao$;
DO $vazio$
DECLARE t record; tem_dados boolean;
BEGIN
 FOR t IN SELECT table_name FROM information_schema.tables WHERE table_schema='public' AND table_type='BASE TABLE' LOOP
  EXECUTE format('SELECT EXISTS(SELECT 1 FROM public.%I)',t.table_name) INTO tem_dados;
  IF tem_dados THEN RAISE EXCEPTION 'A tabela % já contém dados. Carga recusada sem sobrescrever registros.',t.table_name; END IF;
 END LOOP;
END
$vazio$;

--
-- PostgreSQL database dump
--

\restrict ZgWETqmuid9R2HRoqdyMiC4dDBh70IZsnMm9eyQc9aNwIy7Xa1gYC9AXNMQKaNm

-- Dumped from database version 18.6
-- Dumped by pg_dump version 18.6

SET statement_timeout = 0;
SET lock_timeout = 0;
SET idle_in_transaction_session_timeout = 0;
SET transaction_timeout = 0;
SET client_encoding = 'UTF8';
SET standard_conforming_strings = on;
SELECT pg_catalog.set_config('search_path', '', false);
SET check_function_bodies = false;
SET xmloption = content;
SET client_min_messages = warning;
SET row_security = off;

--
-- Data for Name: bandeira_cartao; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.bandeira_cartao (nome) FROM stdin;
Visa
Mastercard
Elo
American Express
Hipercard
\.


--
-- Data for Name: cliente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cliente (id, ativo, cpf, data_nascimento, ddd, email, genero, nome, senha, telefone, tipo_telefone) FROM stdin;
1	t	10000000108	1990-01-01	11	demonstracao.grafico@livraria.example	Feminino	Cliente demonstração de vendas HF	pbkdf2$210000$Pn3Zzmh3zE15px4U52iP0w==$CSOe+y0FH/MrWoUAWggvpEXRx/SbrHCPPJJcJzBXzyU=	999998888	Celular
2	t	10000200107	1995-01-01	11	ana.chatbot@livraria.example	Feminino	Ana Tecnologia	pbkdf2$210000$aVmaPWs/Z9NKCnpFDdo+KQ==$Csrri6S5q2cXRaKedI3AwTHNnVOi5vN+1gaBZZlc8L0=	999998888	Celular
3	t	10000200298	1995-01-01	11	bruno.chatbot@livraria.example	Masculino	Bruno Literatura	pbkdf2$210000$XTwGYA/Yr5WO8qhJLrqVjA==$AgxtcvXPvrn88OPxtznj5y3HEjXl/01Sbb1MpaxguaQ=	999998888	Celular
4	t	11117184153	1995-05-20	11	ensaio.final@livraria.example	Feminino	Cliente do Ensaio Final	pbkdf2$210000$y2NxItq6VBrtZQUqyzGaog==$mZmtQzQOG1GPQR2jIFGSU5Rkf9bcoyIsLs8v2J23fgU=	999998888	Celular
\.


--
-- Data for Name: carrinho_compra; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.carrinho_compra (id, aviso_reserva, bloqueio_ate, apelido, bairro, cep, cidade, estado, logradouro, numero, observacoes, pais, tipo_logradouro, tipo_residencia, expirado, finalizado, ultima_inclusao_em, cliente_id) FROM stdin;
2a87f796-1cb8-4adb-a2b4-fb021cb854ea	\N	2026-12-02 19:53:15.415523	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:15.415523	1
ea6dc2ab-1239-4b4c-b80b-54272e5c0faa	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
b374bf63-26b8-4559-8fe7-412b778e99ec	\N	2026-12-02 19:53:15.986128	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:15.986128	1
e03d596a-40a9-48c3-823f-ae88cfe29493	\N	2026-12-02 19:53:19.707698	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço Acadêmico	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:19.707698	2
bd6b9fe0-2622-4b45-860f-e555ccddc8c9	\N	2026-12-02 19:53:16.420066	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:16.420066	1
89f42422-820c-46e5-a783-7d3cfb840774	\N	2026-12-02 19:53:16.719148	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:16.719148	1
af2efc53-eee7-42d6-831d-0c00807c5422	\N	2026-12-02 19:53:16.95267	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:16.95267	1
5a461a37-fce7-48c2-9ffa-e024cf207347	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
0d45787e-e78c-4541-9d2d-e82047b03a07	\N	2026-12-02 19:53:17.148349	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:17.148349	1
c95b7c78-cba2-4bfa-afef-c2d61c35900a	\N	2026-12-02 19:53:21.052662	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço Acadêmico	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:21.052662	3
992659b8-807c-4436-b496-289201912be7	\N	2026-12-02 19:53:17.34116	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:17.34116	1
72fee7ae-77cc-48c3-8950-380a09db06b1	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	4
542c1229-410a-4d55-a6cd-787c43992aff	\N	2026-12-02 19:53:17.538035	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:17.538035	1
3ad2cf29-ff90-4733-99d3-d2a23a4636f7	\N	2026-12-02 19:53:17.885596	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:17.885596	1
4617ca02-e452-4bcd-87e3-827ed9cef128	\N	2026-12-02 19:53:18.036974	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:18.036974	1
25b57c9f-d0fd-4828-a37e-b85cfdbebab2	\N	2026-12-02 19:53:18.197019	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	f	t	2026-12-02 19:23:18.197019	1
b0c7f68c-406d-4558-b894-7cce4b90d615	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
78eda2c6-2849-4cc6-87b5-aea891fd1aee	\N	2026-12-02 20:09:03.129692	Residencial	Centro	08700000	Mogi das Cruzes	SP	Rua Ensaio Video 1796251117194	123		Brasil	Rua	Casa	f	t	2026-12-02 19:39:03.129692	4
e33ac6e2-675e-421f-9963-d998361cc3aa	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
79435031-c6f9-4ba8-b004-ed97fc028a96	\N	2026-12-02 20:09:31.640753	Residencial	Centro	08700000	Mogi das Cruzes	SP	Rua Ensaio Video 1796251117194	123		Brasil	Rua	Casa	f	t	2026-12-02 19:39:31.640753	4
2be84b72-1b7c-48bb-840c-501efcbb8934	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
d08c3e53-b05e-4090-a2d2-9a446d9655ec	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
bae36a24-6530-4040-9f39-66db0a03bb49	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
a6e3af95-7521-4cc0-ae70-b11c301f508d	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
1652c9d9-f7b3-4b3e-8c0e-062138f7f4ee	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
e110334b-6d56-43f6-b658-fe32079ece57	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
9fea6330-83bb-41ab-a426-10e31db8b8e6	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
d9ed9c4c-c86c-42c7-98b0-1c3067c0a5dc	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
5d477e2f-7e97-486e-8a4a-aed7d4040107	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
192cd468-dc54-4749-bf76-0639a41d339d	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
ff8b5af9-e441-4805-aec8-35dc6e403f80	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
8aab2201-b111-401e-9e22-46f28df1f75f	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
042d3d09-e213-484f-8fec-803d698f9b52	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
ff0f1354-4b2a-4b80-8e50-155f673fde55	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
5dbab6e5-61d9-438a-892e-0c8f1e0472b3	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
6cd0aa16-8aae-459a-90c9-ed0c03eb3d37	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
267186ea-19d9-45d7-acbc-b9988a11bac9	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
be31d356-1ebb-4f1b-ab21-728d2435ca3d	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
4bbdd628-1ed4-4949-9995-669d565a78fe	A reserva expira em cinco minutos ou menos, às 2026-12-02T19:53:17.760662. Conclua a compra antes desse prazo. O prazo de reserva de 30 minutos expirou. Adicione os itens novamente ao carrinho.	2026-12-02 19:53:17.760662	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	t	t	2026-12-02 19:23:17.760662	1
10823b09-fe65-4fd3-bbf3-af25600ae0fc	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
9169d599-8a35-4520-a5d3-cce7a5fb379d	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
746763bf-8eba-4a93-b583-b982499c94b6	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	3
7fbe0133-f03c-4ab6-b32d-9fd3d5d152e1	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	\N	f	f	\N	2
\.


--
-- Data for Name: carrinho_compra_codigos_cupons; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.carrinho_compra_codigos_cupons (carrinho_compra_id, codigos_cupons) FROM stdin;
78eda2c6-2849-4cc6-87b5-aea891fd1aee	DEMO-T20-1
79435031-c6f9-4ba8-b004-ed97fc028a96	TROCA-77ec6049-8a43-4b5d-abc5-fac184d9a311
\.


--
-- Data for Name: cartao_cliente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cartao_cliente (id, bandeira, nome_impresso, numero_protegido, preferencial, ultimos_digitos, cliente_id) FROM stdin;
1	Visa	Ensaio acadêmico	VqpaZzYgTE/aYU9u:pFr1DzfvNQZVbYHlL+juS6DlNK9bhjpCFnFgAWh47Bs=	t	1111	4
2	Mastercard	Ensaio acadêmico	gVkAjUZTI9tHfp71:/v2zIeUtrv0f6dEwJV/+Wtu/u8hmLV0/HcHNzfcko3o=	f	4444	4
3	Visa	Ensaio acadêmico	UuivakfgtB90Y7pS:ELD3WZ7L4FjBmYZK1Uu49nYbTGNKNkbikCUpnH9I+4c=	f	1881	4
\.


--
-- Data for Name: controle_reserva; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.controle_reserva (id) FROM stdin;
1
\.


--
-- Data for Name: cupom; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.cupom (id, codigo, liberado, pedido_origem_id, pedido_utilizacao_id, tipo, utilizado, valor, cliente_id) FROM stdin;
2	DEMO-T30-1	t	\N	\N	TROCA	f	30.00	\N
3	DEMO-T35-1	t	\N	\N	TROCA	f	35.00	\N
4	DEMO-T40-1	t	\N	\N	TROCA	f	40.00	\N
5	DEMO-T50-1	t	\N	\N	TROCA	f	50.00	\N
6	DEMO-T20-2	t	\N	\N	TROCA	f	20.00	\N
7	DEMO-T30-2	t	\N	\N	TROCA	f	30.00	\N
8	DEMO-T35-2	t	\N	\N	TROCA	f	35.00	\N
9	DEMO-T40-2	t	\N	\N	TROCA	f	40.00	\N
10	DEMO-T50-2	t	\N	\N	TROCA	f	50.00	\N
11	DEMO-T20-3	t	\N	\N	TROCA	f	20.00	\N
12	DEMO-T30-3	t	\N	\N	TROCA	f	30.00	\N
13	DEMO-T35-3	t	\N	\N	TROCA	f	35.00	\N
14	DEMO-T40-3	t	\N	\N	TROCA	f	40.00	\N
15	DEMO-T50-3	t	\N	\N	TROCA	f	50.00	\N
16	DEMO-T20-4	t	\N	\N	TROCA	f	20.00	\N
17	DEMO-T30-4	t	\N	\N	TROCA	f	30.00	\N
18	DEMO-T35-4	t	\N	\N	TROCA	f	35.00	\N
19	DEMO-T40-4	t	\N	\N	TROCA	f	40.00	\N
20	DEMO-T50-4	t	\N	\N	TROCA	f	50.00	\N
21	DEMO-T20-5	t	\N	\N	TROCA	f	20.00	\N
22	DEMO-T30-5	t	\N	\N	TROCA	f	30.00	\N
23	DEMO-T35-5	t	\N	\N	TROCA	f	35.00	\N
24	DEMO-T40-5	t	\N	\N	TROCA	f	40.00	\N
25	DEMO-T50-5	t	\N	\N	TROCA	f	50.00	\N
26	DEMO-T20-6	t	\N	\N	TROCA	f	20.00	\N
27	DEMO-T30-6	t	\N	\N	TROCA	f	30.00	\N
28	DEMO-T35-6	t	\N	\N	TROCA	f	35.00	\N
29	DEMO-T40-6	t	\N	\N	TROCA	f	40.00	\N
30	DEMO-T50-6	t	\N	\N	TROCA	f	50.00	\N
31	DEMO-T20-7	t	\N	\N	TROCA	f	20.00	\N
32	DEMO-T30-7	t	\N	\N	TROCA	f	30.00	\N
33	DEMO-T35-7	t	\N	\N	TROCA	f	35.00	\N
34	DEMO-T40-7	t	\N	\N	TROCA	f	40.00	\N
35	DEMO-T50-7	t	\N	\N	TROCA	f	50.00	\N
36	DEMO-T20-8	t	\N	\N	TROCA	f	20.00	\N
37	DEMO-T30-8	t	\N	\N	TROCA	f	30.00	\N
38	DEMO-T35-8	t	\N	\N	TROCA	f	35.00	\N
39	DEMO-T40-8	t	\N	\N	TROCA	f	40.00	\N
40	DEMO-T50-8	t	\N	\N	TROCA	f	50.00	\N
41	DEMO-T20-9	t	\N	\N	TROCA	f	20.00	\N
42	DEMO-T30-9	t	\N	\N	TROCA	f	30.00	\N
43	DEMO-T35-9	t	\N	\N	TROCA	f	35.00	\N
44	DEMO-T40-9	t	\N	\N	TROCA	f	40.00	\N
45	DEMO-T50-9	t	\N	\N	TROCA	f	50.00	\N
46	DEMO-T20-10	t	\N	\N	TROCA	f	20.00	\N
47	DEMO-T30-10	t	\N	\N	TROCA	f	30.00	\N
48	DEMO-T35-10	t	\N	\N	TROCA	f	35.00	\N
49	DEMO-T40-10	t	\N	\N	TROCA	f	40.00	\N
50	DEMO-T50-10	t	\N	\N	TROCA	f	50.00	\N
51	DEMO-T20-11	t	\N	\N	TROCA	f	20.00	\N
52	DEMO-T30-11	t	\N	\N	TROCA	f	30.00	\N
53	DEMO-T35-11	t	\N	\N	TROCA	f	35.00	\N
54	DEMO-T40-11	t	\N	\N	TROCA	f	40.00	\N
55	DEMO-T50-11	t	\N	\N	TROCA	f	50.00	\N
56	DEMO-T20-12	t	\N	\N	TROCA	f	20.00	\N
57	DEMO-T30-12	t	\N	\N	TROCA	f	30.00	\N
58	DEMO-T35-12	t	\N	\N	TROCA	f	35.00	\N
59	DEMO-T40-12	t	\N	\N	TROCA	f	40.00	\N
60	DEMO-T50-12	t	\N	\N	TROCA	f	50.00	\N
61	DEMO-T20-13	t	\N	\N	TROCA	f	20.00	\N
62	DEMO-T30-13	t	\N	\N	TROCA	f	30.00	\N
63	DEMO-T35-13	t	\N	\N	TROCA	f	35.00	\N
64	DEMO-T40-13	t	\N	\N	TROCA	f	40.00	\N
65	DEMO-T50-13	t	\N	\N	TROCA	f	50.00	\N
66	DEMO-T20-14	t	\N	\N	TROCA	f	20.00	\N
67	DEMO-T30-14	t	\N	\N	TROCA	f	30.00	\N
68	DEMO-T35-14	t	\N	\N	TROCA	f	35.00	\N
69	DEMO-T40-14	t	\N	\N	TROCA	f	40.00	\N
70	DEMO-T50-14	t	\N	\N	TROCA	f	50.00	\N
71	DEMO-T20-15	t	\N	\N	TROCA	f	20.00	\N
72	DEMO-T30-15	t	\N	\N	TROCA	f	30.00	\N
73	DEMO-T35-15	t	\N	\N	TROCA	f	35.00	\N
74	DEMO-T40-15	t	\N	\N	TROCA	f	40.00	\N
75	DEMO-T50-15	t	\N	\N	TROCA	f	50.00	\N
76	DEMO-T20-16	t	\N	\N	TROCA	f	20.00	\N
77	DEMO-T30-16	t	\N	\N	TROCA	f	30.00	\N
78	DEMO-T35-16	t	\N	\N	TROCA	f	35.00	\N
79	DEMO-T40-16	t	\N	\N	TROCA	f	40.00	\N
80	DEMO-T50-16	t	\N	\N	TROCA	f	50.00	\N
81	DEMO-T20-17	t	\N	\N	TROCA	f	20.00	\N
82	DEMO-T30-17	t	\N	\N	TROCA	f	30.00	\N
83	DEMO-T35-17	t	\N	\N	TROCA	f	35.00	\N
84	DEMO-T40-17	t	\N	\N	TROCA	f	40.00	\N
85	DEMO-T50-17	t	\N	\N	TROCA	f	50.00	\N
86	DEMO-T20-18	t	\N	\N	TROCA	f	20.00	\N
87	DEMO-T30-18	t	\N	\N	TROCA	f	30.00	\N
88	DEMO-T35-18	t	\N	\N	TROCA	f	35.00	\N
89	DEMO-T40-18	t	\N	\N	TROCA	f	40.00	\N
90	DEMO-T50-18	t	\N	\N	TROCA	f	50.00	\N
91	DEMO-T20-19	t	\N	\N	TROCA	f	20.00	\N
92	DEMO-T30-19	t	\N	\N	TROCA	f	30.00	\N
93	DEMO-T35-19	t	\N	\N	TROCA	f	35.00	\N
94	DEMO-T40-19	t	\N	\N	TROCA	f	40.00	\N
95	DEMO-T50-19	t	\N	\N	TROCA	f	50.00	\N
96	DEMO-T20-20	t	\N	\N	TROCA	f	20.00	\N
97	DEMO-T30-20	t	\N	\N	TROCA	f	30.00	\N
98	DEMO-T35-20	t	\N	\N	TROCA	f	35.00	\N
99	DEMO-T40-20	t	\N	\N	TROCA	f	40.00	\N
100	DEMO-T50-20	t	\N	\N	TROCA	f	50.00	\N
101	DEMO-T20-21	t	\N	\N	TROCA	f	20.00	\N
102	DEMO-T30-21	t	\N	\N	TROCA	f	30.00	\N
103	DEMO-T35-21	t	\N	\N	TROCA	f	35.00	\N
104	DEMO-T40-21	t	\N	\N	TROCA	f	40.00	\N
105	DEMO-T50-21	t	\N	\N	TROCA	f	50.00	\N
106	DEMO-T20-22	t	\N	\N	TROCA	f	20.00	\N
107	DEMO-T30-22	t	\N	\N	TROCA	f	30.00	\N
108	DEMO-T35-22	t	\N	\N	TROCA	f	35.00	\N
109	DEMO-T40-22	t	\N	\N	TROCA	f	40.00	\N
110	DEMO-T50-22	t	\N	\N	TROCA	f	50.00	\N
111	DEMO-T20-23	t	\N	\N	TROCA	f	20.00	\N
112	DEMO-T30-23	t	\N	\N	TROCA	f	30.00	\N
113	DEMO-T35-23	t	\N	\N	TROCA	f	35.00	\N
114	DEMO-T40-23	t	\N	\N	TROCA	f	40.00	\N
115	DEMO-T50-23	t	\N	\N	TROCA	f	50.00	\N
116	DEMO-T20-24	t	\N	\N	TROCA	f	20.00	\N
117	DEMO-T30-24	t	\N	\N	TROCA	f	30.00	\N
118	DEMO-T35-24	t	\N	\N	TROCA	f	35.00	\N
119	DEMO-T40-24	t	\N	\N	TROCA	f	40.00	\N
120	DEMO-T50-24	t	\N	\N	TROCA	f	50.00	\N
121	DEMO-T20-25	t	\N	\N	TROCA	f	20.00	\N
122	DEMO-T30-25	t	\N	\N	TROCA	f	30.00	\N
123	DEMO-T35-25	t	\N	\N	TROCA	f	35.00	\N
124	DEMO-T40-25	t	\N	\N	TROCA	f	40.00	\N
125	DEMO-T50-25	t	\N	\N	TROCA	f	50.00	\N
126	DEMO-T20-26	t	\N	\N	TROCA	f	20.00	\N
127	DEMO-T30-26	t	\N	\N	TROCA	f	30.00	\N
128	DEMO-T35-26	t	\N	\N	TROCA	f	35.00	\N
129	DEMO-T40-26	t	\N	\N	TROCA	f	40.00	\N
130	DEMO-T50-26	t	\N	\N	TROCA	f	50.00	\N
131	DEMO-T20-27	t	\N	\N	TROCA	f	20.00	\N
132	DEMO-T30-27	t	\N	\N	TROCA	f	30.00	\N
133	DEMO-T35-27	t	\N	\N	TROCA	f	35.00	\N
134	DEMO-T40-27	t	\N	\N	TROCA	f	40.00	\N
135	DEMO-T50-27	t	\N	\N	TROCA	f	50.00	\N
136	DEMO-T20-28	t	\N	\N	TROCA	f	20.00	\N
137	DEMO-T30-28	t	\N	\N	TROCA	f	30.00	\N
138	DEMO-T35-28	t	\N	\N	TROCA	f	35.00	\N
139	DEMO-T40-28	t	\N	\N	TROCA	f	40.00	\N
140	DEMO-T50-28	t	\N	\N	TROCA	f	50.00	\N
141	DEMO-T20-29	t	\N	\N	TROCA	f	20.00	\N
142	DEMO-T30-29	t	\N	\N	TROCA	f	30.00	\N
143	DEMO-T35-29	t	\N	\N	TROCA	f	35.00	\N
144	DEMO-T40-29	t	\N	\N	TROCA	f	40.00	\N
145	DEMO-T50-29	t	\N	\N	TROCA	f	50.00	\N
146	DEMO-T20-30	t	\N	\N	TROCA	f	20.00	\N
147	DEMO-T30-30	t	\N	\N	TROCA	f	30.00	\N
148	DEMO-T35-30	t	\N	\N	TROCA	f	35.00	\N
149	DEMO-T40-30	t	\N	\N	TROCA	f	40.00	\N
150	DEMO-T50-30	t	\N	\N	TROCA	f	50.00	\N
151	DEMO-T20-31	t	\N	\N	TROCA	f	20.00	\N
152	DEMO-T30-31	t	\N	\N	TROCA	f	30.00	\N
153	DEMO-T35-31	t	\N	\N	TROCA	f	35.00	\N
154	DEMO-T40-31	t	\N	\N	TROCA	f	40.00	\N
155	DEMO-T50-31	t	\N	\N	TROCA	f	50.00	\N
156	DEMO-T20-32	t	\N	\N	TROCA	f	20.00	\N
157	DEMO-T30-32	t	\N	\N	TROCA	f	30.00	\N
158	DEMO-T35-32	t	\N	\N	TROCA	f	35.00	\N
159	DEMO-T40-32	t	\N	\N	TROCA	f	40.00	\N
160	DEMO-T50-32	t	\N	\N	TROCA	f	50.00	\N
161	DEMO-T20-33	t	\N	\N	TROCA	f	20.00	\N
162	DEMO-T30-33	t	\N	\N	TROCA	f	30.00	\N
163	DEMO-T35-33	t	\N	\N	TROCA	f	35.00	\N
164	DEMO-T40-33	t	\N	\N	TROCA	f	40.00	\N
165	DEMO-T50-33	t	\N	\N	TROCA	f	50.00	\N
166	DEMO-T20-34	t	\N	\N	TROCA	f	20.00	\N
167	DEMO-T30-34	t	\N	\N	TROCA	f	30.00	\N
168	DEMO-T35-34	t	\N	\N	TROCA	f	35.00	\N
169	DEMO-T40-34	t	\N	\N	TROCA	f	40.00	\N
170	DEMO-T50-34	t	\N	\N	TROCA	f	50.00	\N
171	DEMO-T20-35	t	\N	\N	TROCA	f	20.00	\N
172	DEMO-T30-35	t	\N	\N	TROCA	f	30.00	\N
173	DEMO-T35-35	t	\N	\N	TROCA	f	35.00	\N
174	DEMO-T40-35	t	\N	\N	TROCA	f	40.00	\N
175	DEMO-T50-35	t	\N	\N	TROCA	f	50.00	\N
176	DEMO-T20-36	t	\N	\N	TROCA	f	20.00	\N
177	DEMO-T30-36	t	\N	\N	TROCA	f	30.00	\N
178	DEMO-T35-36	t	\N	\N	TROCA	f	35.00	\N
179	DEMO-T40-36	t	\N	\N	TROCA	f	40.00	\N
180	DEMO-T50-36	t	\N	\N	TROCA	f	50.00	\N
181	DEMO-T20-37	t	\N	\N	TROCA	f	20.00	\N
182	DEMO-T30-37	t	\N	\N	TROCA	f	30.00	\N
183	DEMO-T35-37	t	\N	\N	TROCA	f	35.00	\N
184	DEMO-T40-37	t	\N	\N	TROCA	f	40.00	\N
185	DEMO-T50-37	t	\N	\N	TROCA	f	50.00	\N
186	DEMO-T20-38	t	\N	\N	TROCA	f	20.00	\N
187	DEMO-T30-38	t	\N	\N	TROCA	f	30.00	\N
188	DEMO-T35-38	t	\N	\N	TROCA	f	35.00	\N
189	DEMO-T40-38	t	\N	\N	TROCA	f	40.00	\N
190	DEMO-T50-38	t	\N	\N	TROCA	f	50.00	\N
191	DEMO-T20-39	t	\N	\N	TROCA	f	20.00	\N
192	DEMO-T30-39	t	\N	\N	TROCA	f	30.00	\N
193	DEMO-T35-39	t	\N	\N	TROCA	f	35.00	\N
194	DEMO-T40-39	t	\N	\N	TROCA	f	40.00	\N
195	DEMO-T50-39	t	\N	\N	TROCA	f	50.00	\N
196	DEMO-T20-40	t	\N	\N	TROCA	f	20.00	\N
197	DEMO-T30-40	t	\N	\N	TROCA	f	30.00	\N
198	DEMO-T35-40	t	\N	\N	TROCA	f	35.00	\N
199	DEMO-T40-40	t	\N	\N	TROCA	f	40.00	\N
200	DEMO-T50-40	t	\N	\N	TROCA	f	50.00	\N
201	DEMO-T20-41	t	\N	\N	TROCA	f	20.00	\N
202	DEMO-T30-41	t	\N	\N	TROCA	f	30.00	\N
203	DEMO-T35-41	t	\N	\N	TROCA	f	35.00	\N
204	DEMO-T40-41	t	\N	\N	TROCA	f	40.00	\N
205	DEMO-T50-41	t	\N	\N	TROCA	f	50.00	\N
206	DEMO-T20-42	t	\N	\N	TROCA	f	20.00	\N
207	DEMO-T30-42	t	\N	\N	TROCA	f	30.00	\N
208	DEMO-T35-42	t	\N	\N	TROCA	f	35.00	\N
209	DEMO-T40-42	t	\N	\N	TROCA	f	40.00	\N
210	DEMO-T50-42	t	\N	\N	TROCA	f	50.00	\N
211	DEMO-T20-43	t	\N	\N	TROCA	f	20.00	\N
212	DEMO-T30-43	t	\N	\N	TROCA	f	30.00	\N
213	DEMO-T35-43	t	\N	\N	TROCA	f	35.00	\N
214	DEMO-T40-43	t	\N	\N	TROCA	f	40.00	\N
215	DEMO-T50-43	t	\N	\N	TROCA	f	50.00	\N
216	DEMO-T20-44	t	\N	\N	TROCA	f	20.00	\N
217	DEMO-T30-44	t	\N	\N	TROCA	f	30.00	\N
218	DEMO-T35-44	t	\N	\N	TROCA	f	35.00	\N
219	DEMO-T40-44	t	\N	\N	TROCA	f	40.00	\N
220	DEMO-T50-44	t	\N	\N	TROCA	f	50.00	\N
221	DEMO-T20-45	t	\N	\N	TROCA	f	20.00	\N
222	DEMO-T30-45	t	\N	\N	TROCA	f	30.00	\N
223	DEMO-T35-45	t	\N	\N	TROCA	f	35.00	\N
224	DEMO-T40-45	t	\N	\N	TROCA	f	40.00	\N
225	DEMO-T50-45	t	\N	\N	TROCA	f	50.00	\N
226	DEMO-T20-46	t	\N	\N	TROCA	f	20.00	\N
227	DEMO-T30-46	t	\N	\N	TROCA	f	30.00	\N
228	DEMO-T35-46	t	\N	\N	TROCA	f	35.00	\N
229	DEMO-T40-46	t	\N	\N	TROCA	f	40.00	\N
230	DEMO-T50-46	t	\N	\N	TROCA	f	50.00	\N
231	DEMO-T20-47	t	\N	\N	TROCA	f	20.00	\N
232	DEMO-T30-47	t	\N	\N	TROCA	f	30.00	\N
233	DEMO-T35-47	t	\N	\N	TROCA	f	35.00	\N
234	DEMO-T40-47	t	\N	\N	TROCA	f	40.00	\N
235	DEMO-T50-47	t	\N	\N	TROCA	f	50.00	\N
236	DEMO-T20-48	t	\N	\N	TROCA	f	20.00	\N
237	DEMO-T30-48	t	\N	\N	TROCA	f	30.00	\N
238	DEMO-T35-48	t	\N	\N	TROCA	f	35.00	\N
239	DEMO-T40-48	t	\N	\N	TROCA	f	40.00	\N
240	DEMO-T50-48	t	\N	\N	TROCA	f	50.00	\N
241	DEMO-T20-49	t	\N	\N	TROCA	f	20.00	\N
242	DEMO-T30-49	t	\N	\N	TROCA	f	30.00	\N
243	DEMO-T35-49	t	\N	\N	TROCA	f	35.00	\N
244	DEMO-T40-49	t	\N	\N	TROCA	f	40.00	\N
245	DEMO-T50-49	t	\N	\N	TROCA	f	50.00	\N
246	DEMO-T20-50	t	\N	\N	TROCA	f	20.00	\N
247	DEMO-T30-50	t	\N	\N	TROCA	f	30.00	\N
248	DEMO-T35-50	t	\N	\N	TROCA	f	35.00	\N
249	DEMO-T40-50	t	\N	\N	TROCA	f	40.00	\N
250	DEMO-T50-50	t	\N	\N	TROCA	f	50.00	\N
251	DEMO-P5	t	\N	\N	PROMOCIONAL	f	5.00	\N
252	DEMO-P3	t	\N	\N	PROMOCIONAL	f	3.00	\N
1	DEMO-T20-1	t	\N	15	TROCA	t	20.00	\N
253	TROCA-77ec6049-8a43-4b5d-abc5-fac184d9a311	t	15	16	TROCA	t	96.00	4
254	TROCA-497dbf1f-e85e-4f4e-aebe-a93cf4467a49	t	16	\N	TROCA	f	51.10	4
\.


--
-- Data for Name: endereco_cliente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.endereco_cliente (id, apelido, bairro, cep, cidade, cobranca, entrega, estado, logradouro, numero, observacoes, pais, residencial, tipo_logradouro, tipo_residencia, cliente_id) FROM stdin;
1	Casa demonstração	Centro	08700000	Mogi das Cruzes	t	t	SP	Endereço de Demonstração	100		Brasil	t	Rua	Casa	1
2	Casa demonstração	Centro	08700000	Mogi das Cruzes	t	t	SP	Endereço Acadêmico	100		Brasil	t	Rua	Casa	2
3	Casa demonstração	Centro	08700000	Mogi das Cruzes	t	t	SP	Endereço Acadêmico	100		Brasil	t	Rua	Casa	3
4	Residencial	Centro	08700000	Mogi das Cruzes	t	t	SP	Rua Ensaio Video 1796251117194	123		Brasil	t	Rua	Casa	4
\.


--
-- Data for Name: fornecedor; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.fornecedor (nome) FROM stdin;
Distribuidora HF
\.


--
-- Data for Name: grupo_precificacao; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.grupo_precificacao (nome, margem) FROM stdin;
Padrao	20.00
Especial	30.00
\.


--
-- Data for Name: livro; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.livro (id, altura, ano, ativo, autor, codigo_barras, edicao, editora, estoque, isbn, largura, maior_custo, paginas, peso, profundidade, sinopse, titulo, grupo_nome) FROM stdin;
2	21.00	2026	t	Autor de demonstração HF	9786501000022	1	Editora Demonstração HF	95	9786501000022	14.00	15.00	160	0.50	2.00	25291	Fundamentos de Tecnologia (Demonstração)	Padrao
3	21.00	2026	t	Autor de demonstração HF	9786501000039	1	Editora Demonstração HF	97	9786501000039	14.00	20.00	160	0.50	2.00	25328	Percursos da História (Demonstração)	Padrao
1	21.00	2026	t	Autor de demonstração HF	9786501000015	1	Editora Demonstração HF	88	9786501000015	14.00	10.00	160	0.50	2.00	25475	Horizontes da Literatura (Demonstração)	Padrao
4	23.00	2023	t	Eric Matthes	9788575228432	3	Novatec	13	9788575228432	16.00	140.83	624	0.50	2.00	26215	Curso Intensivo de Python	Padrao
6	23.00	2009	t	George Orwell	9788535914849	1	Companhia das Letras	13	9788535914849	16.00	39.92	416	0.50	2.00	26217	1984	Padrao
8	23.00	2020	t	Yuval Noah Harari	9788535933925	1	Companhia das Letras	14	9788535933925	16.00	108.25	472	0.50	2.00	26219	Sapiens (Nova edição)	Padrao
5	23.00	2026	t	Aditya Y. Bhargava	9788575229293	2	Novatec	12	9788575229293	16.00	80.00	328	0.50	2.00	26238	Entendendo Algoritmos	Padrao
7	23.00	2007	t	George Orwell	9788535909555	1	Companhia das Letras	12	9788535909555	16.00	29.08	152	0.50	2.00	26275	A revolução dos bichos	Padrao
\.


--
-- Data for Name: entrada_estoque; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.entrada_estoque (id, custo, data_entrada, quantidade, fornecedor_nome, livro_id) FROM stdin;
1	10.00	2026-01-01	100	Distribuidora HF	1
2	15.00	2026-01-01	100	Distribuidora HF	2
3	20.00	2026-01-01	100	Distribuidora HF	3
4	140.83	2026-12-02	15	Distribuidora HF	4
5	80.00	2026-12-02	15	Distribuidora HF	5
6	39.92	2026-12-02	15	Distribuidora HF	6
7	29.08	2026-12-02	15	Distribuidora HF	7
8	108.25	2026-12-02	15	Distribuidora HF	8
9	80.00	2026-12-02	1	Distribuidora HF	5
\.


--
-- Data for Name: mensagem_chat; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.mensagem_chat (id, contexto, data_hora, modelo, pergunta, resposta, cliente_id) FROM stdin;
1	{"cliente":"cliente-2","preferencias":[],"interesses":"","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:41:14.075361	livraria-hf-v1	Qual é o autor de Entendendo Algoritmos?	O autor de “Entendendo Algoritmos” é Aditya Y. Bhargava.	2
2	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:41:37.620433	livraria-hf-v1	Considerando minhas compras entregues e minha preferência por Tecnologia, recomende um livro do catálogo que eu ainda não comprei para aprender algoritmos. Informe também qual livro eu já tenho.	Sugestão: “Entendendo Algoritmos”, de Aditya Y. Bhargava. Sinopse do catálogo: Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes. Este livro ainda não consta nas suas compras entregues.\n\nCompras entregues registradas: “Curso Intensivo de Python”	2
3	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-02 19:41:54.308596	livraria-hf-v1	Recomende um livro de Literatura que eu ainda não comprei. Considere minhas compras entregues.	Sugestão: “A revolução dos bichos”, de George Orwell. Sinopse do catálogo: Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade. Este livro ainda não consta nas suas compras entregues.\n\nCompras entregues registradas: “1984”	3
4	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:42:06.735185	livraria-hf-v1	Liste somente os livros da categoria Tecnologia disponíveis no catálogo.	Não posso atender a esse pedido com o catálogo atual: o título, produto ou característica solicitada não está disponível nele. Posso ajudar a encontrar uma leitura entre os livros que a livraria oferece.	2
5	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-02 19:42:22.906363	livraria-hf-v1	Qual é o tema do livro 1984, de George Orwell? Sem spoilers.	O tema central de “1984”, de George Orwell, aborda questões como liberdade contra totalitarismo, controle da linguagem e memória, além de reflexões sobre realidade versus imaginário na sociedade controlada.	3
6	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:42:42.975489	livraria-hf-v1	Que temas devo estudar para compreender algoritmos? Sugira uma sequência curta de leitura e estudo.	Sequência sugerida de assuntos presentes nas sinopses do catálogo:\n1) ordenação\n2) recursão\n3) tabelas hash	2
7	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:42:57.761279	livraria-hf-v1	Quem escreveu Curso Intensivo de Python?	Curso Intensivo de Python foi escrito por Eric Matthes.	2
8	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-02 19:43:08.432773	livraria-hf-v1	Quem escreveu 1984?	Não posso atender a esse pedido com o catálogo atual: o título, produto ou característica solicitada não está disponível nele. Posso ajudar a encontrar uma leitura entre os livros que a livraria oferece.	3
9	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:47:50.737083	livraria-hf-v1	Qual é o autor de Entendendo Algoritmos?	O autor de “Entendendo Algoritmos” é Aditya Y. Bhargava.	2
10	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:48:10.854187	livraria-hf-v1	Considerando minhas compras entregues e minha preferência por Tecnologia, recomende um livro do catálogo que eu ainda não comprei para aprender algoritmos. Informe também qual livro eu já tenho.	Sugestão: “Entendendo Algoritmos”, de Aditya Y. Bhargava. Sinopse do catálogo: Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes. Este livro ainda não consta nas suas compras entregues.\n\nCompras entregues registradas: “Curso Intensivo de Python”	2
11	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-02 19:48:25.564631	livraria-hf-v1	Recomende um livro de Literatura que eu ainda não comprei. Considere minhas compras entregues.	Não posso atender a esse pedido com o catálogo atual: o título, produto ou característica solicitada não está disponível nele. Posso ajudar a encontrar uma leitura entre os livros que a livraria oferece.	3
12	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:48:46.408857	livraria-hf-v1	Liste somente os livros da categoria Tecnologia disponíveis no catálogo.	Livros encontrados no catálogo:\n• “Fundamentos de Tecnologia (Demonstração)”, de Autor de demonstração HF — R$ 18.00\n• “Curso Intensivo de Python”, de Eric Matthes — R$ 169.00\n• “Entendendo Algoritmos”, de Aditya Y. Bhargava — R$ 96.00	2
13	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-02 19:48:56.456391	livraria-hf-v1	Qual é o tema do livro 1984, de George Orwell? Sem spoilers.	Não posso atender a esse pedido com o catálogo atual: o título, produto ou característica solicitada não está disponível nele. Posso ajudar a encontrar uma leitura entre os livros que a livraria oferece.	3
14	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:49:31.491623	livraria-hf-v1	Que temas devo estudar para compreender algoritmos? Sugira uma sequência curta de leitura e estudo.	Sequência sugerida de assuntos presentes nas sinopses do catálogo:\n1) ordenação\n2) recursão\n3) tabelas hash	2
15	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-02 19:49:47.699111	livraria-hf-v1	Quem escreveu Curso Intensivo de Python?	Curso Intensivo de Python foi escrito por Eric Matthes.	2
16	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-02 19:50:05.226456	livraria-hf-v1	Quem escreveu 1984?	1984 foi escrito por George Orwell.	3
17	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-03 01:04:43.957971	livraria-hf-v1	Qual é o autor de Entendendo Algoritmos?	O autor de “Entendendo Algoritmos” é Aditya Y. Bhargava.	2
18	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-03 01:05:07.268501	livraria-hf-v1	Considerando minhas compras entregues e minha preferência por Tecnologia, recomende um livro do catálogo que eu ainda não comprei para aprender algoritmos. Informe também qual livro eu já tenho.	Sugestão: “Entendendo Algoritmos”, de Aditya Y. Bhargava. Sinopse do catálogo: Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes. Este livro ainda não consta nas suas compras entregues.\n\nCompras entregues registradas: “Curso Intensivo de Python”	2
19	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-03 01:05:25.29966	livraria-hf-v1	Recomende um livro de Literatura que eu ainda não comprei. Considere minhas compras entregues.	Sugestão: “A revolução dos bichos”, de George Orwell. Sinopse do catálogo: Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade. Este livro ainda não consta nas suas compras entregues.\n\nCompras entregues registradas: “1984”	3
22	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-03 01:06:26.809571	livraria-hf-v1	Que temas devo estudar para compreender algoritmos? Sugira uma sequência curta de leitura e estudo.	Sequência sugerida de assuntos presentes nas sinopses do catálogo:\n1) ordenação\n2) recursão\n3) tabelas hash	2
20	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-03 01:05:46.640305	livraria-hf-v1	Liste somente os livros da categoria Tecnologia disponíveis no catálogo.	Livros encontrados no catálogo:\n• “Fundamentos de Tecnologia (Demonstração)”, de Autor de demonstração HF — R$ 18.00\n• “Curso Intensivo de Python”, de Eric Matthes — R$ 169.00\n• “Entendendo Algoritmos”, de Aditya Y. Bhargava — R$ 96.00	2
21	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-03 01:06:07.598897	livraria-hf-v1	Qual é o tema do livro 1984, de George Orwell? Sem spoilers.	O tema central do livro “1984”, de George Orwell, aborda questões como liberdade contra totalitarismo, controle da linguagem e memória, além de reflexões sobre realidade versus imaginário na sociedade controlada.	3
23	{"cliente":"cliente-2","preferencias":["Tecnologia"],"interesses":"Quero aprender programação e algoritmos.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":13,"livroId":4,"titulo":"Curso Intensivo de Python","categorias":["Tecnologia"],"quantidade":1}]}	2026-12-03 01:06:42.621624	livraria-hf-v1	Quem escreveu Curso Intensivo de Python?	Curso Intensivo de Python foi escrito por Eric Matthes.	2
24	{"cliente":"cliente-3","preferencias":["Literatura"],"interesses":"Gosto de literatura e críticas ao poder.","catalogo":[{"id":2,"titulo":"Fundamentos de Tecnologia (Demonstração)","autor":"Autor de demonstração HF","categorias":["Tecnologia"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":18.00,"estoqueFisico":95},{"id":3,"titulo":"Percursos da História (Demonstração)","autor":"Autor de demonstração HF","categorias":["História"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":24.00,"estoqueFisico":97},{"id":1,"titulo":"Horizontes da Literatura (Demonstração)","autor":"Autor de demonstração HF","categorias":["Literatura"],"sinopse":"Livro fictício para demonstração acadêmica do histórico de vendas.","preco":12.00,"estoqueFisico":88},{"id":4,"titulo":"Curso Intensivo de Python","autor":"Eric Matthes","categorias":["Tecnologia"],"sinopse":"Introdução prática à programação em Python. Trabalha variáveis, listas, classes e testes, com projetos de jogos, visualização de dados e aplicações web.","preco":169.00,"estoqueFisico":13},{"id":6,"titulo":"1984","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Romance distópico sobre Winston Smith em uma sociedade de vigilância, controle da linguagem e manipulação da memória. Discute liberdade, verdade e totalitarismo.","preco":47.90,"estoqueFisico":13},{"id":8,"titulo":"Sapiens (Nova edição)","autor":"Yuval Noah Harari","categorias":["História"],"sinopse":"Panorama da história humana, das sociedades de caçadores-coletores à agricultura, aos impérios e à ciência. Explora cooperação, crenças e transformações sociais.","preco":129.90,"estoqueFisico":14},{"id":5,"titulo":"Entendendo Algoritmos","autor":"Aditya Y. Bhargava","categorias":["Tecnologia"],"sinopse":"Guia ilustrado de busca, ordenação, recursão, tabelas hash, árvores e grafos. Apresenta análise de eficiência e exemplos em Python para iniciantes.","preco":96.00,"estoqueFisico":12},{"id":7,"titulo":"A revolução dos bichos","autor":"George Orwell","categorias":["Literatura"],"sinopse":"Fábula política em que animais tomam uma fazenda e os novos líderes reproduzem a opressão. Aborda poder, propaganda e desigualdade.","preco":34.90,"estoqueFisico":12}],"comprasEntregues":[{"pedidoId":14,"livroId":6,"titulo":"1984","categorias":["Literatura"],"quantidade":1}]}	2026-12-03 01:07:00.165273	livraria-hf-v1	Quem escreveu 1984?	1984 foi escrito por George Orwell.	3
\.


--
-- Data for Name: feedback_chat; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.feedback_chat (mensagem_id, correcao, data_hora, util) FROM stdin;
7	Avaliação técnica automatizada para demonstrar revisão; não representa aprovação humana da resposta.	2026-12-02 19:42:58.917569	f
15	Avaliação técnica automatizada para demonstrar revisão; não representa aprovação humana da resposta.	2026-12-02 19:49:49.02125	f
23	Avaliação técnica automatizada para demonstrar revisão; não representa aprovação humana da resposta.	2026-12-03 01:06:44.251059	f
\.


--
-- Data for Name: item_carrinho; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.item_carrinho (id, motivo_retirada, quantidade, reserva_ativa, retirado, retirado_em, carrinho_id, livro_id) FROM stdin;
1	\N	2	f	f	\N	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	1
2	\N	2	f	f	\N	b374bf63-26b8-4559-8fe7-412b778e99ec	2
3	\N	4	f	f	\N	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	1
4	\N	1	f	f	\N	89f42422-820c-46e5-a783-7d3cfb840774	3
5	\N	1	f	f	\N	af2efc53-eee7-42d6-831d-0c00807c5422	1
6	\N	3	f	f	\N	0d45787e-e78c-4541-9d2d-e82047b03a07	2
7	\N	2	f	f	\N	992659b8-807c-4436-b496-289201912be7	3
8	\N	2	f	f	\N	542c1229-410a-4d55-a6cd-787c43992aff	1
10	Compra reprovada: produto desbloqueado e mantido em estoque (RN0028).	1	f	t	2026-12-02 19:23:17.985393	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	2
11	\N	2	f	f	\N	4617ca02-e452-4bcd-87e3-827ed9cef128	1
12	\N	1	f	f	\N	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	1
13	\N	1	f	f	\N	e03d596a-40a9-48c3-823f-ae88cfe29493	4
14	\N	1	f	f	\N	c95b7c78-cba2-4bfa-afef-c2d61c35900a	6
15	\N	4	f	f	\N	78eda2c6-2849-4cc6-87b5-aea891fd1aee	5
16	\N	2	f	f	\N	78eda2c6-2849-4cc6-87b5-aea891fd1aee	7
17	\N	1	f	f	\N	78eda2c6-2849-4cc6-87b5-aea891fd1aee	8
18	\N	1	f	f	\N	78eda2c6-2849-4cc6-87b5-aea891fd1aee	4
19	\N	1	f	f	\N	78eda2c6-2849-4cc6-87b5-aea891fd1aee	6
20	\N	1	f	f	\N	79435031-c6f9-4ba8-b004-ed97fc028a96	7
9	O prazo de reserva de 30 minutos expirou. Adicione os itens novamente ao carrinho.	3	f	t	2026-12-03 01:02:47.567618	4bbdd628-1ed4-4949-9995-669d565a78fe	1
\.


--
-- Data for Name: pedido_compra; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pedido_compra (id, carrinho_id, credito_gerado, data_hora, despachado_em, apelido, bairro, cep, cidade, estado, logradouro, numero, observacoes, pais, tipo_logradouro, tipo_residencia, entregue_em, estoque_baixado, frete, mensagem_validacao, origem_validacao, reserva_expirada, status, subtotal, total, validado_em, valor_cupons, cliente_id, cupom_gerado_id) FROM stdin;
1	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	0.00	2026-01-05 10:00:00	2026-01-06 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	2026-01-08 10:00:00	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	24.00	34.00	2026-01-05 11:00:00	0.00	1	\N
2	b374bf63-26b8-4559-8fe7-412b778e99ec	0.00	2026-01-20 10:00:00	2026-01-21 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	2026-01-23 10:00:00	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	36.00	46.00	2026-01-20 11:00:00	0.00	1	\N
3	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	0.00	2026-02-10 10:00:00	2026-02-11 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	2026-02-13 10:00:00	t	12.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	48.00	60.00	2026-02-10 11:00:00	0.00	1	\N
4	89f42422-820c-46e5-a783-7d3cfb840774	0.00	2026-02-20 10:00:00	2026-02-21 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	2026-02-23 10:00:00	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	24.00	34.00	2026-02-20 11:00:00	0.00	1	\N
5	af2efc53-eee7-42d6-831d-0c00807c5422	0.00	2026-03-05 10:00:00	2026-03-06 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	2026-03-08 10:00:00	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	12.00	22.00	2026-03-05 11:00:00	0.00	1	\N
6	0d45787e-e78c-4541-9d2d-e82047b03a07	0.00	2026-03-12 10:00:00	2026-03-13 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	2026-03-15 10:00:00	t	12.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	54.00	66.00	2026-03-12 11:00:00	0.00	1	\N
7	992659b8-807c-4436-b496-289201912be7	0.00	2026-03-20 10:00:00	2026-03-21 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	2026-03-23 10:00:00	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	48.00	58.00	2026-03-20 11:00:00	0.00	1	\N
8	542c1229-410a-4d55-a6cd-787c43992aff	0.00	2026-10-15 10:00:00	2026-10-16 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	2026-10-18 10:00:00	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	24.00	34.00	2026-10-15 11:00:00	0.00	1	\N
10	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	0.00	2026-10-21 10:00:00	\N	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	\N	f	10.00	Pagamento recusado pela operadora. Estoque preservado.	OPERADORA SIMULADA — ambiente acadêmico	f	REPROVADA	18.00	28.00	2026-10-21 11:00:00	0.00	1	\N
11	4617ca02-e452-4bcd-87e3-827ed9cef128	0.00	2026-10-22 10:00:00	\N	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	\N	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	APROVADA	24.00	34.00	2026-10-22 11:00:00	0.00	1	\N
12	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	0.00	2026-10-23 10:00:00	2026-10-24 10:00:00	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	\N	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	EM TRANSPORTE	12.00	22.00	2026-10-23 11:00:00	0.00	1	\N
13	e03d596a-40a9-48c3-823f-ae88cfe29493	0.00	2026-12-02 19:23:19.7355	2026-12-02 19:23:19.79525	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço Acadêmico	100		Brasil	Rua	Casa	2026-12-02 19:23:19.804444	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	169.00	179.00	2026-12-02 19:23:19.777298	0.00	2	\N
14	c95b7c78-cba2-4bfa-afef-c2d61c35900a	0.00	2026-12-02 19:23:21.090751	2026-12-02 19:23:21.13185	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço Acadêmico	100		Brasil	Rua	Casa	2026-12-02 19:23:21.140088	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	47.90	57.90	2026-12-02 19:23:21.117951	0.00	3	\N
15	78eda2c6-2849-4cc6-87b5-aea891fd1aee	0.00	2026-12-02 19:39:19.655857	2026-12-02 19:39:24.917977	Residencial	Centro	08700000	Mogi das Cruzes	SP	Rua Ensaio Video 1796251117194	123		Brasil	Rua	Casa	2026-12-02 19:39:26.062155	t	18.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	OPERADORA SIMULADA — ambiente acadêmico	f	ENTREGUE	800.60	818.60	2026-12-02 19:39:23.629177	20.00	4	\N
16	79435031-c6f9-4ba8-b004-ed97fc028a96	51.10	2026-12-02 19:39:35.678937	\N	Residencial	Centro	08700000	Mogi das Cruzes	SP	Rua Ensaio Video 1796251117194	123		Brasil	Rua	Casa	\N	t	10.00	Todas as formas de pagamento foram validadas. Baixa de estoque registrada.	Validação dos cupons	f	APROVADA	34.90	44.90	2026-12-02 19:39:36.542555	96.00	4	254
9	4bbdd628-1ed4-4949-9995-669d565a78fe	0.00	2026-10-20 10:00:00	\N	Casa demonstração	Centro	08700000	Mogi das Cruzes	SP	Endereço de Demonstração	100		Brasil	Rua	Casa	\N	f	12.00	O prazo de reserva de 30 minutos expirou. Adicione os itens novamente ao carrinho. O pedido permanece EM PROCESSAMENTO, sem baixa de estoque.	\N	t	EM PROCESSAMENTO	36.00	48.00	\N	0.00	1	\N
\.


--
-- Data for Name: item_pedido; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.item_pedido (id, livro_id, preco_unitario, quantidade, titulo, pedido_id) FROM stdin;
1	1	12.00	2	Horizontes da Literatura (Demonstração)	1
2	2	18.00	2	Fundamentos de Tecnologia (Demonstração)	2
3	1	12.00	4	Horizontes da Literatura (Demonstração)	3
4	3	24.00	1	Percursos da História (Demonstração)	4
5	1	12.00	1	Horizontes da Literatura (Demonstração)	5
6	2	18.00	3	Fundamentos de Tecnologia (Demonstração)	6
7	3	24.00	2	Percursos da História (Demonstração)	7
8	1	12.00	2	Horizontes da Literatura (Demonstração)	8
9	1	12.00	3	Horizontes da Literatura (Demonstração)	9
10	2	18.00	1	Fundamentos de Tecnologia (Demonstração)	10
11	1	12.00	2	Horizontes da Literatura (Demonstração)	11
12	1	12.00	1	Horizontes da Literatura (Demonstração)	12
13	4	169.00	1	Curso Intensivo de Python	13
14	6	47.90	1	1984	14
15	5	96.00	4	Entendendo Algoritmos	15
16	7	34.90	2	A revolução dos bichos	15
17	8	129.90	1	Sapiens (Nova edição)	15
18	4	169.00	1	Curso Intensivo de Python	15
19	6	47.90	1	1984	15
20	7	34.90	1	A revolução dos bichos	16
\.


--
-- Data for Name: item_pedido_categoria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.item_pedido_categoria (item_pedido_id, categoria) FROM stdin;
1	Literatura
2	Tecnologia
3	Literatura
4	História
5	Literatura
6	Tecnologia
7	História
8	Literatura
9	Literatura
10	Tecnologia
11	Literatura
12	Literatura
13	Tecnologia
14	Literatura
15	Tecnologia
16	Literatura
17	História
18	Tecnologia
19	Literatura
20	Literatura
\.


--
-- Data for Name: livro_categorias; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.livro_categorias (livro_id, categorias) FROM stdin;
1	Literatura
2	Tecnologia
3	História
4	Tecnologia
5	Tecnologia
6	Literatura
7	Literatura
8	História
\.


--
-- Data for Name: log_cliente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_cliente (id, antes, cliente_id, data_hora, depois, operacao, usuario) FROM stdin;
1	25052	1	2026-12-02 19:23:14.953529	25053	CADASTRAR	demonstracao-grafico-postgres/v1
2	25054	1	2026-12-02 19:23:14.995524	25055	ADICIONAR_ENDERECO	demonstracao-grafico-postgres/v1
3	25534	2	2026-12-02 19:23:19.693575	25535	CADASTRAR	demonstracao-chatbot/v1
4	25536	2	2026-12-02 19:23:19.693575	25537	ADICIONAR_ENDERECO	demonstracao-chatbot/v1
5	25573	3	2026-12-02 19:23:21.040951	25574	CADASTRAR	demonstracao-chatbot/v1
6	25575	3	2026-12-02 19:23:21.040951	25576	ADICIONAR_ENDERECO	demonstracao-chatbot/v1
7	26121	4	2026-12-02 19:38:48.555626	26122	CADASTRAR	operador-local/TABATACRISTINAHENRIQ
8	26123	4	2026-12-02 19:38:48.577521	26124	ADICIONAR_ENDERECO	operador-local/TABATACRISTINAHENRIQ
9	26125	4	2026-12-02 19:38:50.19626	26126	ALTERAR_ENDERECO	operador-local/TABATACRISTINAHENRIQ
10	26127	4	2026-12-02 19:38:51.723594	26128	ADICIONAR_CARTAO	operador-local/TABATACRISTINAHENRIQ
11	26129	4	2026-12-02 19:38:53.10819	26130	ADICIONAR_CARTAO	operador-local/TABATACRISTINAHENRIQ
12	26131	4	2026-12-02 19:38:54.32186	26132	ADICIONAR_CARTAO	operador-local/TABATACRISTINAHENRIQ
\.


--
-- Data for Name: log_operacao; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.log_operacao (id, antes, data_hora, depois, operacao, referencia, usuario) FROM stdin;
1	25057	2026-12-02 19:23:15.131187	25058	CADASTRAR_LIVRO	1	demonstracao-grafico-postgres/v1
2	25059	2026-12-02 19:23:15.171273	25060	ENTRADA_ESTOQUE	1	demonstracao-grafico-postgres/v1
3	25061	2026-12-02 19:23:15.171273	25062	ATUALIZAR_ESTOQUE_PRECO	1	demonstracao-grafico-postgres/v1
4	25065	2026-12-02 19:23:15.220382	25066	CADASTRAR_LIVRO	2	demonstracao-grafico-postgres/v1
5	25067	2026-12-02 19:23:15.233928	25068	ENTRADA_ESTOQUE	2	demonstracao-grafico-postgres/v1
6	25069	2026-12-02 19:23:15.239776	25070	ATUALIZAR_ESTOQUE_PRECO	2	demonstracao-grafico-postgres/v1
7	25073	2026-12-02 19:23:15.276015	25074	CADASTRAR_LIVRO	3	demonstracao-grafico-postgres/v1
8	25075	2026-12-02 19:23:15.284854	25076	ENTRADA_ESTOQUE	3	demonstracao-grafico-postgres/v1
9	25077	2026-12-02 19:23:15.291239	25078	ATUALIZAR_ESTOQUE_PRECO	3	demonstracao-grafico-postgres/v1
10	25079	2026-12-02 19:23:15.320882	25080	ABRIR_CARRINHO	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	demonstracao-grafico-postgres/v1
11	25082	2026-12-02 19:23:15.417522	25083	ADICIONAR_ITEM	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	demonstracao-grafico-postgres/v1
12	25084	2026-12-02 19:23:15.489393	25085	SELECIONAR_ENDERECO	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	demonstracao-grafico-postgres/v1
13	25086	2026-12-02 19:23:15.546246	25087	ADICIONAR_PAGAMENTO	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	demonstracao-grafico-postgres/v1
14	25088	2026-12-02 19:23:15.586819	25089	VINCULAR_PAGAMENTO	1	demonstracao-grafico-postgres/v1
15	25090	2026-12-02 19:23:15.586819	25091	FINALIZAR_CARRINHO	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	demonstracao-grafico-postgres/v1
16	25092	2026-12-02 19:23:15.606737	25093	CRIAR_PEDIDO	1	demonstracao-grafico-postgres/v1
17	25094	2026-12-02 19:23:15.607247	25095	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
18	25096	2026-12-02 19:23:15.682842	25097	RETORNO_OPERADORA	1	demonstracao-grafico-postgres/v1
19	25098	2026-12-02 19:23:15.713582	25099	BAIXAR_ESTOQUE	1	demonstracao-grafico-postgres/v1
20	25100	2026-12-02 19:23:15.728492	25101	CONSUMIR_RESERVA_APROVADA	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	demonstracao-grafico-postgres/v1
21	25102	2026-12-02 19:23:15.739879	25103	ATUALIZAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
22	25104	2026-12-02 19:23:15.744385	25105	VALIDAR_PAGAMENTO	1	demonstracao-grafico-postgres/v1
23	25107	2026-12-02 19:23:15.777248	25108	ATUALIZAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
24	25109	2026-12-02 19:23:15.780262	25110	DESPACHAR_PEDIDO	1	demonstracao-grafico-postgres/v1
25	25111	2026-12-02 19:23:15.799538	25112	ATUALIZAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
26	25113	2026-12-02 19:23:15.842989	25114	CONFIRMAR_ENTREGA	1	demonstracao-grafico-postgres/v1
27	25115	2026-12-02 19:23:15.927605	25116	DATAR_VENDA_DEMONSTRACAO	1	demonstracao-grafico-postgres/v1
28	25117	2026-12-02 19:23:15.93679	25118	ABRIR_CARRINHO	b374bf63-26b8-4559-8fe7-412b778e99ec	demonstracao-grafico-postgres/v1
29	25119	2026-12-02 19:23:15.986128	25120	ADICIONAR_ITEM	b374bf63-26b8-4559-8fe7-412b778e99ec	demonstracao-grafico-postgres/v1
30	25121	2026-12-02 19:23:16.078087	25122	SELECIONAR_ENDERECO	b374bf63-26b8-4559-8fe7-412b778e99ec	demonstracao-grafico-postgres/v1
31	25123	2026-12-02 19:23:16.139219	25124	ADICIONAR_PAGAMENTO	b374bf63-26b8-4559-8fe7-412b778e99ec	demonstracao-grafico-postgres/v1
32	25125	2026-12-02 19:23:16.173483	25126	VINCULAR_PAGAMENTO	2	demonstracao-grafico-postgres/v1
33	25127	2026-12-02 19:23:16.176986	25128	FINALIZAR_CARRINHO	b374bf63-26b8-4559-8fe7-412b778e99ec	demonstracao-grafico-postgres/v1
34	25129	2026-12-02 19:23:16.184612	25130	CRIAR_PEDIDO	2	demonstracao-grafico-postgres/v1
35	25131	2026-12-02 19:23:16.186181	25132	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
36	25133	2026-12-02 19:23:16.234528	25134	RETORNO_OPERADORA	2	demonstracao-grafico-postgres/v1
37	25135	2026-12-02 19:23:16.294267	25136	BAIXAR_ESTOQUE	2	demonstracao-grafico-postgres/v1
38	25137	2026-12-02 19:23:16.302772	25138	CONSUMIR_RESERVA_APROVADA	b374bf63-26b8-4559-8fe7-412b778e99ec	demonstracao-grafico-postgres/v1
39	25139	2026-12-02 19:23:16.308306	25140	ATUALIZAR_TRANSACAO_CLIENTE	2	demonstracao-grafico-postgres/v1
40	25141	2026-12-02 19:23:16.310361	25142	VALIDAR_PAGAMENTO	2	demonstracao-grafico-postgres/v1
41	25144	2026-12-02 19:23:16.343614	25145	ATUALIZAR_TRANSACAO_CLIENTE	2	demonstracao-grafico-postgres/v1
42	25146	2026-12-02 19:23:16.345946	25147	DESPACHAR_PEDIDO	2	demonstracao-grafico-postgres/v1
43	25148	2026-12-02 19:23:16.357456	25149	ATUALIZAR_TRANSACAO_CLIENTE	2	demonstracao-grafico-postgres/v1
44	25150	2026-12-02 19:23:16.359464	25151	CONFIRMAR_ENTREGA	2	demonstracao-grafico-postgres/v1
45	25152	2026-12-02 19:23:16.375277	25153	DATAR_VENDA_DEMONSTRACAO	2	demonstracao-grafico-postgres/v1
46	25154	2026-12-02 19:23:16.380403	25155	ABRIR_CARRINHO	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	demonstracao-grafico-postgres/v1
47	25156	2026-12-02 19:23:16.420066	25157	ADICIONAR_ITEM	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	demonstracao-grafico-postgres/v1
48	25158	2026-12-02 19:23:16.457178	25159	SELECIONAR_ENDERECO	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	demonstracao-grafico-postgres/v1
49	25160	2026-12-02 19:23:16.493981	25161	ADICIONAR_PAGAMENTO	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	demonstracao-grafico-postgres/v1
50	25162	2026-12-02 19:23:16.53348	25163	VINCULAR_PAGAMENTO	3	demonstracao-grafico-postgres/v1
51	25164	2026-12-02 19:23:16.536294	25165	FINALIZAR_CARRINHO	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	demonstracao-grafico-postgres/v1
52	25166	2026-12-02 19:23:16.543033	25167	CRIAR_PEDIDO	3	demonstracao-grafico-postgres/v1
53	25168	2026-12-02 19:23:16.545073	25169	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
54	25170	2026-12-02 19:23:16.601082	25171	RETORNO_OPERADORA	3	demonstracao-grafico-postgres/v1
55	25172	2026-12-02 19:23:16.619658	25173	BAIXAR_ESTOQUE	1	demonstracao-grafico-postgres/v1
56	25174	2026-12-02 19:23:16.631328	25175	CONSUMIR_RESERVA_APROVADA	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	demonstracao-grafico-postgres/v1
57	25176	2026-12-02 19:23:16.640255	25177	ATUALIZAR_TRANSACAO_CLIENTE	3	demonstracao-grafico-postgres/v1
58	25178	2026-12-02 19:23:16.644355	25179	VALIDAR_PAGAMENTO	3	demonstracao-grafico-postgres/v1
59	25181	2026-12-02 19:23:16.660187	25182	ATUALIZAR_TRANSACAO_CLIENTE	3	demonstracao-grafico-postgres/v1
60	25183	2026-12-02 19:23:16.662199	25184	DESPACHAR_PEDIDO	3	demonstracao-grafico-postgres/v1
61	25185	2026-12-02 19:23:16.673391	25186	ATUALIZAR_TRANSACAO_CLIENTE	3	demonstracao-grafico-postgres/v1
62	25187	2026-12-02 19:23:16.673391	25188	CONFIRMAR_ENTREGA	3	demonstracao-grafico-postgres/v1
63	25189	2026-12-02 19:23:16.682797	25190	DATAR_VENDA_DEMONSTRACAO	3	demonstracao-grafico-postgres/v1
64	25191	2026-12-02 19:23:16.688652	25192	ABRIR_CARRINHO	89f42422-820c-46e5-a783-7d3cfb840774	demonstracao-grafico-postgres/v1
259	25608	2026-12-02 19:23:21.141558	25609	ATUALIZAR_TRANSACAO_CLIENTE	14	demonstracao-chatbot/v1
65	25193	2026-12-02 19:23:16.719148	25194	ADICIONAR_ITEM	89f42422-820c-46e5-a783-7d3cfb840774	demonstracao-grafico-postgres/v1
66	25195	2026-12-02 19:23:16.749865	25196	SELECIONAR_ENDERECO	89f42422-820c-46e5-a783-7d3cfb840774	demonstracao-grafico-postgres/v1
67	25197	2026-12-02 19:23:16.77387	25198	ADICIONAR_PAGAMENTO	89f42422-820c-46e5-a783-7d3cfb840774	demonstracao-grafico-postgres/v1
68	25199	2026-12-02 19:23:16.814879	25200	VINCULAR_PAGAMENTO	4	demonstracao-grafico-postgres/v1
69	25201	2026-12-02 19:23:16.819665	25202	FINALIZAR_CARRINHO	89f42422-820c-46e5-a783-7d3cfb840774	demonstracao-grafico-postgres/v1
70	25203	2026-12-02 19:23:16.824261	25204	CRIAR_PEDIDO	4	demonstracao-grafico-postgres/v1
71	25205	2026-12-02 19:23:16.82655	25206	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
72	25207	2026-12-02 19:23:16.868865	25208	RETORNO_OPERADORA	4	demonstracao-grafico-postgres/v1
73	25209	2026-12-02 19:23:16.887348	25210	BAIXAR_ESTOQUE	3	demonstracao-grafico-postgres/v1
74	25211	2026-12-02 19:23:16.888572	25212	CONSUMIR_RESERVA_APROVADA	89f42422-820c-46e5-a783-7d3cfb840774	demonstracao-grafico-postgres/v1
75	25213	2026-12-02 19:23:16.893939	25214	ATUALIZAR_TRANSACAO_CLIENTE	4	demonstracao-grafico-postgres/v1
76	25215	2026-12-02 19:23:16.893939	25216	VALIDAR_PAGAMENTO	4	demonstracao-grafico-postgres/v1
77	25218	2026-12-02 19:23:16.909012	25219	ATUALIZAR_TRANSACAO_CLIENTE	4	demonstracao-grafico-postgres/v1
78	25220	2026-12-02 19:23:16.909012	25221	DESPACHAR_PEDIDO	4	demonstracao-grafico-postgres/v1
79	25222	2026-12-02 19:23:16.920771	25223	ATUALIZAR_TRANSACAO_CLIENTE	4	demonstracao-grafico-postgres/v1
80	25224	2026-12-02 19:23:16.925157	25225	CONFIRMAR_ENTREGA	4	demonstracao-grafico-postgres/v1
81	25226	2026-12-02 19:23:16.932566	25227	DATAR_VENDA_DEMONSTRACAO	4	demonstracao-grafico-postgres/v1
82	25228	2026-12-02 19:23:16.940618	25229	ABRIR_CARRINHO	af2efc53-eee7-42d6-831d-0c00807c5422	demonstracao-grafico-postgres/v1
83	25230	2026-12-02 19:23:16.95267	25231	ADICIONAR_ITEM	af2efc53-eee7-42d6-831d-0c00807c5422	demonstracao-grafico-postgres/v1
84	25232	2026-12-02 19:23:16.97071	25233	SELECIONAR_ENDERECO	af2efc53-eee7-42d6-831d-0c00807c5422	demonstracao-grafico-postgres/v1
85	25234	2026-12-02 19:23:16.99946	25235	ADICIONAR_PAGAMENTO	af2efc53-eee7-42d6-831d-0c00807c5422	demonstracao-grafico-postgres/v1
86	25236	2026-12-02 19:23:17.026487	25237	VINCULAR_PAGAMENTO	5	demonstracao-grafico-postgres/v1
87	25238	2026-12-02 19:23:17.029865	25239	FINALIZAR_CARRINHO	af2efc53-eee7-42d6-831d-0c00807c5422	demonstracao-grafico-postgres/v1
88	25240	2026-12-02 19:23:17.033245	25241	CRIAR_PEDIDO	5	demonstracao-grafico-postgres/v1
89	25242	2026-12-02 19:23:17.035916	25243	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
90	25244	2026-12-02 19:23:17.066578	25245	RETORNO_OPERADORA	5	demonstracao-grafico-postgres/v1
91	25246	2026-12-02 19:23:17.075487	25247	BAIXAR_ESTOQUE	1	demonstracao-grafico-postgres/v1
92	25248	2026-12-02 19:23:17.085422	25249	CONSUMIR_RESERVA_APROVADA	af2efc53-eee7-42d6-831d-0c00807c5422	demonstracao-grafico-postgres/v1
93	25250	2026-12-02 19:23:17.090425	25251	ATUALIZAR_TRANSACAO_CLIENTE	5	demonstracao-grafico-postgres/v1
94	25252	2026-12-02 19:23:17.095448	25253	VALIDAR_PAGAMENTO	5	demonstracao-grafico-postgres/v1
95	25255	2026-12-02 19:23:17.105231	25256	ATUALIZAR_TRANSACAO_CLIENTE	5	demonstracao-grafico-postgres/v1
96	25257	2026-12-02 19:23:17.105231	25258	DESPACHAR_PEDIDO	5	demonstracao-grafico-postgres/v1
97	25259	2026-12-02 19:23:17.118561	25260	ATUALIZAR_TRANSACAO_CLIENTE	5	demonstracao-grafico-postgres/v1
98	25261	2026-12-02 19:23:17.119149	25262	CONFIRMAR_ENTREGA	5	demonstracao-grafico-postgres/v1
99	25263	2026-12-02 19:23:17.125487	25264	DATAR_VENDA_DEMONSTRACAO	5	demonstracao-grafico-postgres/v1
100	25265	2026-12-02 19:23:17.130914	25266	ABRIR_CARRINHO	0d45787e-e78c-4541-9d2d-e82047b03a07	demonstracao-grafico-postgres/v1
101	25267	2026-12-02 19:23:17.149344	25268	ADICIONAR_ITEM	0d45787e-e78c-4541-9d2d-e82047b03a07	demonstracao-grafico-postgres/v1
102	25269	2026-12-02 19:23:17.166548	25270	SELECIONAR_ENDERECO	0d45787e-e78c-4541-9d2d-e82047b03a07	demonstracao-grafico-postgres/v1
103	25271	2026-12-02 19:23:17.185557	25272	ADICIONAR_PAGAMENTO	0d45787e-e78c-4541-9d2d-e82047b03a07	demonstracao-grafico-postgres/v1
104	25273	2026-12-02 19:23:17.204531	25274	VINCULAR_PAGAMENTO	6	demonstracao-grafico-postgres/v1
105	25275	2026-12-02 19:23:17.204531	25276	FINALIZAR_CARRINHO	0d45787e-e78c-4541-9d2d-e82047b03a07	demonstracao-grafico-postgres/v1
106	25277	2026-12-02 19:23:17.223145	25278	CRIAR_PEDIDO	6	demonstracao-grafico-postgres/v1
107	25279	2026-12-02 19:23:17.225164	25280	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
108	25281	2026-12-02 19:23:17.257758	25282	RETORNO_OPERADORA	6	demonstracao-grafico-postgres/v1
109	25283	2026-12-02 19:23:17.270895	25284	BAIXAR_ESTOQUE	2	demonstracao-grafico-postgres/v1
110	25285	2026-12-02 19:23:17.270895	25286	CONSUMIR_RESERVA_APROVADA	0d45787e-e78c-4541-9d2d-e82047b03a07	demonstracao-grafico-postgres/v1
111	25287	2026-12-02 19:23:17.281926	25288	ATUALIZAR_TRANSACAO_CLIENTE	6	demonstracao-grafico-postgres/v1
112	25289	2026-12-02 19:23:17.285202	25290	VALIDAR_PAGAMENTO	6	demonstracao-grafico-postgres/v1
113	25292	2026-12-02 19:23:17.28589	25293	ATUALIZAR_TRANSACAO_CLIENTE	6	demonstracao-grafico-postgres/v1
114	25294	2026-12-02 19:23:17.299913	25295	DESPACHAR_PEDIDO	6	demonstracao-grafico-postgres/v1
115	25296	2026-12-02 19:23:17.305562	25297	ATUALIZAR_TRANSACAO_CLIENTE	6	demonstracao-grafico-postgres/v1
116	25298	2026-12-02 19:23:17.305562	25299	CONFIRMAR_ENTREGA	6	demonstracao-grafico-postgres/v1
117	25300	2026-12-02 19:23:17.320544	25301	DATAR_VENDA_DEMONSTRACAO	6	demonstracao-grafico-postgres/v1
118	25302	2026-12-02 19:23:17.325813	25303	ABRIR_CARRINHO	992659b8-807c-4436-b496-289201912be7	demonstracao-grafico-postgres/v1
119	25304	2026-12-02 19:23:17.34217	25305	ADICIONAR_ITEM	992659b8-807c-4436-b496-289201912be7	demonstracao-grafico-postgres/v1
120	25306	2026-12-02 19:23:17.366217	25307	SELECIONAR_ENDERECO	992659b8-807c-4436-b496-289201912be7	demonstracao-grafico-postgres/v1
121	25308	2026-12-02 19:23:17.386691	25309	ADICIONAR_PAGAMENTO	992659b8-807c-4436-b496-289201912be7	demonstracao-grafico-postgres/v1
122	25310	2026-12-02 19:23:17.407531	25311	VINCULAR_PAGAMENTO	7	demonstracao-grafico-postgres/v1
123	25312	2026-12-02 19:23:17.407531	25313	FINALIZAR_CARRINHO	992659b8-807c-4436-b496-289201912be7	demonstracao-grafico-postgres/v1
124	25314	2026-12-02 19:23:17.417561	25315	CRIAR_PEDIDO	7	demonstracao-grafico-postgres/v1
125	25316	2026-12-02 19:23:17.420311	25317	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
126	25318	2026-12-02 19:23:17.446699	25319	RETORNO_OPERADORA	7	demonstracao-grafico-postgres/v1
127	25320	2026-12-02 19:23:17.462699	25321	BAIXAR_ESTOQUE	3	demonstracao-grafico-postgres/v1
128	25322	2026-12-02 19:23:17.471969	25323	CONSUMIR_RESERVA_APROVADA	992659b8-807c-4436-b496-289201912be7	demonstracao-grafico-postgres/v1
129	25324	2026-12-02 19:23:17.476749	25325	ATUALIZAR_TRANSACAO_CLIENTE	7	demonstracao-grafico-postgres/v1
130	25326	2026-12-02 19:23:17.478772	25327	VALIDAR_PAGAMENTO	7	demonstracao-grafico-postgres/v1
131	25329	2026-12-02 19:23:17.490701	25330	ATUALIZAR_TRANSACAO_CLIENTE	7	demonstracao-grafico-postgres/v1
132	25331	2026-12-02 19:23:17.491701	25332	DESPACHAR_PEDIDO	7	demonstracao-grafico-postgres/v1
133	25333	2026-12-02 19:23:17.510363	25334	ATUALIZAR_TRANSACAO_CLIENTE	7	demonstracao-grafico-postgres/v1
134	25335	2026-12-02 19:23:17.513724	25336	CONFIRMAR_ENTREGA	7	demonstracao-grafico-postgres/v1
135	25337	2026-12-02 19:23:17.520474	25338	DATAR_VENDA_DEMONSTRACAO	7	demonstracao-grafico-postgres/v1
136	25339	2026-12-02 19:23:17.524492	25340	ABRIR_CARRINHO	542c1229-410a-4d55-a6cd-787c43992aff	demonstracao-grafico-postgres/v1
137	25341	2026-12-02 19:23:17.538035	25342	ADICIONAR_ITEM	542c1229-410a-4d55-a6cd-787c43992aff	demonstracao-grafico-postgres/v1
138	25343	2026-12-02 19:23:17.558255	25344	SELECIONAR_ENDERECO	542c1229-410a-4d55-a6cd-787c43992aff	demonstracao-grafico-postgres/v1
139	25345	2026-12-02 19:23:17.587817	25346	ADICIONAR_PAGAMENTO	542c1229-410a-4d55-a6cd-787c43992aff	demonstracao-grafico-postgres/v1
140	25347	2026-12-02 19:23:17.60528	25348	VINCULAR_PAGAMENTO	8	demonstracao-grafico-postgres/v1
141	25349	2026-12-02 19:23:17.60528	25350	FINALIZAR_CARRINHO	542c1229-410a-4d55-a6cd-787c43992aff	demonstracao-grafico-postgres/v1
142	25351	2026-12-02 19:23:17.617492	25352	CRIAR_PEDIDO	8	demonstracao-grafico-postgres/v1
143	25353	2026-12-02 19:23:17.621759	25354	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
144	25355	2026-12-02 19:23:17.64389	25356	RETORNO_OPERADORA	8	demonstracao-grafico-postgres/v1
145	25357	2026-12-02 19:23:17.668419	25358	BAIXAR_ESTOQUE	1	demonstracao-grafico-postgres/v1
146	25359	2026-12-02 19:23:17.668419	25360	CONSUMIR_RESERVA_APROVADA	542c1229-410a-4d55-a6cd-787c43992aff	demonstracao-grafico-postgres/v1
147	25361	2026-12-02 19:23:17.668419	25362	ATUALIZAR_TRANSACAO_CLIENTE	8	demonstracao-grafico-postgres/v1
148	25363	2026-12-02 19:23:17.668419	25364	VALIDAR_PAGAMENTO	8	demonstracao-grafico-postgres/v1
149	25366	2026-12-02 19:23:17.685935	25367	ATUALIZAR_TRANSACAO_CLIENTE	8	demonstracao-grafico-postgres/v1
150	25368	2026-12-02 19:23:17.685935	25369	DESPACHAR_PEDIDO	8	demonstracao-grafico-postgres/v1
151	25370	2026-12-02 19:23:17.70088	25371	ATUALIZAR_TRANSACAO_CLIENTE	8	demonstracao-grafico-postgres/v1
152	25372	2026-12-02 19:23:17.704485	25373	CONFIRMAR_ENTREGA	8	demonstracao-grafico-postgres/v1
153	25374	2026-12-02 19:23:17.708017	25375	DATAR_VENDA_DEMONSTRACAO	8	demonstracao-grafico-postgres/v1
154	25376	2026-12-02 19:23:17.708017	25377	ABRIR_CARRINHO	4bbdd628-1ed4-4949-9995-669d565a78fe	demonstracao-grafico-postgres/v1
155	25378	2026-12-02 19:23:17.760662	25379	ADICIONAR_ITEM	4bbdd628-1ed4-4949-9995-669d565a78fe	demonstracao-grafico-postgres/v1
156	25380	2026-12-02 19:23:17.79265	25381	SELECIONAR_ENDERECO	4bbdd628-1ed4-4949-9995-669d565a78fe	demonstracao-grafico-postgres/v1
157	25382	2026-12-02 19:23:17.816315	25383	ADICIONAR_PAGAMENTO	4bbdd628-1ed4-4949-9995-669d565a78fe	demonstracao-grafico-postgres/v1
158	25384	2026-12-02 19:23:17.839117	25385	VINCULAR_PAGAMENTO	9	demonstracao-grafico-postgres/v1
159	25386	2026-12-02 19:23:17.839117	25387	FINALIZAR_CARRINHO	4bbdd628-1ed4-4949-9995-669d565a78fe	demonstracao-grafico-postgres/v1
160	25388	2026-12-02 19:23:17.839117	25389	CRIAR_PEDIDO	9	demonstracao-grafico-postgres/v1
161	25390	2026-12-02 19:23:17.85071	25391	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
162	25392	2026-12-02 19:23:17.857091	25393	DATAR_VENDA_DEMONSTRACAO	9	demonstracao-grafico-postgres/v1
163	25394	2026-12-02 19:23:17.857091	25395	ABRIR_CARRINHO	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	demonstracao-grafico-postgres/v1
164	25396	2026-12-02 19:23:17.885596	25397	ADICIONAR_ITEM	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	demonstracao-grafico-postgres/v1
165	25398	2026-12-02 19:23:17.927281	25399	SELECIONAR_ENDERECO	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	demonstracao-grafico-postgres/v1
166	25400	2026-12-02 19:23:17.942946	25401	ADICIONAR_PAGAMENTO	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	demonstracao-grafico-postgres/v1
167	25402	2026-12-02 19:23:17.968262	25403	VINCULAR_PAGAMENTO	10	demonstracao-grafico-postgres/v1
168	25404	2026-12-02 19:23:17.968262	25405	FINALIZAR_CARRINHO	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	demonstracao-grafico-postgres/v1
169	25406	2026-12-02 19:23:17.968262	25407	CRIAR_PEDIDO	10	demonstracao-grafico-postgres/v1
170	25408	2026-12-02 19:23:17.968262	25409	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
171	25410	2026-12-02 19:23:17.985393	25411	RETORNO_OPERADORA	10	demonstracao-grafico-postgres/v1
172	25412	2026-12-02 19:23:17.985393	25413	LIBERAR_RESERVA_REPROVACAO	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	demonstracao-grafico-postgres/v1
173	25414	2026-12-02 19:23:18.00665	25415	ATUALIZAR_TRANSACAO_CLIENTE	10	demonstracao-grafico-postgres/v1
174	25416	2026-12-02 19:23:18.010514	25417	VALIDAR_PAGAMENTO	10	demonstracao-grafico-postgres/v1
175	25418	2026-12-02 19:23:18.018492	25419	DATAR_VENDA_DEMONSTRACAO	10	demonstracao-grafico-postgres/v1
176	25420	2026-12-02 19:23:18.023397	25421	ABRIR_CARRINHO	4617ca02-e452-4bcd-87e3-827ed9cef128	demonstracao-grafico-postgres/v1
177	25422	2026-12-02 19:23:18.036974	25423	ADICIONAR_ITEM	4617ca02-e452-4bcd-87e3-827ed9cef128	demonstracao-grafico-postgres/v1
178	25424	2026-12-02 19:23:18.05065	25425	SELECIONAR_ENDERECO	4617ca02-e452-4bcd-87e3-827ed9cef128	demonstracao-grafico-postgres/v1
179	25426	2026-12-02 19:23:18.067361	25427	ADICIONAR_PAGAMENTO	4617ca02-e452-4bcd-87e3-827ed9cef128	demonstracao-grafico-postgres/v1
180	25428	2026-12-02 19:23:18.085634	25429	VINCULAR_PAGAMENTO	11	demonstracao-grafico-postgres/v1
181	25430	2026-12-02 19:23:18.087262	25431	FINALIZAR_CARRINHO	4617ca02-e452-4bcd-87e3-827ed9cef128	demonstracao-grafico-postgres/v1
182	25432	2026-12-02 19:23:18.091633	25433	CRIAR_PEDIDO	11	demonstracao-grafico-postgres/v1
183	25434	2026-12-02 19:23:18.093647	25435	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
184	25436	2026-12-02 19:23:18.120083	25437	RETORNO_OPERADORA	11	demonstracao-grafico-postgres/v1
185	25438	2026-12-02 19:23:18.132995	25439	BAIXAR_ESTOQUE	1	demonstracao-grafico-postgres/v1
186	25440	2026-12-02 19:23:18.140404	25441	CONSUMIR_RESERVA_APROVADA	4617ca02-e452-4bcd-87e3-827ed9cef128	demonstracao-grafico-postgres/v1
187	25442	2026-12-02 19:23:18.144882	25443	ATUALIZAR_TRANSACAO_CLIENTE	11	demonstracao-grafico-postgres/v1
188	25444	2026-12-02 19:23:18.144882	25445	VALIDAR_PAGAMENTO	11	demonstracao-grafico-postgres/v1
189	25447	2026-12-02 19:23:18.156683	25448	DATAR_VENDA_DEMONSTRACAO	11	demonstracao-grafico-postgres/v1
190	25449	2026-12-02 19:23:18.156683	25450	ABRIR_CARRINHO	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	demonstracao-grafico-postgres/v1
191	25451	2026-12-02 19:23:18.197019	25452	ADICIONAR_ITEM	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	demonstracao-grafico-postgres/v1
192	25453	2026-12-02 19:23:18.216182	25454	SELECIONAR_ENDERECO	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	demonstracao-grafico-postgres/v1
193	25455	2026-12-02 19:23:18.237806	25456	ADICIONAR_PAGAMENTO	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	demonstracao-grafico-postgres/v1
194	25457	2026-12-02 19:23:18.274863	25458	VINCULAR_PAGAMENTO	12	demonstracao-grafico-postgres/v1
195	25459	2026-12-02 19:23:18.276012	25460	FINALIZAR_CARRINHO	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	demonstracao-grafico-postgres/v1
196	25461	2026-12-02 19:23:18.280549	25462	CRIAR_PEDIDO	12	demonstracao-grafico-postgres/v1
197	25463	2026-12-02 19:23:18.280549	25464	REGISTRAR_TRANSACAO_CLIENTE	1	demonstracao-grafico-postgres/v1
198	25465	2026-12-02 19:23:18.341042	25466	RETORNO_OPERADORA	12	demonstracao-grafico-postgres/v1
199	25467	2026-12-02 19:23:18.361254	25468	BAIXAR_ESTOQUE	1	demonstracao-grafico-postgres/v1
200	25469	2026-12-02 19:23:18.367416	25470	CONSUMIR_RESERVA_APROVADA	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	demonstracao-grafico-postgres/v1
201	25471	2026-12-02 19:23:18.373413	25472	ATUALIZAR_TRANSACAO_CLIENTE	12	demonstracao-grafico-postgres/v1
202	25473	2026-12-02 19:23:18.374422	25474	VALIDAR_PAGAMENTO	12	demonstracao-grafico-postgres/v1
203	25476	2026-12-02 19:23:18.392947	25477	ATUALIZAR_TRANSACAO_CLIENTE	12	demonstracao-grafico-postgres/v1
204	25478	2026-12-02 19:23:18.396702	25479	DESPACHAR_PEDIDO	12	demonstracao-grafico-postgres/v1
205	25480	2026-12-02 19:23:18.40481	25481	DATAR_VENDA_DEMONSTRACAO	12	demonstracao-grafico-postgres/v1
206	25482	2026-12-02 19:23:18.405902	25483	CARGA_VENDAS_GRAFICO_V1	1	demonstracao-grafico-postgres/v1
207	25485	2026-12-02 19:23:18.52091	25486	CADASTRAR_LIVRO	4	demonstracao-chatbot/v1
208	25487	2026-12-02 19:23:18.527655	25488	ENTRADA_ESTOQUE	4	demonstracao-chatbot/v1
209	25489	2026-12-02 19:23:18.528983	25490	ATUALIZAR_ESTOQUE_PRECO	4	demonstracao-chatbot/v1
210	25491	2026-12-02 19:23:18.532759	25492	FONTE_LIVRO_REAL	9788575228432	demonstracao-chatbot/v1
211	25495	2026-12-02 19:23:18.556539	25496	CADASTRAR_LIVRO	5	demonstracao-chatbot/v1
212	25497	2026-12-02 19:23:18.560611	25498	ENTRADA_ESTOQUE	5	demonstracao-chatbot/v1
213	25499	2026-12-02 19:23:18.564708	25500	ATUALIZAR_ESTOQUE_PRECO	5	demonstracao-chatbot/v1
214	25501	2026-12-02 19:23:18.567092	25502	FONTE_LIVRO_REAL	9788575229293	demonstracao-chatbot/v1
215	25505	2026-12-02 19:23:18.584756	25506	CADASTRAR_LIVRO	6	demonstracao-chatbot/v1
216	25507	2026-12-02 19:23:18.58811	25508	ENTRADA_ESTOQUE	6	demonstracao-chatbot/v1
217	25509	2026-12-02 19:23:18.591915	25510	ATUALIZAR_ESTOQUE_PRECO	6	demonstracao-chatbot/v1
218	25511	2026-12-02 19:23:18.593929	25512	FONTE_LIVRO_REAL	9788535914849	demonstracao-chatbot/v1
219	25515	2026-12-02 19:23:18.610161	25516	CADASTRAR_LIVRO	7	demonstracao-chatbot/v1
220	25517	2026-12-02 19:23:18.613289	25518	ENTRADA_ESTOQUE	7	demonstracao-chatbot/v1
221	25519	2026-12-02 19:23:18.616085	25520	ATUALIZAR_ESTOQUE_PRECO	7	demonstracao-chatbot/v1
222	25521	2026-12-02 19:23:18.618128	25522	FONTE_LIVRO_REAL	9788535909555	demonstracao-chatbot/v1
223	25525	2026-12-02 19:23:18.626874	25526	CADASTRAR_LIVRO	8	demonstracao-chatbot/v1
224	25527	2026-12-02 19:23:18.632733	25528	ENTRADA_ESTOQUE	8	demonstracao-chatbot/v1
225	25529	2026-12-02 19:23:18.634847	25530	ATUALIZAR_ESTOQUE_PRECO	8	demonstracao-chatbot/v1
226	25531	2026-12-02 19:23:18.637165	25532	FONTE_LIVRO_REAL	9788535933925	demonstracao-chatbot/v1
227	25538	2026-12-02 19:23:19.700076	25539	ABRIR_CARRINHO	e03d596a-40a9-48c3-823f-ae88cfe29493	demonstracao-chatbot/v1
228	25540	2026-12-02 19:23:19.707698	25541	ADICIONAR_ITEM	e03d596a-40a9-48c3-823f-ae88cfe29493	demonstracao-chatbot/v1
229	25542	2026-12-02 19:23:19.718651	25543	SELECIONAR_ENDERECO	e03d596a-40a9-48c3-823f-ae88cfe29493	demonstracao-chatbot/v1
230	25544	2026-12-02 19:23:19.718651	25545	ADICIONAR_PAGAMENTO	e03d596a-40a9-48c3-823f-ae88cfe29493	demonstracao-chatbot/v1
231	25546	2026-12-02 19:23:19.7355	25547	VINCULAR_PAGAMENTO	13	demonstracao-chatbot/v1
232	25548	2026-12-02 19:23:19.7355	25549	FINALIZAR_CARRINHO	e03d596a-40a9-48c3-823f-ae88cfe29493	demonstracao-chatbot/v1
233	25550	2026-12-02 19:23:19.7355	25551	CRIAR_PEDIDO	13	demonstracao-chatbot/v1
234	25552	2026-12-02 19:23:19.750473	25553	REGISTRAR_TRANSACAO_CLIENTE	2	demonstracao-chatbot/v1
235	25554	2026-12-02 19:23:19.767145	25555	RETORNO_OPERADORA	13	demonstracao-chatbot/v1
236	25556	2026-12-02 19:23:19.777298	25557	BAIXAR_ESTOQUE	4	demonstracao-chatbot/v1
237	25558	2026-12-02 19:23:19.777298	25559	CONSUMIR_RESERVA_APROVADA	e03d596a-40a9-48c3-823f-ae88cfe29493	demonstracao-chatbot/v1
238	25560	2026-12-02 19:23:19.78443	25561	ATUALIZAR_TRANSACAO_CLIENTE	13	demonstracao-chatbot/v1
239	25562	2026-12-02 19:23:19.786746	25563	VALIDAR_PAGAMENTO	13	demonstracao-chatbot/v1
240	25565	2026-12-02 19:23:19.798993	25566	ATUALIZAR_TRANSACAO_CLIENTE	13	demonstracao-chatbot/v1
241	25567	2026-12-02 19:23:19.801016	25568	DESPACHAR_PEDIDO	13	demonstracao-chatbot/v1
242	25569	2026-12-02 19:23:19.804444	25570	ATUALIZAR_TRANSACAO_CLIENTE	13	demonstracao-chatbot/v1
243	25571	2026-12-02 19:23:19.804444	25572	CONFIRMAR_ENTREGA	13	demonstracao-chatbot/v1
244	25577	2026-12-02 19:23:21.049573	25578	ABRIR_CARRINHO	c95b7c78-cba2-4bfa-afef-c2d61c35900a	demonstracao-chatbot/v1
245	25579	2026-12-02 19:23:21.052662	25580	ADICIONAR_ITEM	c95b7c78-cba2-4bfa-afef-c2d61c35900a	demonstracao-chatbot/v1
246	25581	2026-12-02 19:23:21.070741	25582	SELECIONAR_ENDERECO	c95b7c78-cba2-4bfa-afef-c2d61c35900a	demonstracao-chatbot/v1
247	25583	2026-12-02 19:23:21.079655	25584	ADICIONAR_PAGAMENTO	c95b7c78-cba2-4bfa-afef-c2d61c35900a	demonstracao-chatbot/v1
248	25585	2026-12-02 19:23:21.094773	25586	VINCULAR_PAGAMENTO	14	demonstracao-chatbot/v1
249	25587	2026-12-02 19:23:21.094773	25588	FINALIZAR_CARRINHO	c95b7c78-cba2-4bfa-afef-c2d61c35900a	demonstracao-chatbot/v1
250	25589	2026-12-02 19:23:21.098526	25590	CRIAR_PEDIDO	14	demonstracao-chatbot/v1
251	25591	2026-12-02 19:23:21.09954	25592	REGISTRAR_TRANSACAO_CLIENTE	3	demonstracao-chatbot/v1
252	25593	2026-12-02 19:23:21.11266	25594	RETORNO_OPERADORA	14	demonstracao-chatbot/v1
253	25595	2026-12-02 19:23:21.117951	25596	BAIXAR_ESTOQUE	6	demonstracao-chatbot/v1
254	25597	2026-12-02 19:23:21.117951	25598	CONSUMIR_RESERVA_APROVADA	c95b7c78-cba2-4bfa-afef-c2d61c35900a	demonstracao-chatbot/v1
255	25599	2026-12-02 19:23:21.117951	25600	ATUALIZAR_TRANSACAO_CLIENTE	14	demonstracao-chatbot/v1
256	25601	2026-12-02 19:23:21.117951	25602	VALIDAR_PAGAMENTO	14	demonstracao-chatbot/v1
257	25604	2026-12-02 19:23:21.134317	25605	ATUALIZAR_TRANSACAO_CLIENTE	14	demonstracao-chatbot/v1
258	25606	2026-12-02 19:23:21.136331	25607	DESPACHAR_PEDIDO	14	demonstracao-chatbot/v1
260	25610	2026-12-02 19:23:21.143609	25611	CONFIRMAR_ENTREGA	14	demonstracao-chatbot/v1
261	25612	2026-12-02 19:23:21.14462	25613	CARGA_CHATBOT_V1	catalogo	demonstracao-chatbot/v1
262	25614	2026-12-02 19:23:21.160447	25615	CARREGAR_CUPOM	DEMO-T20-1	carga-demonstracao
263	25616	2026-12-02 19:23:21.160447	25617	CARREGAR_CUPOM	DEMO-T30-1	carga-demonstracao
264	25618	2026-12-02 19:23:21.165202	25619	CARREGAR_CUPOM	DEMO-T35-1	carga-demonstracao
265	25620	2026-12-02 19:23:21.172445	25621	CARREGAR_CUPOM	DEMO-T40-1	carga-demonstracao
266	25622	2026-12-02 19:23:21.178347	25623	CARREGAR_CUPOM	DEMO-T50-1	carga-demonstracao
267	25624	2026-12-02 19:23:21.182916	25625	CARREGAR_CUPOM	DEMO-T20-2	carga-demonstracao
268	25626	2026-12-02 19:23:21.186691	25627	CARREGAR_CUPOM	DEMO-T30-2	carga-demonstracao
269	25628	2026-12-02 19:23:21.190723	25629	CARREGAR_CUPOM	DEMO-T35-2	carga-demonstracao
270	25630	2026-12-02 19:23:21.192735	25631	CARREGAR_CUPOM	DEMO-T40-2	carga-demonstracao
271	25632	2026-12-02 19:23:21.196773	25633	CARREGAR_CUPOM	DEMO-T50-2	carga-demonstracao
272	25634	2026-12-02 19:23:21.20054	25635	CARREGAR_CUPOM	DEMO-T20-3	carga-demonstracao
273	25636	2026-12-02 19:23:21.202812	25637	CARREGAR_CUPOM	DEMO-T30-3	carga-demonstracao
274	25638	2026-12-02 19:23:21.205918	25639	CARREGAR_CUPOM	DEMO-T35-3	carga-demonstracao
275	25640	2026-12-02 19:23:21.209926	25641	CARREGAR_CUPOM	DEMO-T40-3	carga-demonstracao
276	25642	2026-12-02 19:23:21.209926	25643	CARREGAR_CUPOM	DEMO-T50-3	carga-demonstracao
277	25644	2026-12-02 19:23:21.215183	25645	CARREGAR_CUPOM	DEMO-T20-4	carga-demonstracao
278	25646	2026-12-02 19:23:21.217935	25647	CARREGAR_CUPOM	DEMO-T30-4	carga-demonstracao
279	25648	2026-12-02 19:23:21.221963	25649	CARREGAR_CUPOM	DEMO-T35-4	carga-demonstracao
280	25650	2026-12-02 19:23:21.223976	25651	CARREGAR_CUPOM	DEMO-T40-4	carga-demonstracao
281	25652	2026-12-02 19:23:21.228009	25653	CARREGAR_CUPOM	DEMO-T50-4	carga-demonstracao
282	25654	2026-12-02 19:23:21.231809	25655	CARREGAR_CUPOM	DEMO-T20-5	carga-demonstracao
283	25656	2026-12-02 19:23:21.233855	25657	CARREGAR_CUPOM	DEMO-T30-5	carga-demonstracao
284	25658	2026-12-02 19:23:21.238616	25659	CARREGAR_CUPOM	DEMO-T35-5	carga-demonstracao
285	25660	2026-12-02 19:23:21.241406	25661	CARREGAR_CUPOM	DEMO-T40-5	carga-demonstracao
286	25662	2026-12-02 19:23:21.244653	25663	CARREGAR_CUPOM	DEMO-T50-5	carga-demonstracao
287	25664	2026-12-02 19:23:21.244653	25665	CARREGAR_CUPOM	DEMO-T20-6	carga-demonstracao
288	25666	2026-12-02 19:23:21.249674	25667	CARREGAR_CUPOM	DEMO-T30-6	carga-demonstracao
289	25668	2026-12-02 19:23:21.253506	25669	CARREGAR_CUPOM	DEMO-T35-6	carga-demonstracao
290	25670	2026-12-02 19:23:21.253506	25671	CARREGAR_CUPOM	DEMO-T40-6	carga-demonstracao
291	25672	2026-12-02 19:23:21.253506	25673	CARREGAR_CUPOM	DEMO-T50-6	carga-demonstracao
292	25674	2026-12-02 19:23:21.259525	25675	CARREGAR_CUPOM	DEMO-T20-7	carga-demonstracao
293	25676	2026-12-02 19:23:21.259525	25677	CARREGAR_CUPOM	DEMO-T30-7	carga-demonstracao
294	25678	2026-12-02 19:23:21.265162	25679	CARREGAR_CUPOM	DEMO-T35-7	carga-demonstracao
295	25680	2026-12-02 19:23:21.26792	25681	CARREGAR_CUPOM	DEMO-T40-7	carga-demonstracao
296	25682	2026-12-02 19:23:21.26792	25683	CARREGAR_CUPOM	DEMO-T50-7	carga-demonstracao
297	25684	2026-12-02 19:23:21.26792	25685	CARREGAR_CUPOM	DEMO-T20-8	carga-demonstracao
298	25686	2026-12-02 19:23:21.26792	25687	CARREGAR_CUPOM	DEMO-T30-8	carga-demonstracao
299	25688	2026-12-02 19:23:21.26792	25689	CARREGAR_CUPOM	DEMO-T35-8	carga-demonstracao
300	25690	2026-12-02 19:23:21.26792	25691	CARREGAR_CUPOM	DEMO-T40-8	carga-demonstracao
301	25692	2026-12-02 19:23:21.26792	25693	CARREGAR_CUPOM	DEMO-T50-8	carga-demonstracao
302	25694	2026-12-02 19:23:21.283995	25695	CARREGAR_CUPOM	DEMO-T20-9	carga-demonstracao
303	25696	2026-12-02 19:23:21.286765	25697	CARREGAR_CUPOM	DEMO-T30-9	carga-demonstracao
304	25698	2026-12-02 19:23:21.290256	25699	CARREGAR_CUPOM	DEMO-T35-9	carga-demonstracao
305	25700	2026-12-02 19:23:21.292584	25701	CARREGAR_CUPOM	DEMO-T40-9	carga-demonstracao
306	25702	2026-12-02 19:23:21.293597	25703	CARREGAR_CUPOM	DEMO-T50-9	carga-demonstracao
307	25704	2026-12-02 19:23:21.295596	25705	CARREGAR_CUPOM	DEMO-T20-10	carga-demonstracao
308	25706	2026-12-02 19:23:21.297597	25707	CARREGAR_CUPOM	DEMO-T30-10	carga-demonstracao
309	25708	2026-12-02 19:23:21.30075	25709	CARREGAR_CUPOM	DEMO-T35-10	carga-demonstracao
310	25710	2026-12-02 19:23:21.303113	25711	CARREGAR_CUPOM	DEMO-T40-10	carga-demonstracao
311	25712	2026-12-02 19:23:21.305115	25713	CARREGAR_CUPOM	DEMO-T50-10	carga-demonstracao
312	25714	2026-12-02 19:23:21.306156	25715	CARREGAR_CUPOM	DEMO-T20-11	carga-demonstracao
313	25716	2026-12-02 19:23:21.309207	25717	CARREGAR_CUPOM	DEMO-T30-11	carga-demonstracao
314	25718	2026-12-02 19:23:21.309207	25719	CARREGAR_CUPOM	DEMO-T35-11	carga-demonstracao
315	25720	2026-12-02 19:23:21.309207	25721	CARREGAR_CUPOM	DEMO-T40-11	carga-demonstracao
316	25722	2026-12-02 19:23:21.315134	25723	CARREGAR_CUPOM	DEMO-T50-11	carga-demonstracao
317	25724	2026-12-02 19:23:21.317157	25725	CARREGAR_CUPOM	DEMO-T20-12	carga-demonstracao
318	25726	2026-12-02 19:23:21.321946	25727	CARREGAR_CUPOM	DEMO-T30-12	carga-demonstracao
319	25728	2026-12-02 19:23:21.324001	25729	CARREGAR_CUPOM	DEMO-T35-12	carga-demonstracao
320	25730	2026-12-02 19:23:21.324001	25731	CARREGAR_CUPOM	DEMO-T40-12	carga-demonstracao
321	25732	2026-12-02 19:23:21.324001	25733	CARREGAR_CUPOM	DEMO-T50-12	carga-demonstracao
322	25734	2026-12-02 19:23:21.324001	25735	CARREGAR_CUPOM	DEMO-T20-13	carga-demonstracao
323	25736	2026-12-02 19:23:21.332898	25737	CARREGAR_CUPOM	DEMO-T30-13	carga-demonstracao
324	25738	2026-12-02 19:23:21.335925	25739	CARREGAR_CUPOM	DEMO-T35-13	carga-demonstracao
325	25740	2026-12-02 19:23:21.337333	25741	CARREGAR_CUPOM	DEMO-T40-13	carga-demonstracao
326	25742	2026-12-02 19:23:21.337333	25743	CARREGAR_CUPOM	DEMO-T50-13	carga-demonstracao
327	25744	2026-12-02 19:23:21.337333	25745	CARREGAR_CUPOM	DEMO-T20-14	carga-demonstracao
328	25746	2026-12-02 19:23:21.337333	25747	CARREGAR_CUPOM	DEMO-T30-14	carga-demonstracao
329	25748	2026-12-02 19:23:21.337333	25749	CARREGAR_CUPOM	DEMO-T35-14	carga-demonstracao
330	25750	2026-12-02 19:23:21.351598	25751	CARREGAR_CUPOM	DEMO-T40-14	carga-demonstracao
331	25752	2026-12-02 19:23:21.353528	25753	CARREGAR_CUPOM	DEMO-T50-14	carga-demonstracao
332	25754	2026-12-02 19:23:21.353528	25755	CARREGAR_CUPOM	DEMO-T20-15	carga-demonstracao
333	25756	2026-12-02 19:23:21.353528	25757	CARREGAR_CUPOM	DEMO-T30-15	carga-demonstracao
334	25758	2026-12-02 19:23:21.353528	25759	CARREGAR_CUPOM	DEMO-T35-15	carga-demonstracao
335	25760	2026-12-02 19:23:21.365189	25761	CARREGAR_CUPOM	DEMO-T40-15	carga-demonstracao
336	25762	2026-12-02 19:23:21.369734	25763	CARREGAR_CUPOM	DEMO-T50-15	carga-demonstracao
337	25764	2026-12-02 19:23:21.371788	25765	CARREGAR_CUPOM	DEMO-T20-16	carga-demonstracao
338	25766	2026-12-02 19:23:21.371788	25767	CARREGAR_CUPOM	DEMO-T30-16	carga-demonstracao
339	25768	2026-12-02 19:23:21.371788	25769	CARREGAR_CUPOM	DEMO-T35-16	carga-demonstracao
340	25770	2026-12-02 19:23:21.371788	25771	CARREGAR_CUPOM	DEMO-T40-16	carga-demonstracao
341	25772	2026-12-02 19:23:21.383892	25773	CARREGAR_CUPOM	DEMO-T50-16	carga-demonstracao
342	25774	2026-12-02 19:23:21.386702	25775	CARREGAR_CUPOM	DEMO-T20-17	carga-demonstracao
343	25776	2026-12-02 19:23:21.386702	25777	CARREGAR_CUPOM	DEMO-T30-17	carga-demonstracao
344	25778	2026-12-02 19:23:21.386702	25779	CARREGAR_CUPOM	DEMO-T35-17	carga-demonstracao
345	25780	2026-12-02 19:23:21.386702	25781	CARREGAR_CUPOM	DEMO-T40-17	carga-demonstracao
346	25782	2026-12-02 19:23:21.39856	25783	CARREGAR_CUPOM	DEMO-T50-17	carga-demonstracao
347	25784	2026-12-02 19:23:21.401576	25785	CARREGAR_CUPOM	DEMO-T20-18	carga-demonstracao
348	25786	2026-12-02 19:23:21.403595	25787	CARREGAR_CUPOM	DEMO-T30-18	carga-demonstracao
349	25788	2026-12-02 19:23:21.403595	25789	CARREGAR_CUPOM	DEMO-T35-18	carga-demonstracao
350	25790	2026-12-02 19:23:21.403595	25791	CARREGAR_CUPOM	DEMO-T40-18	carga-demonstracao
351	25792	2026-12-02 19:23:21.403595	25793	CARREGAR_CUPOM	DEMO-T50-18	carga-demonstracao
352	25794	2026-12-02 19:23:21.418427	25795	CARREGAR_CUPOM	DEMO-T20-19	carga-demonstracao
353	25796	2026-12-02 19:23:21.418427	25797	CARREGAR_CUPOM	DEMO-T30-19	carga-demonstracao
354	25798	2026-12-02 19:23:21.418427	25799	CARREGAR_CUPOM	DEMO-T35-19	carga-demonstracao
355	25800	2026-12-02 19:23:21.418427	25801	CARREGAR_CUPOM	DEMO-T40-19	carga-demonstracao
356	25802	2026-12-02 19:23:21.418427	25803	CARREGAR_CUPOM	DEMO-T50-19	carga-demonstracao
357	25804	2026-12-02 19:23:21.435544	25805	CARREGAR_CUPOM	DEMO-T20-20	carga-demonstracao
358	25806	2026-12-02 19:23:21.437558	25807	CARREGAR_CUPOM	DEMO-T30-20	carga-demonstracao
359	25808	2026-12-02 19:23:21.443002	25809	CARREGAR_CUPOM	DEMO-T35-20	carga-demonstracao
360	25810	2026-12-02 19:23:21.446129	25811	CARREGAR_CUPOM	DEMO-T40-20	carga-demonstracao
361	25812	2026-12-02 19:23:21.448126	25813	CARREGAR_CUPOM	DEMO-T50-20	carga-demonstracao
362	25814	2026-12-02 19:23:21.452078	25815	CARREGAR_CUPOM	DEMO-T20-21	carga-demonstracao
363	25816	2026-12-02 19:23:21.455081	25817	CARREGAR_CUPOM	DEMO-T30-21	carga-demonstracao
364	25818	2026-12-02 19:23:21.45708	25819	CARREGAR_CUPOM	DEMO-T35-21	carga-demonstracao
365	25820	2026-12-02 19:23:21.460169	25821	CARREGAR_CUPOM	DEMO-T40-21	carga-demonstracao
366	25822	2026-12-02 19:23:21.462184	25823	CARREGAR_CUPOM	DEMO-T50-21	carga-demonstracao
367	25824	2026-12-02 19:23:21.467475	25825	CARREGAR_CUPOM	DEMO-T20-22	carga-demonstracao
368	25826	2026-12-02 19:23:21.473331	25827	CARREGAR_CUPOM	DEMO-T30-22	carga-demonstracao
369	25828	2026-12-02 19:23:21.476736	25829	CARREGAR_CUPOM	DEMO-T35-22	carga-demonstracao
370	25830	2026-12-02 19:23:21.480568	25831	CARREGAR_CUPOM	DEMO-T40-22	carga-demonstracao
371	25832	2026-12-02 19:23:21.484458	25833	CARREGAR_CUPOM	DEMO-T50-22	carga-demonstracao
372	25834	2026-12-02 19:23:21.48732	25835	CARREGAR_CUPOM	DEMO-T20-23	carga-demonstracao
373	25836	2026-12-02 19:23:21.48732	25837	CARREGAR_CUPOM	DEMO-T30-23	carga-demonstracao
374	25838	2026-12-02 19:23:21.493764	25839	CARREGAR_CUPOM	DEMO-T35-23	carga-demonstracao
375	25840	2026-12-02 19:23:21.498409	25841	CARREGAR_CUPOM	DEMO-T40-23	carga-demonstracao
376	25842	2026-12-02 19:23:21.501147	25843	CARREGAR_CUPOM	DEMO-T50-23	carga-demonstracao
377	25844	2026-12-02 19:23:21.503159	25845	CARREGAR_CUPOM	DEMO-T20-24	carga-demonstracao
378	25846	2026-12-02 19:23:21.507869	25847	CARREGAR_CUPOM	DEMO-T30-24	carga-demonstracao
379	25848	2026-12-02 19:23:21.512201	25849	CARREGAR_CUPOM	DEMO-T35-24	carga-demonstracao
380	25850	2026-12-02 19:23:21.523461	25851	CARREGAR_CUPOM	DEMO-T40-24	carga-demonstracao
381	25852	2026-12-02 19:23:21.528813	25853	CARREGAR_CUPOM	DEMO-T50-24	carga-demonstracao
382	25854	2026-12-02 19:23:21.532757	25855	CARREGAR_CUPOM	DEMO-T20-25	carga-demonstracao
383	25856	2026-12-02 19:23:21.537907	25857	CARREGAR_CUPOM	DEMO-T30-25	carga-demonstracao
384	25858	2026-12-02 19:23:21.540911	25859	CARREGAR_CUPOM	DEMO-T35-25	carga-demonstracao
385	25860	2026-12-02 19:23:21.54391	25861	CARREGAR_CUPOM	DEMO-T40-25	carga-demonstracao
386	25862	2026-12-02 19:23:21.545909	25863	CARREGAR_CUPOM	DEMO-T50-25	carga-demonstracao
387	25864	2026-12-02 19:23:21.550323	25865	CARREGAR_CUPOM	DEMO-T20-26	carga-demonstracao
388	25866	2026-12-02 19:23:21.556054	25867	CARREGAR_CUPOM	DEMO-T30-26	carga-demonstracao
389	25868	2026-12-02 19:23:21.563365	25869	CARREGAR_CUPOM	DEMO-T35-26	carga-demonstracao
390	25870	2026-12-02 19:23:21.567028	25871	CARREGAR_CUPOM	DEMO-T40-26	carga-demonstracao
391	25872	2026-12-02 19:23:21.571028	25873	CARREGAR_CUPOM	DEMO-T50-26	carga-demonstracao
392	25874	2026-12-02 19:23:21.574027	25875	CARREGAR_CUPOM	DEMO-T20-27	carga-demonstracao
393	25876	2026-12-02 19:23:21.577035	25877	CARREGAR_CUPOM	DEMO-T30-27	carga-demonstracao
394	25878	2026-12-02 19:23:21.58203	25879	CARREGAR_CUPOM	DEMO-T35-27	carga-demonstracao
395	25880	2026-12-02 19:23:21.586225	25881	CARREGAR_CUPOM	DEMO-T40-27	carga-demonstracao
396	25882	2026-12-02 19:23:21.58824	25883	CARREGAR_CUPOM	DEMO-T50-27	carga-demonstracao
397	25884	2026-12-02 19:23:21.594782	25885	CARREGAR_CUPOM	DEMO-T20-28	carga-demonstracao
398	25886	2026-12-02 19:23:21.601485	25887	CARREGAR_CUPOM	DEMO-T30-28	carga-demonstracao
399	25888	2026-12-02 19:23:21.605512	25889	CARREGAR_CUPOM	DEMO-T35-28	carga-demonstracao
400	25890	2026-12-02 19:23:21.609549	25891	CARREGAR_CUPOM	DEMO-T40-28	carga-demonstracao
401	25892	2026-12-02 19:23:21.611565	25893	CARREGAR_CUPOM	DEMO-T50-28	carga-demonstracao
402	25894	2026-12-02 19:23:21.621157	25895	CARREGAR_CUPOM	DEMO-T20-29	carga-demonstracao
403	25896	2026-12-02 19:23:21.624183	25897	CARREGAR_CUPOM	DEMO-T30-29	carga-demonstracao
404	25898	2026-12-02 19:23:21.62822	25899	CARREGAR_CUPOM	DEMO-T35-29	carga-demonstracao
405	25900	2026-12-02 19:23:21.631664	25901	CARREGAR_CUPOM	DEMO-T40-29	carga-demonstracao
406	25902	2026-12-02 19:23:21.636251	25903	CARREGAR_CUPOM	DEMO-T50-29	carga-demonstracao
407	25904	2026-12-02 19:23:21.642344	25905	CARREGAR_CUPOM	DEMO-T20-30	carga-demonstracao
408	25906	2026-12-02 19:23:21.647577	25907	CARREGAR_CUPOM	DEMO-T30-30	carga-demonstracao
409	25908	2026-12-02 19:23:21.655272	25909	CARREGAR_CUPOM	DEMO-T35-30	carga-demonstracao
410	25910	2026-12-02 19:23:21.657295	25911	CARREGAR_CUPOM	DEMO-T40-30	carga-demonstracao
411	25912	2026-12-02 19:23:21.661336	25913	CARREGAR_CUPOM	DEMO-T50-30	carga-demonstracao
412	25914	2026-12-02 19:23:21.667565	25915	CARREGAR_CUPOM	DEMO-T20-31	carga-demonstracao
413	25916	2026-12-02 19:23:21.672385	25917	CARREGAR_CUPOM	DEMO-T30-31	carga-demonstracao
414	25918	2026-12-02 19:23:21.676409	25919	CARREGAR_CUPOM	DEMO-T35-31	carga-demonstracao
415	25920	2026-12-02 19:23:21.678422	25921	CARREGAR_CUPOM	DEMO-T40-31	carga-demonstracao
416	25922	2026-12-02 19:23:21.682684	25923	CARREGAR_CUPOM	DEMO-T50-31	carga-demonstracao
417	25924	2026-12-02 19:23:21.685687	25925	CARREGAR_CUPOM	DEMO-T20-32	carga-demonstracao
418	25926	2026-12-02 19:23:21.689685	25927	CARREGAR_CUPOM	DEMO-T30-32	carga-demonstracao
419	25928	2026-12-02 19:23:21.692685	25929	CARREGAR_CUPOM	DEMO-T35-32	carga-demonstracao
420	25930	2026-12-02 19:23:21.696681	25931	CARREGAR_CUPOM	DEMO-T40-32	carga-demonstracao
421	25932	2026-12-02 19:23:21.699596	25933	CARREGAR_CUPOM	DEMO-T50-32	carga-demonstracao
422	25934	2026-12-02 19:23:21.70285	25935	CARREGAR_CUPOM	DEMO-T20-33	carga-demonstracao
423	25936	2026-12-02 19:23:21.706842	25937	CARREGAR_CUPOM	DEMO-T30-33	carga-demonstracao
424	25938	2026-12-02 19:23:21.712092	25939	CARREGAR_CUPOM	DEMO-T35-33	carga-demonstracao
425	25940	2026-12-02 19:23:21.715601	25941	CARREGAR_CUPOM	DEMO-T40-33	carga-demonstracao
426	25942	2026-12-02 19:23:21.722202	25943	CARREGAR_CUPOM	DEMO-T50-33	carga-demonstracao
427	25944	2026-12-02 19:23:21.726228	25945	CARREGAR_CUPOM	DEMO-T20-34	carga-demonstracao
428	25946	2026-12-02 19:23:21.726228	25947	CARREGAR_CUPOM	DEMO-T30-34	carga-demonstracao
429	25948	2026-12-02 19:23:21.735905	25949	CARREGAR_CUPOM	DEMO-T35-34	carga-demonstracao
430	25950	2026-12-02 19:23:21.739953	25951	CARREGAR_CUPOM	DEMO-T40-34	carga-demonstracao
431	25952	2026-12-02 19:23:21.74398	25953	CARREGAR_CUPOM	DEMO-T50-34	carga-demonstracao
432	25954	2026-12-02 19:23:21.745994	25955	CARREGAR_CUPOM	DEMO-T20-35	carga-demonstracao
433	25956	2026-12-02 19:23:21.75187	25957	CARREGAR_CUPOM	DEMO-T30-35	carga-demonstracao
434	25958	2026-12-02 19:23:21.75187	25959	CARREGAR_CUPOM	DEMO-T35-35	carga-demonstracao
435	25960	2026-12-02 19:23:21.75187	25961	CARREGAR_CUPOM	DEMO-T40-35	carga-demonstracao
436	25962	2026-12-02 19:23:21.75187	25963	CARREGAR_CUPOM	DEMO-T50-35	carga-demonstracao
437	25964	2026-12-02 19:23:21.770575	25965	CARREGAR_CUPOM	DEMO-T20-36	carga-demonstracao
438	25966	2026-12-02 19:23:21.772589	25967	CARREGAR_CUPOM	DEMO-T30-36	carga-demonstracao
439	25968	2026-12-02 19:23:21.776619	25969	CARREGAR_CUPOM	DEMO-T35-36	carga-demonstracao
440	25970	2026-12-02 19:23:21.780659	25971	CARREGAR_CUPOM	DEMO-T40-36	carga-demonstracao
441	25972	2026-12-02 19:23:21.786596	25973	CARREGAR_CUPOM	DEMO-T50-36	carga-demonstracao
442	25974	2026-12-02 19:23:21.789763	25975	CARREGAR_CUPOM	DEMO-T20-37	carga-demonstracao
443	25976	2026-12-02 19:23:21.793787	25977	CARREGAR_CUPOM	DEMO-T30-37	carga-demonstracao
444	25978	2026-12-02 19:23:21.798339	25979	CARREGAR_CUPOM	DEMO-T35-37	carga-demonstracao
445	25980	2026-12-02 19:23:21.802446	25981	CARREGAR_CUPOM	DEMO-T40-37	carga-demonstracao
446	25982	2026-12-02 19:23:21.802446	25983	CARREGAR_CUPOM	DEMO-T50-37	carga-demonstracao
447	25984	2026-12-02 19:23:21.802446	25985	CARREGAR_CUPOM	DEMO-T20-38	carga-demonstracao
448	25986	2026-12-02 19:23:21.816025	25987	CARREGAR_CUPOM	DEMO-T30-38	carga-demonstracao
449	25988	2026-12-02 19:23:21.819389	25989	CARREGAR_CUPOM	DEMO-T35-38	carga-demonstracao
450	25990	2026-12-02 19:23:21.819389	25991	CARREGAR_CUPOM	DEMO-T40-38	carga-demonstracao
451	25992	2026-12-02 19:23:21.819389	25993	CARREGAR_CUPOM	DEMO-T50-38	carga-demonstracao
452	25994	2026-12-02 19:23:21.832694	25995	CARREGAR_CUPOM	DEMO-T20-39	carga-demonstracao
453	25996	2026-12-02 19:23:21.836724	25997	CARREGAR_CUPOM	DEMO-T30-39	carga-demonstracao
454	25998	2026-12-02 19:23:21.841799	25999	CARREGAR_CUPOM	DEMO-T35-39	carga-demonstracao
455	26000	2026-12-02 19:23:21.845332	26001	CARREGAR_CUPOM	DEMO-T40-39	carga-demonstracao
456	26002	2026-12-02 19:23:21.849046	26003	CARREGAR_CUPOM	DEMO-T50-39	carga-demonstracao
457	26004	2026-12-02 19:23:21.849046	26005	CARREGAR_CUPOM	DEMO-T20-40	carga-demonstracao
458	26006	2026-12-02 19:23:21.856138	26007	CARREGAR_CUPOM	DEMO-T30-40	carga-demonstracao
459	26008	2026-12-02 19:23:21.858156	26009	CARREGAR_CUPOM	DEMO-T35-40	carga-demonstracao
460	26010	2026-12-02 19:23:21.862224	26011	CARREGAR_CUPOM	DEMO-T40-40	carga-demonstracao
461	26012	2026-12-02 19:23:21.867647	26013	CARREGAR_CUPOM	DEMO-T50-40	carga-demonstracao
462	26014	2026-12-02 19:23:21.869661	26015	CARREGAR_CUPOM	DEMO-T20-41	carga-demonstracao
463	26016	2026-12-02 19:23:21.876752	26017	CARREGAR_CUPOM	DEMO-T30-41	carga-demonstracao
464	26018	2026-12-02 19:23:21.876752	26019	CARREGAR_CUPOM	DEMO-T35-41	carga-demonstracao
465	26020	2026-12-02 19:23:21.887247	26021	CARREGAR_CUPOM	DEMO-T40-41	carga-demonstracao
466	26022	2026-12-02 19:23:21.891271	26023	CARREGAR_CUPOM	DEMO-T50-41	carga-demonstracao
467	26024	2026-12-02 19:23:21.896145	26025	CARREGAR_CUPOM	DEMO-T20-42	carga-demonstracao
468	26026	2026-12-02 19:23:21.902006	26027	CARREGAR_CUPOM	DEMO-T30-42	carga-demonstracao
469	26028	2026-12-02 19:23:21.902006	26029	CARREGAR_CUPOM	DEMO-T35-42	carga-demonstracao
470	26030	2026-12-02 19:23:21.902006	26031	CARREGAR_CUPOM	DEMO-T40-42	carga-demonstracao
471	26032	2026-12-02 19:23:21.918167	26033	CARREGAR_CUPOM	DEMO-T50-42	carga-demonstracao
472	26034	2026-12-02 19:23:21.922172	26035	CARREGAR_CUPOM	DEMO-T20-43	carga-demonstracao
473	26036	2026-12-02 19:23:21.925444	26037	CARREGAR_CUPOM	DEMO-T30-43	carga-demonstracao
474	26038	2026-12-02 19:23:21.92993	26039	CARREGAR_CUPOM	DEMO-T35-43	carga-demonstracao
475	26040	2026-12-02 19:23:21.934201	26041	CARREGAR_CUPOM	DEMO-T40-43	carga-demonstracao
476	26042	2026-12-02 19:23:21.940599	26043	CARREGAR_CUPOM	DEMO-T50-43	carga-demonstracao
477	26044	2026-12-02 19:23:21.943638	26045	CARREGAR_CUPOM	DEMO-T20-44	carga-demonstracao
478	26046	2026-12-02 19:23:21.948919	26047	CARREGAR_CUPOM	DEMO-T30-44	carga-demonstracao
479	26048	2026-12-02 19:23:21.953436	26049	CARREGAR_CUPOM	DEMO-T35-44	carga-demonstracao
480	26050	2026-12-02 19:23:21.960255	26051	CARREGAR_CUPOM	DEMO-T40-44	carga-demonstracao
481	26052	2026-12-02 19:23:21.965659	26053	CARREGAR_CUPOM	DEMO-T50-44	carga-demonstracao
482	26054	2026-12-02 19:23:21.969689	26055	CARREGAR_CUPOM	DEMO-T20-45	carga-demonstracao
483	26056	2026-12-02 19:23:21.974684	26057	CARREGAR_CUPOM	DEMO-T30-45	carga-demonstracao
484	26058	2026-12-02 19:23:21.977039	26059	CARREGAR_CUPOM	DEMO-T35-45	carga-demonstracao
485	26060	2026-12-02 19:23:21.983568	26061	CARREGAR_CUPOM	DEMO-T40-45	carga-demonstracao
486	26062	2026-12-02 19:23:21.987568	26063	CARREGAR_CUPOM	DEMO-T50-45	carga-demonstracao
487	26064	2026-12-02 19:23:21.991569	26065	CARREGAR_CUPOM	DEMO-T20-46	carga-demonstracao
488	26066	2026-12-02 19:23:21.995568	26067	CARREGAR_CUPOM	DEMO-T30-46	carga-demonstracao
489	26068	2026-12-02 19:23:21.9995	26069	CARREGAR_CUPOM	DEMO-T35-46	carga-demonstracao
490	26070	2026-12-02 19:23:22.002742	26071	CARREGAR_CUPOM	DEMO-T40-46	carga-demonstracao
491	26072	2026-12-02 19:23:22.009524	26073	CARREGAR_CUPOM	DEMO-T50-46	carga-demonstracao
492	26074	2026-12-02 19:23:22.017022	26075	CARREGAR_CUPOM	DEMO-T20-47	carga-demonstracao
493	26076	2026-12-02 19:23:22.021038	26077	CARREGAR_CUPOM	DEMO-T30-47	carga-demonstracao
494	26078	2026-12-02 19:23:22.025021	26079	CARREGAR_CUPOM	DEMO-T35-47	carga-demonstracao
495	26080	2026-12-02 19:23:22.029028	26081	CARREGAR_CUPOM	DEMO-T40-47	carga-demonstracao
496	26082	2026-12-02 19:23:22.034074	26083	CARREGAR_CUPOM	DEMO-T50-47	carga-demonstracao
497	26084	2026-12-02 19:23:22.038081	26085	CARREGAR_CUPOM	DEMO-T20-48	carga-demonstracao
498	26086	2026-12-02 19:23:22.043134	26087	CARREGAR_CUPOM	DEMO-T30-48	carga-demonstracao
499	26088	2026-12-02 19:23:22.048888	26089	CARREGAR_CUPOM	DEMO-T35-48	carga-demonstracao
500	26090	2026-12-02 19:23:22.050898	26091	CARREGAR_CUPOM	DEMO-T40-48	carga-demonstracao
501	26092	2026-12-02 19:23:22.056618	26093	CARREGAR_CUPOM	DEMO-T50-48	carga-demonstracao
502	26094	2026-12-02 19:23:22.061376	26095	CARREGAR_CUPOM	DEMO-T20-49	carga-demonstracao
503	26096	2026-12-02 19:23:22.06867	26097	CARREGAR_CUPOM	DEMO-T30-49	carga-demonstracao
504	26098	2026-12-02 19:23:22.07456	26099	CARREGAR_CUPOM	DEMO-T35-49	carga-demonstracao
505	26100	2026-12-02 19:23:22.07848	26101	CARREGAR_CUPOM	DEMO-T40-49	carga-demonstracao
506	26102	2026-12-02 19:23:22.084021	26103	CARREGAR_CUPOM	DEMO-T50-49	carga-demonstracao
507	26104	2026-12-02 19:23:22.08894	26105	CARREGAR_CUPOM	DEMO-T20-50	carga-demonstracao
508	26106	2026-12-02 19:23:22.08894	26107	CARREGAR_CUPOM	DEMO-T30-50	carga-demonstracao
509	26108	2026-12-02 19:23:22.098714	26109	CARREGAR_CUPOM	DEMO-T35-50	carga-demonstracao
510	26110	2026-12-02 19:23:22.106195	26111	CARREGAR_CUPOM	DEMO-T40-50	carga-demonstracao
511	26112	2026-12-02 19:23:22.112397	26113	CARREGAR_CUPOM	DEMO-T50-50	carga-demonstracao
512	26114	2026-12-02 19:23:22.119426	26115	CARREGAR_CUPOM	DEMO-P5	carga-demonstracao
513	26116	2026-12-02 19:23:22.124953	26117	CARREGAR_CUPOM	DEMO-P3	carga-demonstracao
514	26133	2026-12-02 19:38:56.396545	26134	ABRIR_CARRINHO	72fee7ae-77cc-48c3-8950-380a09db06b1	cliente-autenticado/4
515	26135	2026-12-02 19:38:57.024999	26136	ABRIR_CARRINHO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
516	26137	2026-12-02 19:38:58.074253	26138	ADICIONAR_ITEM	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
517	26139	2026-12-02 19:38:59.214711	26140	ADICIONAR_ITEM	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
518	26141	2026-12-02 19:39:00.589967	26142	ADICIONAR_ITEM	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
519	26143	2026-12-02 19:39:01.739261	26144	ADICIONAR_ITEM	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
520	26145	2026-12-02 19:39:03.129692	26146	ADICIONAR_ITEM	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
521	26147	2026-12-02 19:39:05.273219	26148	SELECIONAR_ENDERECO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
522	26149	2026-12-02 19:39:06.424081	26150	SELECIONAR_CUPONS	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
523	26151	2026-12-02 19:39:07.839621	26152	ADICIONAR_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
524	26153	2026-12-02 19:39:09.308959	26154	ADICIONAR_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
525	26155	2026-12-02 19:39:10.805853	26156	ADICIONAR_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
526	26157	2026-12-02 19:39:12.726533	26158	REMOVER_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
527	26159	2026-12-02 19:39:13.541694	26160	REMOVER_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
528	26161	2026-12-02 19:39:14.105388	26162	REMOVER_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
529	26163	2026-12-02 19:39:15.783514	26164	ADICIONAR_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
530	26165	2026-12-02 19:39:17.23237	26166	ADICIONAR_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
531	26167	2026-12-02 19:39:18.953258	26168	ADICIONAR_PAGAMENTO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
532	26169	2026-12-02 19:39:19.662951	26170	UTILIZAR_CUPOM	DEMO-T20-1	operador-local/TABATACRISTINAHENRIQ
533	26171	2026-12-02 19:39:19.711621	26172	VINCULAR_USO_CUPOM	DEMO-T20-1	operador-local/TABATACRISTINAHENRIQ
534	26173	2026-12-02 19:39:19.713608	26174	VINCULAR_PAGAMENTO	18	operador-local/TABATACRISTINAHENRIQ
535	26175	2026-12-02 19:39:19.716022	26176	VINCULAR_PAGAMENTO	19	operador-local/TABATACRISTINAHENRIQ
536	26177	2026-12-02 19:39:19.718022	26178	VINCULAR_PAGAMENTO	20	operador-local/TABATACRISTINAHENRIQ
537	26179	2026-12-02 19:39:19.720025	26180	FINALIZAR_CARRINHO	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
538	26181	2026-12-02 19:39:19.73453	26182	CRIAR_PEDIDO	15	operador-local/TABATACRISTINAHENRIQ
539	26183	2026-12-02 19:39:19.736018	26184	REGISTRAR_TRANSACAO_CLIENTE	4	operador-local/TABATACRISTINAHENRIQ
540	26185	2026-12-02 19:39:23.51695	26186	RETORNO_OPERADORA	18	operador-local/TABATACRISTINAHENRIQ
541	26187	2026-12-02 19:39:23.528847	26188	RETORNO_OPERADORA	19	operador-local/TABATACRISTINAHENRIQ
542	26189	2026-12-02 19:39:23.532849	26190	RETORNO_OPERADORA	20	operador-local/TABATACRISTINAHENRIQ
543	26191	2026-12-02 19:39:23.597141	26192	BAIXAR_ESTOQUE	4	operador-local/TABATACRISTINAHENRIQ
544	26193	2026-12-02 19:39:23.59946	26194	BAIXAR_ESTOQUE	5	operador-local/TABATACRISTINAHENRIQ
545	26195	2026-12-02 19:39:23.602396	26196	BAIXAR_ESTOQUE	6	operador-local/TABATACRISTINAHENRIQ
546	26197	2026-12-02 19:39:23.609493	26198	BAIXAR_ESTOQUE	7	operador-local/TABATACRISTINAHENRIQ
547	26199	2026-12-02 19:39:23.625136	26200	BAIXAR_ESTOQUE	8	operador-local/TABATACRISTINAHENRIQ
548	26201	2026-12-02 19:39:23.650397	26202	CONSUMIR_RESERVA_APROVADA	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
549	26203	2026-12-02 19:39:23.656453	26204	CONSUMIR_RESERVA_APROVADA	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
616	26346	2026-12-02 19:49:31.500737	26347	REGISTRAR_RESPOSTA_CHAT	14	cliente-contexto-2
550	26205	2026-12-02 19:39:23.663589	26206	CONSUMIR_RESERVA_APROVADA	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
551	26207	2026-12-02 19:39:23.666863	26208	CONSUMIR_RESERVA_APROVADA	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
552	26209	2026-12-02 19:39:23.670013	26210	CONSUMIR_RESERVA_APROVADA	78eda2c6-2849-4cc6-87b5-aea891fd1aee	operador-local/TABATACRISTINAHENRIQ
553	26211	2026-12-02 19:39:23.694553	26212	ATUALIZAR_TRANSACAO_CLIENTE	15	operador-local/TABATACRISTINAHENRIQ
554	26213	2026-12-02 19:39:23.698345	26214	VALIDAR_PAGAMENTO	15	operador-local/TABATACRISTINAHENRIQ
555	26220	2026-12-02 19:39:24.922853	26221	ATUALIZAR_TRANSACAO_CLIENTE	15	admin.hf
556	26222	2026-12-02 19:39:24.928869	26223	DESPACHAR_PEDIDO	15	admin.hf
557	26224	2026-12-02 19:39:26.064665	26225	ATUALIZAR_TRANSACAO_CLIENTE	15	admin.hf
558	26226	2026-12-02 19:39:26.116199	26227	CONFIRMAR_ENTREGA	15	admin.hf
559	26228	2026-12-02 19:39:27.880305	26229	SOLICITAR_TROCA	1	operador-local/TABATACRISTINAHENRIQ
560	26230	2026-12-02 19:39:28.848686	26231	NOTIFICAR_AUTORIZACAO_TROCA	1	admin.hf
561	26232	2026-12-02 19:39:28.858365	26233	AUTORIZAR_TROCA	1	admin.hf
562	26234	2026-12-02 19:39:29.766282	26235	REENTRADA_ESTOQUE_TROCA	1	admin.hf
563	26236	2026-12-02 19:39:29.779104	26237	ATUALIZAR_ESTOQUE_TROCA	5	admin.hf
564	26239	2026-12-02 19:39:29.796776	26240	GERAR_CUPOM_TROCA	1	admin.hf
565	26241	2026-12-02 19:39:29.798785	26242	RECEBER_TROCA	1	admin.hf
566	26243	2026-12-02 19:39:30.970504	26244	ABRIR_CARRINHO	79435031-c6f9-4ba8-b004-ed97fc028a96	operador-local/TABATACRISTINAHENRIQ
567	26245	2026-12-02 19:39:31.640753	26246	ADICIONAR_ITEM	79435031-c6f9-4ba8-b004-ed97fc028a96	operador-local/TABATACRISTINAHENRIQ
568	26247	2026-12-02 19:39:33.726965	26248	SELECIONAR_ENDERECO	79435031-c6f9-4ba8-b004-ed97fc028a96	operador-local/TABATACRISTINAHENRIQ
569	26249	2026-12-02 19:39:34.958385	26250	SELECIONAR_CUPONS	79435031-c6f9-4ba8-b004-ed97fc028a96	operador-local/TABATACRISTINAHENRIQ
570	26251	2026-12-02 19:39:35.679936	26252	UTILIZAR_CUPOM	TROCA-77ec6049-8a43-4b5d-abc5-fac184d9a311	operador-local/TABATACRISTINAHENRIQ
571	26253	2026-12-02 19:39:35.68522	26254	GERAR_CUPOM_DIFERENCA	TROCA-497dbf1f-e85e-4f4e-aebe-a93cf4467a49	operador-local/TABATACRISTINAHENRIQ
572	26255	2026-12-02 19:39:35.694719	26256	VINCULAR_USO_CUPOM	TROCA-77ec6049-8a43-4b5d-abc5-fac184d9a311	operador-local/TABATACRISTINAHENRIQ
573	26257	2026-12-02 19:39:35.697419	26258	VINCULAR_ORIGEM_CUPOM	TROCA-497dbf1f-e85e-4f4e-aebe-a93cf4467a49	operador-local/TABATACRISTINAHENRIQ
574	26259	2026-12-02 19:39:35.701068	26260	FINALIZAR_CARRINHO	79435031-c6f9-4ba8-b004-ed97fc028a96	operador-local/TABATACRISTINAHENRIQ
575	26261	2026-12-02 19:39:35.707378	26262	CRIAR_PEDIDO	16	operador-local/TABATACRISTINAHENRIQ
576	26263	2026-12-02 19:39:35.709377	26264	REGISTRAR_TRANSACAO_CLIENTE	4	operador-local/TABATACRISTINAHENRIQ
577	26265	2026-12-02 19:39:36.529318	26266	BAIXAR_ESTOQUE	7	operador-local/TABATACRISTINAHENRIQ
578	26267	2026-12-02 19:39:36.539552	26268	LIBERAR_CUPOM_DIFERENCA	TROCA-497dbf1f-e85e-4f4e-aebe-a93cf4467a49	operador-local/TABATACRISTINAHENRIQ
579	26269	2026-12-02 19:39:36.544552	26270	CONSUMIR_RESERVA_APROVADA	79435031-c6f9-4ba8-b004-ed97fc028a96	operador-local/TABATACRISTINAHENRIQ
580	26271	2026-12-02 19:39:36.548628	26272	ATUALIZAR_TRANSACAO_CLIENTE	16	operador-local/TABATACRISTINAHENRIQ
581	26273	2026-12-02 19:39:36.551546	26274	VALIDAR_PAGAMENTO	16	operador-local/TABATACRISTINAHENRIQ
582	26278	2026-12-02 19:40:10.495342	26279	ABRIR_CARRINHO	2be84b72-1b7c-48bb-840c-501efcbb8934	cliente-autenticado/2
583	26280	2026-12-02 19:41:14.204076	26281	REGISTRAR_RESPOSTA_CHAT	1	cliente-contexto-2
584	26282	2026-12-02 19:41:18.343113	26283	ABRIR_CARRINHO	d08c3e53-b05e-4090-a2d2-9a446d9655ec	cliente-autenticado/2
585	26284	2026-12-02 19:41:19.819957	26285	SALVAR_PREFERENCIAS_CHAT	2	cliente-contexto-2
586	26286	2026-12-02 19:41:37.684173	26287	REGISTRAR_RESPOSTA_CHAT	2	cliente-contexto-2
587	26288	2026-12-02 19:41:40.122686	26289	ABRIR_CARRINHO	bae36a24-6530-4040-9f39-66db0a03bb49	cliente-autenticado/3
588	26290	2026-12-02 19:41:41.421912	26291	SALVAR_PREFERENCIAS_CHAT	3	cliente-contexto-3
589	26292	2026-12-02 19:41:54.322356	26293	REGISTRAR_RESPOSTA_CHAT	3	cliente-contexto-3
590	26294	2026-12-02 19:41:56.814849	26295	ABRIR_CARRINHO	a6e3af95-7521-4cc0-ae70-b11c301f508d	cliente-autenticado/2
591	26296	2026-12-02 19:42:06.745975	26297	REGISTRAR_RESPOSTA_CHAT	4	cliente-contexto-2
592	26298	2026-12-02 19:42:09.350325	26299	ABRIR_CARRINHO	1652c9d9-f7b3-4b3e-8c0e-062138f7f4ee	cliente-autenticado/3
593	26300	2026-12-02 19:42:22.912541	26301	REGISTRAR_RESPOSTA_CHAT	5	cliente-contexto-3
594	26302	2026-12-02 19:42:24.945515	26303	ABRIR_CARRINHO	e110334b-6d56-43f6-b658-fe32079ece57	cliente-autenticado/2
595	26304	2026-12-02 19:42:42.978566	26305	REGISTRAR_RESPOSTA_CHAT	6	cliente-contexto-2
596	26306	2026-12-02 19:42:44.569291	26307	ABRIR_CARRINHO	9fea6330-83bb-41ab-a426-10e31db8b8e6	cliente-autenticado/2
597	26308	2026-12-02 19:42:57.762745	26309	REGISTRAR_RESPOSTA_CHAT	7	cliente-contexto-2
598	26310	2026-12-02 19:42:58.151176	26311	AVALIAR_RESPOSTA_CHAT	7	cliente-contexto-2
599	26312	2026-12-02 19:42:58.918587	26313	AVALIAR_RESPOSTA_CHAT	7	cliente-contexto-2
600	26314	2026-12-02 19:43:01.068294	26315	ABRIR_CARRINHO	d9ed9c4c-c86c-42c7-98b0-1c3067c0a5dc	cliente-autenticado/3
601	26316	2026-12-02 19:43:08.437281	26317	REGISTRAR_RESPOSTA_CHAT	8	cliente-contexto-3
602	26318	2026-12-02 19:47:28.826773	26319	ABRIR_CARRINHO	5d477e2f-7e97-486e-8a4a-aed7d4040107	cliente-autenticado/2
603	26320	2026-12-02 19:47:50.836348	26321	REGISTRAR_RESPOSTA_CHAT	9	cliente-contexto-2
604	26322	2026-12-02 19:47:54.300426	26323	ABRIR_CARRINHO	192cd468-dc54-4749-bf76-0639a41d339d	cliente-autenticado/2
605	26324	2026-12-02 19:47:55.956972	26325	SALVAR_PREFERENCIAS_CHAT	2	cliente-contexto-2
606	26326	2026-12-02 19:48:10.889109	26327	REGISTRAR_RESPOSTA_CHAT	10	cliente-contexto-2
607	26328	2026-12-02 19:48:13.037886	26329	ABRIR_CARRINHO	ff8b5af9-e441-4805-aec8-35dc6e403f80	cliente-autenticado/3
608	26330	2026-12-02 19:48:14.715858	26331	SALVAR_PREFERENCIAS_CHAT	3	cliente-contexto-3
609	26332	2026-12-02 19:48:23.279976	26333	AVISAR_EXPIRACAO_RESERVA	4bbdd628-1ed4-4949-9995-669d565a78fe	sistema-reservas
610	26334	2026-12-02 19:48:25.656737	26335	REGISTRAR_RESPOSTA_CHAT	11	cliente-contexto-3
611	26336	2026-12-02 19:48:28.239853	26337	ABRIR_CARRINHO	042d3d09-e213-484f-8fec-803d698f9b52	cliente-autenticado/2
612	26338	2026-12-02 19:48:46.418898	26339	REGISTRAR_RESPOSTA_CHAT	12	cliente-contexto-2
613	26340	2026-12-02 19:48:48.466215	26341	ABRIR_CARRINHO	ff0f1354-4b2a-4b80-8e50-155f673fde55	cliente-autenticado/3
614	26342	2026-12-02 19:48:56.470428	26343	REGISTRAR_RESPOSTA_CHAT	13	cliente-contexto-3
615	26344	2026-12-02 19:49:13.758096	26345	ABRIR_CARRINHO	5dbab6e5-61d9-438a-892e-0c8f1e0472b3	cliente-autenticado/2
617	26348	2026-12-02 19:49:33.318745	26349	ABRIR_CARRINHO	6cd0aa16-8aae-459a-90c9-ed0c03eb3d37	cliente-autenticado/2
618	26350	2026-12-02 19:49:47.703594	26351	REGISTRAR_RESPOSTA_CHAT	15	cliente-contexto-2
619	26352	2026-12-02 19:49:48.251726	26353	AVALIAR_RESPOSTA_CHAT	15	cliente-contexto-2
620	26354	2026-12-02 19:49:49.022477	26355	AVALIAR_RESPOSTA_CHAT	15	cliente-contexto-2
621	26356	2026-12-02 19:49:51.415561	26357	ABRIR_CARRINHO	267186ea-19d9-45d7-acbc-b9988a11bac9	cliente-autenticado/3
622	26358	2026-12-02 19:50:05.226456	26359	REGISTRAR_RESPOSTA_CHAT	16	cliente-contexto-3
623	26360	2026-12-02 19:50:07.138813	26361	ABRIR_CARRINHO	be31d356-1ebb-4f1b-ab21-728d2435ca3d	cliente-autenticado/2
624	26362	2026-12-03 01:02:47.572473	26363	EXPIRAR_ITEM_CARRINHO	4bbdd628-1ed4-4949-9995-669d565a78fe	sistema-reservas
625	26364	2026-12-03 01:02:47.644766	26365	AVISAR_RESERVA_EXPIRADA	4bbdd628-1ed4-4949-9995-669d565a78fe	sistema-reservas
626	26366	2026-12-03 01:02:47.6536	26367	MARCAR_RESERVA_PEDIDO_EXPIRADA	9	sistema-reservas
627	26368	2026-12-03 01:02:47.655598	26369	EXPIRAR_CARRINHO	4bbdd628-1ed4-4949-9995-669d565a78fe	sistema-reservas
628	26370	2026-12-03 01:03:31.06666	26371	ABRIR_CARRINHO	ea6dc2ab-1239-4b4c-b80b-54272e5c0faa	cliente-autenticado/2
629	26372	2026-12-03 01:04:44.108081	26373	REGISTRAR_RESPOSTA_CHAT	17	cliente-contexto-2
630	26374	2026-12-03 01:04:50.790475	26375	ABRIR_CARRINHO	5a461a37-fce7-48c2-9ffa-e024cf207347	cliente-autenticado/2
631	26376	2026-12-03 01:04:53.128232	26377	SALVAR_PREFERENCIAS_CHAT	2	cliente-contexto-2
632	26378	2026-12-03 01:05:07.300281	26379	REGISTRAR_RESPOSTA_CHAT	18	cliente-contexto-2
633	26380	2026-12-03 01:05:10.867966	26381	ABRIR_CARRINHO	b0c7f68c-406d-4558-b894-7cce4b90d615	cliente-autenticado/3
634	26382	2026-12-03 01:05:12.596649	26383	SALVAR_PREFERENCIAS_CHAT	3	cliente-contexto-3
635	26384	2026-12-03 01:05:25.312278	26385	REGISTRAR_RESPOSTA_CHAT	19	cliente-contexto-3
636	26386	2026-12-03 01:05:29.447855	26387	ABRIR_CARRINHO	e33ac6e2-675e-421f-9963-d998361cc3aa	cliente-autenticado/2
637	26388	2026-12-03 01:05:46.675947	26389	REGISTRAR_RESPOSTA_CHAT	20	cliente-contexto-2
638	26390	2026-12-03 01:05:50.533221	26391	ABRIR_CARRINHO	8aab2201-b111-401e-9e22-46f28df1f75f	cliente-autenticado/3
639	26392	2026-12-03 01:06:07.685396	26393	REGISTRAR_RESPOSTA_CHAT	21	cliente-contexto-3
640	26394	2026-12-03 01:06:10.421755	26395	ABRIR_CARRINHO	10823b09-fe65-4fd3-bbf3-af25600ae0fc	cliente-autenticado/2
641	26396	2026-12-03 01:06:26.944457	26397	REGISTRAR_RESPOSTA_CHAT	22	cliente-contexto-2
642	26398	2026-12-03 01:06:30.153092	26399	ABRIR_CARRINHO	9169d599-8a35-4520-a5d3-cce7a5fb379d	cliente-autenticado/2
643	26400	2026-12-03 01:06:42.631863	26401	REGISTRAR_RESPOSTA_CHAT	23	cliente-contexto-2
644	26402	2026-12-03 01:06:43.265878	26403	AVALIAR_RESPOSTA_CHAT	23	cliente-contexto-2
645	26404	2026-12-03 01:06:44.251059	26405	AVALIAR_RESPOSTA_CHAT	23	cliente-contexto-2
646	26406	2026-12-03 01:06:47.953883	26407	ABRIR_CARRINHO	746763bf-8eba-4a93-b583-b982499c94b6	cliente-autenticado/3
647	26408	2026-12-03 01:07:00.168117	26409	REGISTRAR_RESPOSTA_CHAT	24	cliente-contexto-3
648	26410	2026-12-03 01:07:03.320681	26411	ABRIR_CARRINHO	7fbe0133-f03c-4ab6-b32d-9fd3d5d152e1	cliente-autenticado/2
649	26413	2026-12-03 01:07:55.496638	26414	CADASTRAR_LIVRO	9	operador-local/TABATACRISTINAHENRIQ
650	26415	2026-12-03 01:07:56.491971	26416	ENTRADA_ESTOQUE	10	operador-local/TABATACRISTINAHENRIQ
651	26417	2026-12-03 01:07:56.494035	26418	ATUALIZAR_ESTOQUE_PRECO	9	operador-local/TABATACRISTINAHENRIQ
\.


--
-- Data for Name: pedido_troca; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pedido_troca (id, autorizado_em, chave_solicitacao, quantidade, recebido_em, retornar_estoque, solicitado_em, status, cupom_id, entrada_estoque_id, item_pedido_id, pedido_compra_id) FROM stdin;
1	2026-12-02 19:39:28.841648	49522630-3f52-4653-a7e2-c6932ea0822d	1	2026-12-02 19:39:29.796776	t	2026-12-02 19:39:27.866513	TROCADO	253	9	15	15
\.


--
-- Data for Name: notificacao_troca; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.notificacao_troca (id, data_hora, mensagem, cliente_id, troca_id) FROM stdin;
1	2026-12-02 19:39:28.841648	A troca #1 da compra #15 foi autorizada. Envie o produto para o estabelecimento.	4	1
\.


--
-- Data for Name: pagamento_pedido; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.pagamento_pedido (id, bandeira, cartao_perfil_id, nome_impresso, numero_protegido, referencia_operadora, resultado_operadora, ultimos_digitos, valor, carrinho_id, pedido_id) FROM stdin;
13	Visa	\N	CLIENTE DEMONSTRACAO	M48Za5L2wBMmKjqv:C79R6GNGJ2N+Z1OwdCIuL0aRR4vCeXbiyL9zay3jS0I=	SIM-13-13-ACEITA	ACEITA	1111	179.00	e03d596a-40a9-48c3-823f-ae88cfe29493	13
1	Visa	\N	Cliente demonstração HF	lpSWeXRL/SGn4bTx:qaCim8LPXDTumXWNvhbUw/LYXMPYYHd1zxmw47Y+aMA=	SIM-1-1-ACEITA	ACEITA	1111	34.00	2a87f796-1cb8-4adb-a2b4-fb021cb854ea	1
2	Visa	\N	Cliente demonstração HF	0eqkQdr9I0b2J/un:mQ02rZi762Tf2jb4s0Y/zR8AOkCpnoHg9723UPHBfq0=	SIM-2-2-ACEITA	ACEITA	1111	46.00	b374bf63-26b8-4559-8fe7-412b778e99ec	2
3	Visa	\N	Cliente demonstração HF	6HKgyh2LaS3rNhSV:kR9QxyZpvU426DJVcgtnxxT1/+ACCmHSO29SA951npk=	SIM-3-3-ACEITA	ACEITA	1111	60.00	bd6b9fe0-2622-4b45-860f-e555ccddc8c9	3
14	Visa	\N	CLIENTE DEMONSTRACAO	4oZ9PEOEeM3lw6zi:hJFZrtAXZrgSp518zYQUIgUX14LeyO4HxAVENSdJUQ0=	SIM-14-14-ACEITA	ACEITA	1111	57.90	c95b7c78-cba2-4bfa-afef-c2d61c35900a	14
4	Visa	\N	Cliente demonstração HF	O7oab/zsOGvLEOXP:ySUnwne0BkNDVvjFKtvhSv34vBLQopwXxmechCDV3GQ=	SIM-4-4-ACEITA	ACEITA	1111	34.00	89f42422-820c-46e5-a783-7d3cfb840774	4
5	Visa	\N	Cliente demonstração HF	EnTcSjX9SOPvz/nF:u7aifU7iML50dh1Ob94DN9CrirwlG1EmnZlytntfOfA=	SIM-5-5-ACEITA	ACEITA	1111	22.00	af2efc53-eee7-42d6-831d-0c00807c5422	5
6	Visa	\N	Cliente demonstração HF	QuurRsvZ+CjrK+lK:GcatDFbMJRVl8oATR604DwA7lnjBnYqRz8YGS9CJYNY=	SIM-6-6-ACEITA	ACEITA	1111	66.00	0d45787e-e78c-4541-9d2d-e82047b03a07	6
7	Visa	\N	Cliente demonstração HF	G0uVUyiI+SaMqMef:yuERLudqzv3IreirGI7/yHQFxoaEoafxceKA4U5yrFA=	SIM-7-7-ACEITA	ACEITA	1111	58.00	992659b8-807c-4436-b496-289201912be7	7
8	Visa	\N	Cliente demonstração HF	E3VegDLGNaN65Ujh:TkFZ6w/ZcmfqUNdrZ88NSWmXwZDlniU0MA0syUZ7FuU=	SIM-8-8-ACEITA	ACEITA	1111	34.00	542c1229-410a-4d55-a6cd-787c43992aff	8
9	Visa	\N	Cliente demonstração HF	HOLphjKMSXCFpRd+:18oyoPCOJKwfLcZmpkqDU0WK/oIDE5hPApjZJBgSUcU=	\N	\N	1111	48.00	4bbdd628-1ed4-4949-9995-669d565a78fe	9
10	Visa	\N	Cliente demonstração HF	+GgjfBONPENMmw1W:wj045XSDa/fHc+sbeavlWeqmifsDQLR1Ywpy93NMQvk=	SIM-10-10-RECUSADA	RECUSADA	0002	28.00	3ad2cf29-ff90-4733-99d3-d2a23a4636f7	10
11	Visa	\N	Cliente demonstração HF	mCISSDBBYq+LQs6O:uMPhZCu98PbCoEpyydCQ0Gv28TbBaE66XJksASXvo6w=	SIM-11-11-ACEITA	ACEITA	1111	34.00	4617ca02-e452-4bcd-87e3-827ed9cef128	11
12	Visa	\N	Cliente demonstração HF	x0MvfuXnISA1LFLJ:ZLHWxEYd4mHRylllNZQyoXCskGTPf0rOYgKdK7hO5xA=	SIM-12-12-ACEITA	ACEITA	1111	22.00	25b57c9f-d0fd-4828-a37e-b85cfdbebab2	12
18	Visa	1	Ensaio acadêmico	VqpaZzYgTE/aYU9u:pFr1DzfvNQZVbYHlL+juS6DlNK9bhjpCFnFgAWh47Bs=	SIM-15-18-ACEITA	ACEITA	1111	10.00	78eda2c6-2849-4cc6-87b5-aea891fd1aee	15
19	Mastercard	2	Ensaio acadêmico	gVkAjUZTI9tHfp71:/v2zIeUtrv0f6dEwJV/+Wtu/u8hmLV0/HcHNzfcko3o=	SIM-15-19-ACEITA	ACEITA	4444	10.00	78eda2c6-2849-4cc6-87b5-aea891fd1aee	15
20	Visa	3	Ensaio acadêmico	UuivakfgtB90Y7pS:ELD3WZ7L4FjBmYZK1Uu49nYbTGNKNkbikCUpnH9I+4c=	SIM-15-20-ACEITA	ACEITA	1881	778.60	78eda2c6-2849-4cc6-87b5-aea891fd1aee	15
\.


--
-- Data for Name: preferencia_leitura; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.preferencia_leitura (cliente_id, interesses) FROM stdin;
2	Quero aprender programação e algoritmos.
3	Gosto de literatura e críticas ao poder.
\.


--
-- Data for Name: preferencia_leitura_categoria; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.preferencia_leitura_categoria (cliente_id, categoria) FROM stdin;
2	Tecnologia
3	Literatura
\.


--
-- Data for Name: transacao_cliente; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.transacao_cliente (id, data_hora, descricao, status, valor, cliente_id, pedido_id) FROM stdin;
1	2026-01-05 10:00:00	Pedido #1	ENTREGUE	34.00	1	1
2	2026-01-20 10:00:00	Pedido #2	ENTREGUE	46.00	1	2
3	2026-02-10 10:00:00	Pedido #3	ENTREGUE	60.00	1	3
4	2026-02-20 10:00:00	Pedido #4	ENTREGUE	34.00	1	4
5	2026-03-05 10:00:00	Pedido #5	ENTREGUE	22.00	1	5
6	2026-03-12 10:00:00	Pedido #6	ENTREGUE	66.00	1	6
7	2026-03-20 10:00:00	Pedido #7	ENTREGUE	58.00	1	7
8	2026-10-15 10:00:00	Pedido #8	ENTREGUE	34.00	1	8
9	2026-10-20 10:00:00	Pedido #9	EM PROCESSAMENTO	48.00	1	9
10	2026-10-21 10:00:00	Pedido #10	REPROVADA	28.00	1	10
11	2026-10-22 10:00:00	Pedido #11	APROVADA	34.00	1	11
12	2026-10-23 10:00:00	Pedido #12	EM TRANSPORTE	22.00	1	12
13	2026-12-02 19:23:19.7355	Pedido #13	ENTREGUE	179.00	2	13
14	2026-12-02 19:23:21.090751	Pedido #14	ENTREGUE	57.90	3	14
15	2026-12-02 19:39:19.655857	Pedido #15	ENTREGUE	818.60	4	15
16	2026-12-02 19:39:35.678937	Pedido #16	APROVADA	44.90	4	16
\.


--
-- Data for Name: uso_cupom; Type: TABLE DATA; Schema: public; Owner: -
--

COPY public.uso_cupom (id, valor, cupom_id, pedido_id) FROM stdin;
1	20.00	1	15
2	96.00	253	16
\.


--
-- Name: cartao_cliente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cartao_cliente_id_seq', 3, true);


--
-- Name: cliente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cliente_id_seq', 4, true);


--
-- Name: cupom_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.cupom_id_seq', 254, true);


--
-- Name: endereco_cliente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.endereco_cliente_id_seq', 4, true);


--
-- Name: entrada_estoque_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.entrada_estoque_id_seq', 10, true);


--
-- Name: item_carrinho_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.item_carrinho_id_seq', 20, true);


--
-- Name: item_pedido_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.item_pedido_id_seq', 20, true);


--
-- Name: livro_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.livro_id_seq', 9, true);


--
-- Name: log_cliente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_cliente_id_seq', 12, true);


--
-- Name: log_operacao_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.log_operacao_id_seq', 651, true);


--
-- Name: mensagem_chat_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.mensagem_chat_id_seq', 24, true);


--
-- Name: notificacao_troca_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.notificacao_troca_id_seq', 1, true);


--
-- Name: pagamento_pedido_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pagamento_pedido_id_seq', 20, true);


--
-- Name: pedido_compra_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pedido_compra_id_seq', 16, true);


--
-- Name: pedido_troca_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.pedido_troca_id_seq', 1, true);


--
-- Name: transacao_cliente_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.transacao_cliente_id_seq', 16, true);


--
-- Name: uso_cupom_id_seq; Type: SEQUENCE SET; Schema: public; Owner: -
--

SELECT pg_catalog.setval('public.uso_cupom_id_seq', 2, true);


--
-- Name: 25052..26051; Type: BLOB METADATA; Schema: -; Owner: -
--

SELECT pg_catalog.lo_create('25052');
SELECT pg_catalog.lo_create('25053');
SELECT pg_catalog.lo_create('25054');
SELECT pg_catalog.lo_create('25055');
SELECT pg_catalog.lo_create('25056');
SELECT pg_catalog.lo_create('25057');
SELECT pg_catalog.lo_create('25058');
SELECT pg_catalog.lo_create('25059');
SELECT pg_catalog.lo_create('25060');
SELECT pg_catalog.lo_create('25061');
SELECT pg_catalog.lo_create('25062');
SELECT pg_catalog.lo_create('25063');
SELECT pg_catalog.lo_create('25064');
SELECT pg_catalog.lo_create('25065');
SELECT pg_catalog.lo_create('25066');
SELECT pg_catalog.lo_create('25067');
SELECT pg_catalog.lo_create('25068');
SELECT pg_catalog.lo_create('25069');
SELECT pg_catalog.lo_create('25070');
SELECT pg_catalog.lo_create('25071');
SELECT pg_catalog.lo_create('25072');
SELECT pg_catalog.lo_create('25073');
SELECT pg_catalog.lo_create('25074');
SELECT pg_catalog.lo_create('25075');
SELECT pg_catalog.lo_create('25076');
SELECT pg_catalog.lo_create('25077');
SELECT pg_catalog.lo_create('25078');
SELECT pg_catalog.lo_create('25079');
SELECT pg_catalog.lo_create('25080');
SELECT pg_catalog.lo_create('25081');
SELECT pg_catalog.lo_create('25082');
SELECT pg_catalog.lo_create('25083');
SELECT pg_catalog.lo_create('25084');
SELECT pg_catalog.lo_create('25085');
SELECT pg_catalog.lo_create('25086');
SELECT pg_catalog.lo_create('25087');
SELECT pg_catalog.lo_create('25088');
SELECT pg_catalog.lo_create('25089');
SELECT pg_catalog.lo_create('25090');
SELECT pg_catalog.lo_create('25091');
SELECT pg_catalog.lo_create('25092');
SELECT pg_catalog.lo_create('25093');
SELECT pg_catalog.lo_create('25094');
SELECT pg_catalog.lo_create('25095');
SELECT pg_catalog.lo_create('25096');
SELECT pg_catalog.lo_create('25097');
SELECT pg_catalog.lo_create('25098');
SELECT pg_catalog.lo_create('25099');
SELECT pg_catalog.lo_create('25100');
SELECT pg_catalog.lo_create('25101');
SELECT pg_catalog.lo_create('25102');
SELECT pg_catalog.lo_create('25103');
SELECT pg_catalog.lo_create('25104');
SELECT pg_catalog.lo_create('25105');
SELECT pg_catalog.lo_create('25106');
SELECT pg_catalog.lo_create('25107');
SELECT pg_catalog.lo_create('25108');
SELECT pg_catalog.lo_create('25109');
SELECT pg_catalog.lo_create('25110');
SELECT pg_catalog.lo_create('25111');
SELECT pg_catalog.lo_create('25112');
SELECT pg_catalog.lo_create('25113');
SELECT pg_catalog.lo_create('25114');
SELECT pg_catalog.lo_create('25115');
SELECT pg_catalog.lo_create('25116');
SELECT pg_catalog.lo_create('25117');
SELECT pg_catalog.lo_create('25118');
SELECT pg_catalog.lo_create('25119');
SELECT pg_catalog.lo_create('25120');
SELECT pg_catalog.lo_create('25121');
SELECT pg_catalog.lo_create('25122');
SELECT pg_catalog.lo_create('25123');
SELECT pg_catalog.lo_create('25124');
SELECT pg_catalog.lo_create('25125');
SELECT pg_catalog.lo_create('25126');
SELECT pg_catalog.lo_create('25127');
SELECT pg_catalog.lo_create('25128');
SELECT pg_catalog.lo_create('25129');
SELECT pg_catalog.lo_create('25130');
SELECT pg_catalog.lo_create('25131');
SELECT pg_catalog.lo_create('25132');
SELECT pg_catalog.lo_create('25133');
SELECT pg_catalog.lo_create('25134');
SELECT pg_catalog.lo_create('25135');
SELECT pg_catalog.lo_create('25136');
SELECT pg_catalog.lo_create('25137');
SELECT pg_catalog.lo_create('25138');
SELECT pg_catalog.lo_create('25139');
SELECT pg_catalog.lo_create('25140');
SELECT pg_catalog.lo_create('25141');
SELECT pg_catalog.lo_create('25142');
SELECT pg_catalog.lo_create('25143');
SELECT pg_catalog.lo_create('25144');
SELECT pg_catalog.lo_create('25145');
SELECT pg_catalog.lo_create('25146');
SELECT pg_catalog.lo_create('25147');
SELECT pg_catalog.lo_create('25148');
SELECT pg_catalog.lo_create('25149');
SELECT pg_catalog.lo_create('25150');
SELECT pg_catalog.lo_create('25151');
SELECT pg_catalog.lo_create('25152');
SELECT pg_catalog.lo_create('25153');
SELECT pg_catalog.lo_create('25154');
SELECT pg_catalog.lo_create('25155');
SELECT pg_catalog.lo_create('25156');
SELECT pg_catalog.lo_create('25157');
SELECT pg_catalog.lo_create('25158');
SELECT pg_catalog.lo_create('25159');
SELECT pg_catalog.lo_create('25160');
SELECT pg_catalog.lo_create('25161');
SELECT pg_catalog.lo_create('25162');
SELECT pg_catalog.lo_create('25163');
SELECT pg_catalog.lo_create('25164');
SELECT pg_catalog.lo_create('25165');
SELECT pg_catalog.lo_create('25166');
SELECT pg_catalog.lo_create('25167');
SELECT pg_catalog.lo_create('25168');
SELECT pg_catalog.lo_create('25169');
SELECT pg_catalog.lo_create('25170');
SELECT pg_catalog.lo_create('25171');
SELECT pg_catalog.lo_create('25172');
SELECT pg_catalog.lo_create('25173');
SELECT pg_catalog.lo_create('25174');
SELECT pg_catalog.lo_create('25175');
SELECT pg_catalog.lo_create('25176');
SELECT pg_catalog.lo_create('25177');
SELECT pg_catalog.lo_create('25178');
SELECT pg_catalog.lo_create('25179');
SELECT pg_catalog.lo_create('25180');
SELECT pg_catalog.lo_create('25181');
SELECT pg_catalog.lo_create('25182');
SELECT pg_catalog.lo_create('25183');
SELECT pg_catalog.lo_create('25184');
SELECT pg_catalog.lo_create('25185');
SELECT pg_catalog.lo_create('25186');
SELECT pg_catalog.lo_create('25187');
SELECT pg_catalog.lo_create('25188');
SELECT pg_catalog.lo_create('25189');
SELECT pg_catalog.lo_create('25190');
SELECT pg_catalog.lo_create('25191');
SELECT pg_catalog.lo_create('25192');
SELECT pg_catalog.lo_create('25193');
SELECT pg_catalog.lo_create('25194');
SELECT pg_catalog.lo_create('25195');
SELECT pg_catalog.lo_create('25196');
SELECT pg_catalog.lo_create('25197');
SELECT pg_catalog.lo_create('25198');
SELECT pg_catalog.lo_create('25199');
SELECT pg_catalog.lo_create('25200');
SELECT pg_catalog.lo_create('25201');
SELECT pg_catalog.lo_create('25202');
SELECT pg_catalog.lo_create('25203');
SELECT pg_catalog.lo_create('25204');
SELECT pg_catalog.lo_create('25205');
SELECT pg_catalog.lo_create('25206');
SELECT pg_catalog.lo_create('25207');
SELECT pg_catalog.lo_create('25208');
SELECT pg_catalog.lo_create('25209');
SELECT pg_catalog.lo_create('25210');
SELECT pg_catalog.lo_create('25211');
SELECT pg_catalog.lo_create('25212');
SELECT pg_catalog.lo_create('25213');
SELECT pg_catalog.lo_create('25214');
SELECT pg_catalog.lo_create('25215');
SELECT pg_catalog.lo_create('25216');
SELECT pg_catalog.lo_create('25217');
SELECT pg_catalog.lo_create('25218');
SELECT pg_catalog.lo_create('25219');
SELECT pg_catalog.lo_create('25220');
SELECT pg_catalog.lo_create('25221');
SELECT pg_catalog.lo_create('25222');
SELECT pg_catalog.lo_create('25223');
SELECT pg_catalog.lo_create('25224');
SELECT pg_catalog.lo_create('25225');
SELECT pg_catalog.lo_create('25226');
SELECT pg_catalog.lo_create('25227');
SELECT pg_catalog.lo_create('25228');
SELECT pg_catalog.lo_create('25229');
SELECT pg_catalog.lo_create('25230');
SELECT pg_catalog.lo_create('25231');
SELECT pg_catalog.lo_create('25232');
SELECT pg_catalog.lo_create('25233');
SELECT pg_catalog.lo_create('25234');
SELECT pg_catalog.lo_create('25235');
SELECT pg_catalog.lo_create('25236');
SELECT pg_catalog.lo_create('25237');
SELECT pg_catalog.lo_create('25238');
SELECT pg_catalog.lo_create('25239');
SELECT pg_catalog.lo_create('25240');
SELECT pg_catalog.lo_create('25241');
SELECT pg_catalog.lo_create('25242');
SELECT pg_catalog.lo_create('25243');
SELECT pg_catalog.lo_create('25244');
SELECT pg_catalog.lo_create('25245');
SELECT pg_catalog.lo_create('25246');
SELECT pg_catalog.lo_create('25247');
SELECT pg_catalog.lo_create('25248');
SELECT pg_catalog.lo_create('25249');
SELECT pg_catalog.lo_create('25250');
SELECT pg_catalog.lo_create('25251');
SELECT pg_catalog.lo_create('25252');
SELECT pg_catalog.lo_create('25253');
SELECT pg_catalog.lo_create('25254');
SELECT pg_catalog.lo_create('25255');
SELECT pg_catalog.lo_create('25256');
SELECT pg_catalog.lo_create('25257');
SELECT pg_catalog.lo_create('25258');
SELECT pg_catalog.lo_create('25259');
SELECT pg_catalog.lo_create('25260');
SELECT pg_catalog.lo_create('25261');
SELECT pg_catalog.lo_create('25262');
SELECT pg_catalog.lo_create('25263');
SELECT pg_catalog.lo_create('25264');
SELECT pg_catalog.lo_create('25265');
SELECT pg_catalog.lo_create('25266');
SELECT pg_catalog.lo_create('25267');
SELECT pg_catalog.lo_create('25268');
SELECT pg_catalog.lo_create('25269');
SELECT pg_catalog.lo_create('25270');
SELECT pg_catalog.lo_create('25271');
SELECT pg_catalog.lo_create('25272');
SELECT pg_catalog.lo_create('25273');
SELECT pg_catalog.lo_create('25274');
SELECT pg_catalog.lo_create('25275');
SELECT pg_catalog.lo_create('25276');
SELECT pg_catalog.lo_create('25277');
SELECT pg_catalog.lo_create('25278');
SELECT pg_catalog.lo_create('25279');
SELECT pg_catalog.lo_create('25280');
SELECT pg_catalog.lo_create('25281');
SELECT pg_catalog.lo_create('25282');
SELECT pg_catalog.lo_create('25283');
SELECT pg_catalog.lo_create('25284');
SELECT pg_catalog.lo_create('25285');
SELECT pg_catalog.lo_create('25286');
SELECT pg_catalog.lo_create('25287');
SELECT pg_catalog.lo_create('25288');
SELECT pg_catalog.lo_create('25289');
SELECT pg_catalog.lo_create('25290');
SELECT pg_catalog.lo_create('25291');
SELECT pg_catalog.lo_create('25292');
SELECT pg_catalog.lo_create('25293');
SELECT pg_catalog.lo_create('25294');
SELECT pg_catalog.lo_create('25295');
SELECT pg_catalog.lo_create('25296');
SELECT pg_catalog.lo_create('25297');
SELECT pg_catalog.lo_create('25298');
SELECT pg_catalog.lo_create('25299');
SELECT pg_catalog.lo_create('25300');
SELECT pg_catalog.lo_create('25301');
SELECT pg_catalog.lo_create('25302');
SELECT pg_catalog.lo_create('25303');
SELECT pg_catalog.lo_create('25304');
SELECT pg_catalog.lo_create('25305');
SELECT pg_catalog.lo_create('25306');
SELECT pg_catalog.lo_create('25307');
SELECT pg_catalog.lo_create('25308');
SELECT pg_catalog.lo_create('25309');
SELECT pg_catalog.lo_create('25310');
SELECT pg_catalog.lo_create('25311');
SELECT pg_catalog.lo_create('25312');
SELECT pg_catalog.lo_create('25313');
SELECT pg_catalog.lo_create('25314');
SELECT pg_catalog.lo_create('25315');
SELECT pg_catalog.lo_create('25316');
SELECT pg_catalog.lo_create('25317');
SELECT pg_catalog.lo_create('25318');
SELECT pg_catalog.lo_create('25319');
SELECT pg_catalog.lo_create('25320');
SELECT pg_catalog.lo_create('25321');
SELECT pg_catalog.lo_create('25322');
SELECT pg_catalog.lo_create('25323');
SELECT pg_catalog.lo_create('25324');
SELECT pg_catalog.lo_create('25325');
SELECT pg_catalog.lo_create('25326');
SELECT pg_catalog.lo_create('25327');
SELECT pg_catalog.lo_create('25328');
SELECT pg_catalog.lo_create('25329');
SELECT pg_catalog.lo_create('25330');
SELECT pg_catalog.lo_create('25331');
SELECT pg_catalog.lo_create('25332');
SELECT pg_catalog.lo_create('25333');
SELECT pg_catalog.lo_create('25334');
SELECT pg_catalog.lo_create('25335');
SELECT pg_catalog.lo_create('25336');
SELECT pg_catalog.lo_create('25337');
SELECT pg_catalog.lo_create('25338');
SELECT pg_catalog.lo_create('25339');
SELECT pg_catalog.lo_create('25340');
SELECT pg_catalog.lo_create('25341');
SELECT pg_catalog.lo_create('25342');
SELECT pg_catalog.lo_create('25343');
SELECT pg_catalog.lo_create('25344');
SELECT pg_catalog.lo_create('25345');
SELECT pg_catalog.lo_create('25346');
SELECT pg_catalog.lo_create('25347');
SELECT pg_catalog.lo_create('25348');
SELECT pg_catalog.lo_create('25349');
SELECT pg_catalog.lo_create('25350');
SELECT pg_catalog.lo_create('25351');
SELECT pg_catalog.lo_create('25352');
SELECT pg_catalog.lo_create('25353');
SELECT pg_catalog.lo_create('25354');
SELECT pg_catalog.lo_create('25355');
SELECT pg_catalog.lo_create('25356');
SELECT pg_catalog.lo_create('25357');
SELECT pg_catalog.lo_create('25358');
SELECT pg_catalog.lo_create('25359');
SELECT pg_catalog.lo_create('25360');
SELECT pg_catalog.lo_create('25361');
SELECT pg_catalog.lo_create('25362');
SELECT pg_catalog.lo_create('25363');
SELECT pg_catalog.lo_create('25364');
SELECT pg_catalog.lo_create('25365');
SELECT pg_catalog.lo_create('25366');
SELECT pg_catalog.lo_create('25367');
SELECT pg_catalog.lo_create('25368');
SELECT pg_catalog.lo_create('25369');
SELECT pg_catalog.lo_create('25370');
SELECT pg_catalog.lo_create('25371');
SELECT pg_catalog.lo_create('25372');
SELECT pg_catalog.lo_create('25373');
SELECT pg_catalog.lo_create('25374');
SELECT pg_catalog.lo_create('25375');
SELECT pg_catalog.lo_create('25376');
SELECT pg_catalog.lo_create('25377');
SELECT pg_catalog.lo_create('25378');
SELECT pg_catalog.lo_create('25379');
SELECT pg_catalog.lo_create('25380');
SELECT pg_catalog.lo_create('25381');
SELECT pg_catalog.lo_create('25382');
SELECT pg_catalog.lo_create('25383');
SELECT pg_catalog.lo_create('25384');
SELECT pg_catalog.lo_create('25385');
SELECT pg_catalog.lo_create('25386');
SELECT pg_catalog.lo_create('25387');
SELECT pg_catalog.lo_create('25388');
SELECT pg_catalog.lo_create('25389');
SELECT pg_catalog.lo_create('25390');
SELECT pg_catalog.lo_create('25391');
SELECT pg_catalog.lo_create('25392');
SELECT pg_catalog.lo_create('25393');
SELECT pg_catalog.lo_create('25394');
SELECT pg_catalog.lo_create('25395');
SELECT pg_catalog.lo_create('25396');
SELECT pg_catalog.lo_create('25397');
SELECT pg_catalog.lo_create('25398');
SELECT pg_catalog.lo_create('25399');
SELECT pg_catalog.lo_create('25400');
SELECT pg_catalog.lo_create('25401');
SELECT pg_catalog.lo_create('25402');
SELECT pg_catalog.lo_create('25403');
SELECT pg_catalog.lo_create('25404');
SELECT pg_catalog.lo_create('25405');
SELECT pg_catalog.lo_create('25406');
SELECT pg_catalog.lo_create('25407');
SELECT pg_catalog.lo_create('25408');
SELECT pg_catalog.lo_create('25409');
SELECT pg_catalog.lo_create('25410');
SELECT pg_catalog.lo_create('25411');
SELECT pg_catalog.lo_create('25412');
SELECT pg_catalog.lo_create('25413');
SELECT pg_catalog.lo_create('25414');
SELECT pg_catalog.lo_create('25415');
SELECT pg_catalog.lo_create('25416');
SELECT pg_catalog.lo_create('25417');
SELECT pg_catalog.lo_create('25418');
SELECT pg_catalog.lo_create('25419');
SELECT pg_catalog.lo_create('25420');
SELECT pg_catalog.lo_create('25421');
SELECT pg_catalog.lo_create('25422');
SELECT pg_catalog.lo_create('25423');
SELECT pg_catalog.lo_create('25424');
SELECT pg_catalog.lo_create('25425');
SELECT pg_catalog.lo_create('25426');
SELECT pg_catalog.lo_create('25427');
SELECT pg_catalog.lo_create('25428');
SELECT pg_catalog.lo_create('25429');
SELECT pg_catalog.lo_create('25430');
SELECT pg_catalog.lo_create('25431');
SELECT pg_catalog.lo_create('25432');
SELECT pg_catalog.lo_create('25433');
SELECT pg_catalog.lo_create('25434');
SELECT pg_catalog.lo_create('25435');
SELECT pg_catalog.lo_create('25436');
SELECT pg_catalog.lo_create('25437');
SELECT pg_catalog.lo_create('25438');
SELECT pg_catalog.lo_create('25439');
SELECT pg_catalog.lo_create('25440');
SELECT pg_catalog.lo_create('25441');
SELECT pg_catalog.lo_create('25442');
SELECT pg_catalog.lo_create('25443');
SELECT pg_catalog.lo_create('25444');
SELECT pg_catalog.lo_create('25445');
SELECT pg_catalog.lo_create('25446');
SELECT pg_catalog.lo_create('25447');
SELECT pg_catalog.lo_create('25448');
SELECT pg_catalog.lo_create('25449');
SELECT pg_catalog.lo_create('25450');
SELECT pg_catalog.lo_create('25451');
SELECT pg_catalog.lo_create('25452');
SELECT pg_catalog.lo_create('25453');
SELECT pg_catalog.lo_create('25454');
SELECT pg_catalog.lo_create('25455');
SELECT pg_catalog.lo_create('25456');
SELECT pg_catalog.lo_create('25457');
SELECT pg_catalog.lo_create('25458');
SELECT pg_catalog.lo_create('25459');
SELECT pg_catalog.lo_create('25460');
SELECT pg_catalog.lo_create('25461');
SELECT pg_catalog.lo_create('25462');
SELECT pg_catalog.lo_create('25463');
SELECT pg_catalog.lo_create('25464');
SELECT pg_catalog.lo_create('25465');
SELECT pg_catalog.lo_create('25466');
SELECT pg_catalog.lo_create('25467');
SELECT pg_catalog.lo_create('25468');
SELECT pg_catalog.lo_create('25469');
SELECT pg_catalog.lo_create('25470');
SELECT pg_catalog.lo_create('25471');
SELECT pg_catalog.lo_create('25472');
SELECT pg_catalog.lo_create('25473');
SELECT pg_catalog.lo_create('25474');
SELECT pg_catalog.lo_create('25475');
SELECT pg_catalog.lo_create('25476');
SELECT pg_catalog.lo_create('25477');
SELECT pg_catalog.lo_create('25478');
SELECT pg_catalog.lo_create('25479');
SELECT pg_catalog.lo_create('25480');
SELECT pg_catalog.lo_create('25481');
SELECT pg_catalog.lo_create('25482');
SELECT pg_catalog.lo_create('25483');
SELECT pg_catalog.lo_create('25484');
SELECT pg_catalog.lo_create('25485');
SELECT pg_catalog.lo_create('25486');
SELECT pg_catalog.lo_create('25487');
SELECT pg_catalog.lo_create('25488');
SELECT pg_catalog.lo_create('25489');
SELECT pg_catalog.lo_create('25490');
SELECT pg_catalog.lo_create('25491');
SELECT pg_catalog.lo_create('25492');
SELECT pg_catalog.lo_create('25493');
SELECT pg_catalog.lo_create('25494');
SELECT pg_catalog.lo_create('25495');
SELECT pg_catalog.lo_create('25496');
SELECT pg_catalog.lo_create('25497');
SELECT pg_catalog.lo_create('25498');
SELECT pg_catalog.lo_create('25499');
SELECT pg_catalog.lo_create('25500');
SELECT pg_catalog.lo_create('25501');
SELECT pg_catalog.lo_create('25502');
SELECT pg_catalog.lo_create('25503');
SELECT pg_catalog.lo_create('25504');
SELECT pg_catalog.lo_create('25505');
SELECT pg_catalog.lo_create('25506');
SELECT pg_catalog.lo_create('25507');
SELECT pg_catalog.lo_create('25508');
SELECT pg_catalog.lo_create('25509');
SELECT pg_catalog.lo_create('25510');
SELECT pg_catalog.lo_create('25511');
SELECT pg_catalog.lo_create('25512');
SELECT pg_catalog.lo_create('25513');
SELECT pg_catalog.lo_create('25514');
SELECT pg_catalog.lo_create('25515');
SELECT pg_catalog.lo_create('25516');
SELECT pg_catalog.lo_create('25517');
SELECT pg_catalog.lo_create('25518');
SELECT pg_catalog.lo_create('25519');
SELECT pg_catalog.lo_create('25520');
SELECT pg_catalog.lo_create('25521');
SELECT pg_catalog.lo_create('25522');
SELECT pg_catalog.lo_create('25523');
SELECT pg_catalog.lo_create('25524');
SELECT pg_catalog.lo_create('25525');
SELECT pg_catalog.lo_create('25526');
SELECT pg_catalog.lo_create('25527');
SELECT pg_catalog.lo_create('25528');
SELECT pg_catalog.lo_create('25529');
SELECT pg_catalog.lo_create('25530');
SELECT pg_catalog.lo_create('25531');
SELECT pg_catalog.lo_create('25532');
SELECT pg_catalog.lo_create('25533');
SELECT pg_catalog.lo_create('25534');
SELECT pg_catalog.lo_create('25535');
SELECT pg_catalog.lo_create('25536');
SELECT pg_catalog.lo_create('25537');
SELECT pg_catalog.lo_create('25538');
SELECT pg_catalog.lo_create('25539');
SELECT pg_catalog.lo_create('25540');
SELECT pg_catalog.lo_create('25541');
SELECT pg_catalog.lo_create('25542');
SELECT pg_catalog.lo_create('25543');
SELECT pg_catalog.lo_create('25544');
SELECT pg_catalog.lo_create('25545');
SELECT pg_catalog.lo_create('25546');
SELECT pg_catalog.lo_create('25547');
SELECT pg_catalog.lo_create('25548');
SELECT pg_catalog.lo_create('25549');
SELECT pg_catalog.lo_create('25550');
SELECT pg_catalog.lo_create('25551');
SELECT pg_catalog.lo_create('25552');
SELECT pg_catalog.lo_create('25553');
SELECT pg_catalog.lo_create('25554');
SELECT pg_catalog.lo_create('25555');
SELECT pg_catalog.lo_create('25556');
SELECT pg_catalog.lo_create('25557');
SELECT pg_catalog.lo_create('25558');
SELECT pg_catalog.lo_create('25559');
SELECT pg_catalog.lo_create('25560');
SELECT pg_catalog.lo_create('25561');
SELECT pg_catalog.lo_create('25562');
SELECT pg_catalog.lo_create('25563');
SELECT pg_catalog.lo_create('25564');
SELECT pg_catalog.lo_create('25565');
SELECT pg_catalog.lo_create('25566');
SELECT pg_catalog.lo_create('25567');
SELECT pg_catalog.lo_create('25568');
SELECT pg_catalog.lo_create('25569');
SELECT pg_catalog.lo_create('25570');
SELECT pg_catalog.lo_create('25571');
SELECT pg_catalog.lo_create('25572');
SELECT pg_catalog.lo_create('25573');
SELECT pg_catalog.lo_create('25574');
SELECT pg_catalog.lo_create('25575');
SELECT pg_catalog.lo_create('25576');
SELECT pg_catalog.lo_create('25577');
SELECT pg_catalog.lo_create('25578');
SELECT pg_catalog.lo_create('25579');
SELECT pg_catalog.lo_create('25580');
SELECT pg_catalog.lo_create('25581');
SELECT pg_catalog.lo_create('25582');
SELECT pg_catalog.lo_create('25583');
SELECT pg_catalog.lo_create('25584');
SELECT pg_catalog.lo_create('25585');
SELECT pg_catalog.lo_create('25586');
SELECT pg_catalog.lo_create('25587');
SELECT pg_catalog.lo_create('25588');
SELECT pg_catalog.lo_create('25589');
SELECT pg_catalog.lo_create('25590');
SELECT pg_catalog.lo_create('25591');
SELECT pg_catalog.lo_create('25592');
SELECT pg_catalog.lo_create('25593');
SELECT pg_catalog.lo_create('25594');
SELECT pg_catalog.lo_create('25595');
SELECT pg_catalog.lo_create('25596');
SELECT pg_catalog.lo_create('25597');
SELECT pg_catalog.lo_create('25598');
SELECT pg_catalog.lo_create('25599');
SELECT pg_catalog.lo_create('25600');
SELECT pg_catalog.lo_create('25601');
SELECT pg_catalog.lo_create('25602');
SELECT pg_catalog.lo_create('25603');
SELECT pg_catalog.lo_create('25604');
SELECT pg_catalog.lo_create('25605');
SELECT pg_catalog.lo_create('25606');
SELECT pg_catalog.lo_create('25607');
SELECT pg_catalog.lo_create('25608');
SELECT pg_catalog.lo_create('25609');
SELECT pg_catalog.lo_create('25610');
SELECT pg_catalog.lo_create('25611');
SELECT pg_catalog.lo_create('25612');
SELECT pg_catalog.lo_create('25613');
SELECT pg_catalog.lo_create('25614');
SELECT pg_catalog.lo_create('25615');
SELECT pg_catalog.lo_create('25616');
SELECT pg_catalog.lo_create('25617');
SELECT pg_catalog.lo_create('25618');
SELECT pg_catalog.lo_create('25619');
SELECT pg_catalog.lo_create('25620');
SELECT pg_catalog.lo_create('25621');
SELECT pg_catalog.lo_create('25622');
SELECT pg_catalog.lo_create('25623');
SELECT pg_catalog.lo_create('25624');
SELECT pg_catalog.lo_create('25625');
SELECT pg_catalog.lo_create('25626');
SELECT pg_catalog.lo_create('25627');
SELECT pg_catalog.lo_create('25628');
SELECT pg_catalog.lo_create('25629');
SELECT pg_catalog.lo_create('25630');
SELECT pg_catalog.lo_create('25631');
SELECT pg_catalog.lo_create('25632');
SELECT pg_catalog.lo_create('25633');
SELECT pg_catalog.lo_create('25634');
SELECT pg_catalog.lo_create('25635');
SELECT pg_catalog.lo_create('25636');
SELECT pg_catalog.lo_create('25637');
SELECT pg_catalog.lo_create('25638');
SELECT pg_catalog.lo_create('25639');
SELECT pg_catalog.lo_create('25640');
SELECT pg_catalog.lo_create('25641');
SELECT pg_catalog.lo_create('25642');
SELECT pg_catalog.lo_create('25643');
SELECT pg_catalog.lo_create('25644');
SELECT pg_catalog.lo_create('25645');
SELECT pg_catalog.lo_create('25646');
SELECT pg_catalog.lo_create('25647');
SELECT pg_catalog.lo_create('25648');
SELECT pg_catalog.lo_create('25649');
SELECT pg_catalog.lo_create('25650');
SELECT pg_catalog.lo_create('25651');
SELECT pg_catalog.lo_create('25652');
SELECT pg_catalog.lo_create('25653');
SELECT pg_catalog.lo_create('25654');
SELECT pg_catalog.lo_create('25655');
SELECT pg_catalog.lo_create('25656');
SELECT pg_catalog.lo_create('25657');
SELECT pg_catalog.lo_create('25658');
SELECT pg_catalog.lo_create('25659');
SELECT pg_catalog.lo_create('25660');
SELECT pg_catalog.lo_create('25661');
SELECT pg_catalog.lo_create('25662');
SELECT pg_catalog.lo_create('25663');
SELECT pg_catalog.lo_create('25664');
SELECT pg_catalog.lo_create('25665');
SELECT pg_catalog.lo_create('25666');
SELECT pg_catalog.lo_create('25667');
SELECT pg_catalog.lo_create('25668');
SELECT pg_catalog.lo_create('25669');
SELECT pg_catalog.lo_create('25670');
SELECT pg_catalog.lo_create('25671');
SELECT pg_catalog.lo_create('25672');
SELECT pg_catalog.lo_create('25673');
SELECT pg_catalog.lo_create('25674');
SELECT pg_catalog.lo_create('25675');
SELECT pg_catalog.lo_create('25676');
SELECT pg_catalog.lo_create('25677');
SELECT pg_catalog.lo_create('25678');
SELECT pg_catalog.lo_create('25679');
SELECT pg_catalog.lo_create('25680');
SELECT pg_catalog.lo_create('25681');
SELECT pg_catalog.lo_create('25682');
SELECT pg_catalog.lo_create('25683');
SELECT pg_catalog.lo_create('25684');
SELECT pg_catalog.lo_create('25685');
SELECT pg_catalog.lo_create('25686');
SELECT pg_catalog.lo_create('25687');
SELECT pg_catalog.lo_create('25688');
SELECT pg_catalog.lo_create('25689');
SELECT pg_catalog.lo_create('25690');
SELECT pg_catalog.lo_create('25691');
SELECT pg_catalog.lo_create('25692');
SELECT pg_catalog.lo_create('25693');
SELECT pg_catalog.lo_create('25694');
SELECT pg_catalog.lo_create('25695');
SELECT pg_catalog.lo_create('25696');
SELECT pg_catalog.lo_create('25697');
SELECT pg_catalog.lo_create('25698');
SELECT pg_catalog.lo_create('25699');
SELECT pg_catalog.lo_create('25700');
SELECT pg_catalog.lo_create('25701');
SELECT pg_catalog.lo_create('25702');
SELECT pg_catalog.lo_create('25703');
SELECT pg_catalog.lo_create('25704');
SELECT pg_catalog.lo_create('25705');
SELECT pg_catalog.lo_create('25706');
SELECT pg_catalog.lo_create('25707');
SELECT pg_catalog.lo_create('25708');
SELECT pg_catalog.lo_create('25709');
SELECT pg_catalog.lo_create('25710');
SELECT pg_catalog.lo_create('25711');
SELECT pg_catalog.lo_create('25712');
SELECT pg_catalog.lo_create('25713');
SELECT pg_catalog.lo_create('25714');
SELECT pg_catalog.lo_create('25715');
SELECT pg_catalog.lo_create('25716');
SELECT pg_catalog.lo_create('25717');
SELECT pg_catalog.lo_create('25718');
SELECT pg_catalog.lo_create('25719');
SELECT pg_catalog.lo_create('25720');
SELECT pg_catalog.lo_create('25721');
SELECT pg_catalog.lo_create('25722');
SELECT pg_catalog.lo_create('25723');
SELECT pg_catalog.lo_create('25724');
SELECT pg_catalog.lo_create('25725');
SELECT pg_catalog.lo_create('25726');
SELECT pg_catalog.lo_create('25727');
SELECT pg_catalog.lo_create('25728');
SELECT pg_catalog.lo_create('25729');
SELECT pg_catalog.lo_create('25730');
SELECT pg_catalog.lo_create('25731');
SELECT pg_catalog.lo_create('25732');
SELECT pg_catalog.lo_create('25733');
SELECT pg_catalog.lo_create('25734');
SELECT pg_catalog.lo_create('25735');
SELECT pg_catalog.lo_create('25736');
SELECT pg_catalog.lo_create('25737');
SELECT pg_catalog.lo_create('25738');
SELECT pg_catalog.lo_create('25739');
SELECT pg_catalog.lo_create('25740');
SELECT pg_catalog.lo_create('25741');
SELECT pg_catalog.lo_create('25742');
SELECT pg_catalog.lo_create('25743');
SELECT pg_catalog.lo_create('25744');
SELECT pg_catalog.lo_create('25745');
SELECT pg_catalog.lo_create('25746');
SELECT pg_catalog.lo_create('25747');
SELECT pg_catalog.lo_create('25748');
SELECT pg_catalog.lo_create('25749');
SELECT pg_catalog.lo_create('25750');
SELECT pg_catalog.lo_create('25751');
SELECT pg_catalog.lo_create('25752');
SELECT pg_catalog.lo_create('25753');
SELECT pg_catalog.lo_create('25754');
SELECT pg_catalog.lo_create('25755');
SELECT pg_catalog.lo_create('25756');
SELECT pg_catalog.lo_create('25757');
SELECT pg_catalog.lo_create('25758');
SELECT pg_catalog.lo_create('25759');
SELECT pg_catalog.lo_create('25760');
SELECT pg_catalog.lo_create('25761');
SELECT pg_catalog.lo_create('25762');
SELECT pg_catalog.lo_create('25763');
SELECT pg_catalog.lo_create('25764');
SELECT pg_catalog.lo_create('25765');
SELECT pg_catalog.lo_create('25766');
SELECT pg_catalog.lo_create('25767');
SELECT pg_catalog.lo_create('25768');
SELECT pg_catalog.lo_create('25769');
SELECT pg_catalog.lo_create('25770');
SELECT pg_catalog.lo_create('25771');
SELECT pg_catalog.lo_create('25772');
SELECT pg_catalog.lo_create('25773');
SELECT pg_catalog.lo_create('25774');
SELECT pg_catalog.lo_create('25775');
SELECT pg_catalog.lo_create('25776');
SELECT pg_catalog.lo_create('25777');
SELECT pg_catalog.lo_create('25778');
SELECT pg_catalog.lo_create('25779');
SELECT pg_catalog.lo_create('25780');
SELECT pg_catalog.lo_create('25781');
SELECT pg_catalog.lo_create('25782');
SELECT pg_catalog.lo_create('25783');
SELECT pg_catalog.lo_create('25784');
SELECT pg_catalog.lo_create('25785');
SELECT pg_catalog.lo_create('25786');
SELECT pg_catalog.lo_create('25787');
SELECT pg_catalog.lo_create('25788');
SELECT pg_catalog.lo_create('25789');
SELECT pg_catalog.lo_create('25790');
SELECT pg_catalog.lo_create('25791');
SELECT pg_catalog.lo_create('25792');
SELECT pg_catalog.lo_create('25793');
SELECT pg_catalog.lo_create('25794');
SELECT pg_catalog.lo_create('25795');
SELECT pg_catalog.lo_create('25796');
SELECT pg_catalog.lo_create('25797');
SELECT pg_catalog.lo_create('25798');
SELECT pg_catalog.lo_create('25799');
SELECT pg_catalog.lo_create('25800');
SELECT pg_catalog.lo_create('25801');
SELECT pg_catalog.lo_create('25802');
SELECT pg_catalog.lo_create('25803');
SELECT pg_catalog.lo_create('25804');
SELECT pg_catalog.lo_create('25805');
SELECT pg_catalog.lo_create('25806');
SELECT pg_catalog.lo_create('25807');
SELECT pg_catalog.lo_create('25808');
SELECT pg_catalog.lo_create('25809');
SELECT pg_catalog.lo_create('25810');
SELECT pg_catalog.lo_create('25811');
SELECT pg_catalog.lo_create('25812');
SELECT pg_catalog.lo_create('25813');
SELECT pg_catalog.lo_create('25814');
SELECT pg_catalog.lo_create('25815');
SELECT pg_catalog.lo_create('25816');
SELECT pg_catalog.lo_create('25817');
SELECT pg_catalog.lo_create('25818');
SELECT pg_catalog.lo_create('25819');
SELECT pg_catalog.lo_create('25820');
SELECT pg_catalog.lo_create('25821');
SELECT pg_catalog.lo_create('25822');
SELECT pg_catalog.lo_create('25823');
SELECT pg_catalog.lo_create('25824');
SELECT pg_catalog.lo_create('25825');
SELECT pg_catalog.lo_create('25826');
SELECT pg_catalog.lo_create('25827');
SELECT pg_catalog.lo_create('25828');
SELECT pg_catalog.lo_create('25829');
SELECT pg_catalog.lo_create('25830');
SELECT pg_catalog.lo_create('25831');
SELECT pg_catalog.lo_create('25832');
SELECT pg_catalog.lo_create('25833');
SELECT pg_catalog.lo_create('25834');
SELECT pg_catalog.lo_create('25835');
SELECT pg_catalog.lo_create('25836');
SELECT pg_catalog.lo_create('25837');
SELECT pg_catalog.lo_create('25838');
SELECT pg_catalog.lo_create('25839');
SELECT pg_catalog.lo_create('25840');
SELECT pg_catalog.lo_create('25841');
SELECT pg_catalog.lo_create('25842');
SELECT pg_catalog.lo_create('25843');
SELECT pg_catalog.lo_create('25844');
SELECT pg_catalog.lo_create('25845');
SELECT pg_catalog.lo_create('25846');
SELECT pg_catalog.lo_create('25847');
SELECT pg_catalog.lo_create('25848');
SELECT pg_catalog.lo_create('25849');
SELECT pg_catalog.lo_create('25850');
SELECT pg_catalog.lo_create('25851');
SELECT pg_catalog.lo_create('25852');
SELECT pg_catalog.lo_create('25853');
SELECT pg_catalog.lo_create('25854');
SELECT pg_catalog.lo_create('25855');
SELECT pg_catalog.lo_create('25856');
SELECT pg_catalog.lo_create('25857');
SELECT pg_catalog.lo_create('25858');
SELECT pg_catalog.lo_create('25859');
SELECT pg_catalog.lo_create('25860');
SELECT pg_catalog.lo_create('25861');
SELECT pg_catalog.lo_create('25862');
SELECT pg_catalog.lo_create('25863');
SELECT pg_catalog.lo_create('25864');
SELECT pg_catalog.lo_create('25865');
SELECT pg_catalog.lo_create('25866');
SELECT pg_catalog.lo_create('25867');
SELECT pg_catalog.lo_create('25868');
SELECT pg_catalog.lo_create('25869');
SELECT pg_catalog.lo_create('25870');
SELECT pg_catalog.lo_create('25871');
SELECT pg_catalog.lo_create('25872');
SELECT pg_catalog.lo_create('25873');
SELECT pg_catalog.lo_create('25874');
SELECT pg_catalog.lo_create('25875');
SELECT pg_catalog.lo_create('25876');
SELECT pg_catalog.lo_create('25877');
SELECT pg_catalog.lo_create('25878');
SELECT pg_catalog.lo_create('25879');
SELECT pg_catalog.lo_create('25880');
SELECT pg_catalog.lo_create('25881');
SELECT pg_catalog.lo_create('25882');
SELECT pg_catalog.lo_create('25883');
SELECT pg_catalog.lo_create('25884');
SELECT pg_catalog.lo_create('25885');
SELECT pg_catalog.lo_create('25886');
SELECT pg_catalog.lo_create('25887');
SELECT pg_catalog.lo_create('25888');
SELECT pg_catalog.lo_create('25889');
SELECT pg_catalog.lo_create('25890');
SELECT pg_catalog.lo_create('25891');
SELECT pg_catalog.lo_create('25892');
SELECT pg_catalog.lo_create('25893');
SELECT pg_catalog.lo_create('25894');
SELECT pg_catalog.lo_create('25895');
SELECT pg_catalog.lo_create('25896');
SELECT pg_catalog.lo_create('25897');
SELECT pg_catalog.lo_create('25898');
SELECT pg_catalog.lo_create('25899');
SELECT pg_catalog.lo_create('25900');
SELECT pg_catalog.lo_create('25901');
SELECT pg_catalog.lo_create('25902');
SELECT pg_catalog.lo_create('25903');
SELECT pg_catalog.lo_create('25904');
SELECT pg_catalog.lo_create('25905');
SELECT pg_catalog.lo_create('25906');
SELECT pg_catalog.lo_create('25907');
SELECT pg_catalog.lo_create('25908');
SELECT pg_catalog.lo_create('25909');
SELECT pg_catalog.lo_create('25910');
SELECT pg_catalog.lo_create('25911');
SELECT pg_catalog.lo_create('25912');
SELECT pg_catalog.lo_create('25913');
SELECT pg_catalog.lo_create('25914');
SELECT pg_catalog.lo_create('25915');
SELECT pg_catalog.lo_create('25916');
SELECT pg_catalog.lo_create('25917');
SELECT pg_catalog.lo_create('25918');
SELECT pg_catalog.lo_create('25919');
SELECT pg_catalog.lo_create('25920');
SELECT pg_catalog.lo_create('25921');
SELECT pg_catalog.lo_create('25922');
SELECT pg_catalog.lo_create('25923');
SELECT pg_catalog.lo_create('25924');
SELECT pg_catalog.lo_create('25925');
SELECT pg_catalog.lo_create('25926');
SELECT pg_catalog.lo_create('25927');
SELECT pg_catalog.lo_create('25928');
SELECT pg_catalog.lo_create('25929');
SELECT pg_catalog.lo_create('25930');
SELECT pg_catalog.lo_create('25931');
SELECT pg_catalog.lo_create('25932');
SELECT pg_catalog.lo_create('25933');
SELECT pg_catalog.lo_create('25934');
SELECT pg_catalog.lo_create('25935');
SELECT pg_catalog.lo_create('25936');
SELECT pg_catalog.lo_create('25937');
SELECT pg_catalog.lo_create('25938');
SELECT pg_catalog.lo_create('25939');
SELECT pg_catalog.lo_create('25940');
SELECT pg_catalog.lo_create('25941');
SELECT pg_catalog.lo_create('25942');
SELECT pg_catalog.lo_create('25943');
SELECT pg_catalog.lo_create('25944');
SELECT pg_catalog.lo_create('25945');
SELECT pg_catalog.lo_create('25946');
SELECT pg_catalog.lo_create('25947');
SELECT pg_catalog.lo_create('25948');
SELECT pg_catalog.lo_create('25949');
SELECT pg_catalog.lo_create('25950');
SELECT pg_catalog.lo_create('25951');
SELECT pg_catalog.lo_create('25952');
SELECT pg_catalog.lo_create('25953');
SELECT pg_catalog.lo_create('25954');
SELECT pg_catalog.lo_create('25955');
SELECT pg_catalog.lo_create('25956');
SELECT pg_catalog.lo_create('25957');
SELECT pg_catalog.lo_create('25958');
SELECT pg_catalog.lo_create('25959');
SELECT pg_catalog.lo_create('25960');
SELECT pg_catalog.lo_create('25961');
SELECT pg_catalog.lo_create('25962');
SELECT pg_catalog.lo_create('25963');
SELECT pg_catalog.lo_create('25964');
SELECT pg_catalog.lo_create('25965');
SELECT pg_catalog.lo_create('25966');
SELECT pg_catalog.lo_create('25967');
SELECT pg_catalog.lo_create('25968');
SELECT pg_catalog.lo_create('25969');
SELECT pg_catalog.lo_create('25970');
SELECT pg_catalog.lo_create('25971');
SELECT pg_catalog.lo_create('25972');
SELECT pg_catalog.lo_create('25973');
SELECT pg_catalog.lo_create('25974');
SELECT pg_catalog.lo_create('25975');
SELECT pg_catalog.lo_create('25976');
SELECT pg_catalog.lo_create('25977');
SELECT pg_catalog.lo_create('25978');
SELECT pg_catalog.lo_create('25979');
SELECT pg_catalog.lo_create('25980');
SELECT pg_catalog.lo_create('25981');
SELECT pg_catalog.lo_create('25982');
SELECT pg_catalog.lo_create('25983');
SELECT pg_catalog.lo_create('25984');
SELECT pg_catalog.lo_create('25985');
SELECT pg_catalog.lo_create('25986');
SELECT pg_catalog.lo_create('25987');
SELECT pg_catalog.lo_create('25988');
SELECT pg_catalog.lo_create('25989');
SELECT pg_catalog.lo_create('25990');
SELECT pg_catalog.lo_create('25991');
SELECT pg_catalog.lo_create('25992');
SELECT pg_catalog.lo_create('25993');
SELECT pg_catalog.lo_create('25994');
SELECT pg_catalog.lo_create('25995');
SELECT pg_catalog.lo_create('25996');
SELECT pg_catalog.lo_create('25997');
SELECT pg_catalog.lo_create('25998');
SELECT pg_catalog.lo_create('25999');
SELECT pg_catalog.lo_create('26000');
SELECT pg_catalog.lo_create('26001');
SELECT pg_catalog.lo_create('26002');
SELECT pg_catalog.lo_create('26003');
SELECT pg_catalog.lo_create('26004');
SELECT pg_catalog.lo_create('26005');
SELECT pg_catalog.lo_create('26006');
SELECT pg_catalog.lo_create('26007');
SELECT pg_catalog.lo_create('26008');
SELECT pg_catalog.lo_create('26009');
SELECT pg_catalog.lo_create('26010');
SELECT pg_catalog.lo_create('26011');
SELECT pg_catalog.lo_create('26012');
SELECT pg_catalog.lo_create('26013');
SELECT pg_catalog.lo_create('26014');
SELECT pg_catalog.lo_create('26015');
SELECT pg_catalog.lo_create('26016');
SELECT pg_catalog.lo_create('26017');
SELECT pg_catalog.lo_create('26018');
SELECT pg_catalog.lo_create('26019');
SELECT pg_catalog.lo_create('26020');
SELECT pg_catalog.lo_create('26021');
SELECT pg_catalog.lo_create('26022');
SELECT pg_catalog.lo_create('26023');
SELECT pg_catalog.lo_create('26024');
SELECT pg_catalog.lo_create('26025');
SELECT pg_catalog.lo_create('26026');
SELECT pg_catalog.lo_create('26027');
SELECT pg_catalog.lo_create('26028');
SELECT pg_catalog.lo_create('26029');
SELECT pg_catalog.lo_create('26030');
SELECT pg_catalog.lo_create('26031');
SELECT pg_catalog.lo_create('26032');
SELECT pg_catalog.lo_create('26033');
SELECT pg_catalog.lo_create('26034');
SELECT pg_catalog.lo_create('26035');
SELECT pg_catalog.lo_create('26036');
SELECT pg_catalog.lo_create('26037');
SELECT pg_catalog.lo_create('26038');
SELECT pg_catalog.lo_create('26039');
SELECT pg_catalog.lo_create('26040');
SELECT pg_catalog.lo_create('26041');
SELECT pg_catalog.lo_create('26042');
SELECT pg_catalog.lo_create('26043');
SELECT pg_catalog.lo_create('26044');
SELECT pg_catalog.lo_create('26045');
SELECT pg_catalog.lo_create('26046');
SELECT pg_catalog.lo_create('26047');
SELECT pg_catalog.lo_create('26048');
SELECT pg_catalog.lo_create('26049');
SELECT pg_catalog.lo_create('26050');
SELECT pg_catalog.lo_create('26051');

--
-- Name: 26052..26419; Type: BLOB METADATA; Schema: -; Owner: -
--

SELECT pg_catalog.lo_create('26052');
SELECT pg_catalog.lo_create('26053');
SELECT pg_catalog.lo_create('26054');
SELECT pg_catalog.lo_create('26055');
SELECT pg_catalog.lo_create('26056');
SELECT pg_catalog.lo_create('26057');
SELECT pg_catalog.lo_create('26058');
SELECT pg_catalog.lo_create('26059');
SELECT pg_catalog.lo_create('26060');
SELECT pg_catalog.lo_create('26061');
SELECT pg_catalog.lo_create('26062');
SELECT pg_catalog.lo_create('26063');
SELECT pg_catalog.lo_create('26064');
SELECT pg_catalog.lo_create('26065');
SELECT pg_catalog.lo_create('26066');
SELECT pg_catalog.lo_create('26067');
SELECT pg_catalog.lo_create('26068');
SELECT pg_catalog.lo_create('26069');
SELECT pg_catalog.lo_create('26070');
SELECT pg_catalog.lo_create('26071');
SELECT pg_catalog.lo_create('26072');
SELECT pg_catalog.lo_create('26073');
SELECT pg_catalog.lo_create('26074');
SELECT pg_catalog.lo_create('26075');
SELECT pg_catalog.lo_create('26076');
SELECT pg_catalog.lo_create('26077');
SELECT pg_catalog.lo_create('26078');
SELECT pg_catalog.lo_create('26079');
SELECT pg_catalog.lo_create('26080');
SELECT pg_catalog.lo_create('26081');
SELECT pg_catalog.lo_create('26082');
SELECT pg_catalog.lo_create('26083');
SELECT pg_catalog.lo_create('26084');
SELECT pg_catalog.lo_create('26085');
SELECT pg_catalog.lo_create('26086');
SELECT pg_catalog.lo_create('26087');
SELECT pg_catalog.lo_create('26088');
SELECT pg_catalog.lo_create('26089');
SELECT pg_catalog.lo_create('26090');
SELECT pg_catalog.lo_create('26091');
SELECT pg_catalog.lo_create('26092');
SELECT pg_catalog.lo_create('26093');
SELECT pg_catalog.lo_create('26094');
SELECT pg_catalog.lo_create('26095');
SELECT pg_catalog.lo_create('26096');
SELECT pg_catalog.lo_create('26097');
SELECT pg_catalog.lo_create('26098');
SELECT pg_catalog.lo_create('26099');
SELECT pg_catalog.lo_create('26100');
SELECT pg_catalog.lo_create('26101');
SELECT pg_catalog.lo_create('26102');
SELECT pg_catalog.lo_create('26103');
SELECT pg_catalog.lo_create('26104');
SELECT pg_catalog.lo_create('26105');
SELECT pg_catalog.lo_create('26106');
SELECT pg_catalog.lo_create('26107');
SELECT pg_catalog.lo_create('26108');
SELECT pg_catalog.lo_create('26109');
SELECT pg_catalog.lo_create('26110');
SELECT pg_catalog.lo_create('26111');
SELECT pg_catalog.lo_create('26112');
SELECT pg_catalog.lo_create('26113');
SELECT pg_catalog.lo_create('26114');
SELECT pg_catalog.lo_create('26115');
SELECT pg_catalog.lo_create('26116');
SELECT pg_catalog.lo_create('26117');
SELECT pg_catalog.lo_create('26121');
SELECT pg_catalog.lo_create('26122');
SELECT pg_catalog.lo_create('26123');
SELECT pg_catalog.lo_create('26124');
SELECT pg_catalog.lo_create('26125');
SELECT pg_catalog.lo_create('26126');
SELECT pg_catalog.lo_create('26127');
SELECT pg_catalog.lo_create('26128');
SELECT pg_catalog.lo_create('26129');
SELECT pg_catalog.lo_create('26130');
SELECT pg_catalog.lo_create('26131');
SELECT pg_catalog.lo_create('26132');
SELECT pg_catalog.lo_create('26133');
SELECT pg_catalog.lo_create('26134');
SELECT pg_catalog.lo_create('26135');
SELECT pg_catalog.lo_create('26136');
SELECT pg_catalog.lo_create('26137');
SELECT pg_catalog.lo_create('26138');
SELECT pg_catalog.lo_create('26139');
SELECT pg_catalog.lo_create('26140');
SELECT pg_catalog.lo_create('26141');
SELECT pg_catalog.lo_create('26142');
SELECT pg_catalog.lo_create('26143');
SELECT pg_catalog.lo_create('26144');
SELECT pg_catalog.lo_create('26145');
SELECT pg_catalog.lo_create('26146');
SELECT pg_catalog.lo_create('26147');
SELECT pg_catalog.lo_create('26148');
SELECT pg_catalog.lo_create('26149');
SELECT pg_catalog.lo_create('26150');
SELECT pg_catalog.lo_create('26151');
SELECT pg_catalog.lo_create('26152');
SELECT pg_catalog.lo_create('26153');
SELECT pg_catalog.lo_create('26154');
SELECT pg_catalog.lo_create('26155');
SELECT pg_catalog.lo_create('26156');
SELECT pg_catalog.lo_create('26157');
SELECT pg_catalog.lo_create('26158');
SELECT pg_catalog.lo_create('26159');
SELECT pg_catalog.lo_create('26160');
SELECT pg_catalog.lo_create('26161');
SELECT pg_catalog.lo_create('26162');
SELECT pg_catalog.lo_create('26163');
SELECT pg_catalog.lo_create('26164');
SELECT pg_catalog.lo_create('26165');
SELECT pg_catalog.lo_create('26166');
SELECT pg_catalog.lo_create('26167');
SELECT pg_catalog.lo_create('26168');
SELECT pg_catalog.lo_create('26169');
SELECT pg_catalog.lo_create('26170');
SELECT pg_catalog.lo_create('26171');
SELECT pg_catalog.lo_create('26172');
SELECT pg_catalog.lo_create('26173');
SELECT pg_catalog.lo_create('26174');
SELECT pg_catalog.lo_create('26175');
SELECT pg_catalog.lo_create('26176');
SELECT pg_catalog.lo_create('26177');
SELECT pg_catalog.lo_create('26178');
SELECT pg_catalog.lo_create('26179');
SELECT pg_catalog.lo_create('26180');
SELECT pg_catalog.lo_create('26181');
SELECT pg_catalog.lo_create('26182');
SELECT pg_catalog.lo_create('26183');
SELECT pg_catalog.lo_create('26184');
SELECT pg_catalog.lo_create('26185');
SELECT pg_catalog.lo_create('26186');
SELECT pg_catalog.lo_create('26187');
SELECT pg_catalog.lo_create('26188');
SELECT pg_catalog.lo_create('26189');
SELECT pg_catalog.lo_create('26190');
SELECT pg_catalog.lo_create('26191');
SELECT pg_catalog.lo_create('26192');
SELECT pg_catalog.lo_create('26193');
SELECT pg_catalog.lo_create('26194');
SELECT pg_catalog.lo_create('26195');
SELECT pg_catalog.lo_create('26196');
SELECT pg_catalog.lo_create('26197');
SELECT pg_catalog.lo_create('26198');
SELECT pg_catalog.lo_create('26199');
SELECT pg_catalog.lo_create('26200');
SELECT pg_catalog.lo_create('26201');
SELECT pg_catalog.lo_create('26202');
SELECT pg_catalog.lo_create('26203');
SELECT pg_catalog.lo_create('26204');
SELECT pg_catalog.lo_create('26205');
SELECT pg_catalog.lo_create('26206');
SELECT pg_catalog.lo_create('26207');
SELECT pg_catalog.lo_create('26208');
SELECT pg_catalog.lo_create('26209');
SELECT pg_catalog.lo_create('26210');
SELECT pg_catalog.lo_create('26211');
SELECT pg_catalog.lo_create('26212');
SELECT pg_catalog.lo_create('26213');
SELECT pg_catalog.lo_create('26214');
SELECT pg_catalog.lo_create('26215');
SELECT pg_catalog.lo_create('26216');
SELECT pg_catalog.lo_create('26217');
SELECT pg_catalog.lo_create('26218');
SELECT pg_catalog.lo_create('26219');
SELECT pg_catalog.lo_create('26220');
SELECT pg_catalog.lo_create('26221');
SELECT pg_catalog.lo_create('26222');
SELECT pg_catalog.lo_create('26223');
SELECT pg_catalog.lo_create('26224');
SELECT pg_catalog.lo_create('26225');
SELECT pg_catalog.lo_create('26226');
SELECT pg_catalog.lo_create('26227');
SELECT pg_catalog.lo_create('26228');
SELECT pg_catalog.lo_create('26229');
SELECT pg_catalog.lo_create('26230');
SELECT pg_catalog.lo_create('26231');
SELECT pg_catalog.lo_create('26232');
SELECT pg_catalog.lo_create('26233');
SELECT pg_catalog.lo_create('26234');
SELECT pg_catalog.lo_create('26235');
SELECT pg_catalog.lo_create('26236');
SELECT pg_catalog.lo_create('26237');
SELECT pg_catalog.lo_create('26238');
SELECT pg_catalog.lo_create('26239');
SELECT pg_catalog.lo_create('26240');
SELECT pg_catalog.lo_create('26241');
SELECT pg_catalog.lo_create('26242');
SELECT pg_catalog.lo_create('26243');
SELECT pg_catalog.lo_create('26244');
SELECT pg_catalog.lo_create('26245');
SELECT pg_catalog.lo_create('26246');
SELECT pg_catalog.lo_create('26247');
SELECT pg_catalog.lo_create('26248');
SELECT pg_catalog.lo_create('26249');
SELECT pg_catalog.lo_create('26250');
SELECT pg_catalog.lo_create('26251');
SELECT pg_catalog.lo_create('26252');
SELECT pg_catalog.lo_create('26253');
SELECT pg_catalog.lo_create('26254');
SELECT pg_catalog.lo_create('26255');
SELECT pg_catalog.lo_create('26256');
SELECT pg_catalog.lo_create('26257');
SELECT pg_catalog.lo_create('26258');
SELECT pg_catalog.lo_create('26259');
SELECT pg_catalog.lo_create('26260');
SELECT pg_catalog.lo_create('26261');
SELECT pg_catalog.lo_create('26262');
SELECT pg_catalog.lo_create('26263');
SELECT pg_catalog.lo_create('26264');
SELECT pg_catalog.lo_create('26265');
SELECT pg_catalog.lo_create('26266');
SELECT pg_catalog.lo_create('26267');
SELECT pg_catalog.lo_create('26268');
SELECT pg_catalog.lo_create('26269');
SELECT pg_catalog.lo_create('26270');
SELECT pg_catalog.lo_create('26271');
SELECT pg_catalog.lo_create('26272');
SELECT pg_catalog.lo_create('26273');
SELECT pg_catalog.lo_create('26274');
SELECT pg_catalog.lo_create('26275');
SELECT pg_catalog.lo_create('26278');
SELECT pg_catalog.lo_create('26279');
SELECT pg_catalog.lo_create('26280');
SELECT pg_catalog.lo_create('26281');
SELECT pg_catalog.lo_create('26282');
SELECT pg_catalog.lo_create('26283');
SELECT pg_catalog.lo_create('26284');
SELECT pg_catalog.lo_create('26285');
SELECT pg_catalog.lo_create('26286');
SELECT pg_catalog.lo_create('26287');
SELECT pg_catalog.lo_create('26288');
SELECT pg_catalog.lo_create('26289');
SELECT pg_catalog.lo_create('26290');
SELECT pg_catalog.lo_create('26291');
SELECT pg_catalog.lo_create('26292');
SELECT pg_catalog.lo_create('26293');
SELECT pg_catalog.lo_create('26294');
SELECT pg_catalog.lo_create('26295');
SELECT pg_catalog.lo_create('26296');
SELECT pg_catalog.lo_create('26297');
SELECT pg_catalog.lo_create('26298');
SELECT pg_catalog.lo_create('26299');
SELECT pg_catalog.lo_create('26300');
SELECT pg_catalog.lo_create('26301');
SELECT pg_catalog.lo_create('26302');
SELECT pg_catalog.lo_create('26303');
SELECT pg_catalog.lo_create('26304');
SELECT pg_catalog.lo_create('26305');
SELECT pg_catalog.lo_create('26306');
SELECT pg_catalog.lo_create('26307');
SELECT pg_catalog.lo_create('26308');
SELECT pg_catalog.lo_create('26309');
SELECT pg_catalog.lo_create('26310');
SELECT pg_catalog.lo_create('26311');
SELECT pg_catalog.lo_create('26312');
SELECT pg_catalog.lo_create('26313');
SELECT pg_catalog.lo_create('26314');
SELECT pg_catalog.lo_create('26315');
SELECT pg_catalog.lo_create('26316');
SELECT pg_catalog.lo_create('26317');
SELECT pg_catalog.lo_create('26318');
SELECT pg_catalog.lo_create('26319');
SELECT pg_catalog.lo_create('26320');
SELECT pg_catalog.lo_create('26321');
SELECT pg_catalog.lo_create('26322');
SELECT pg_catalog.lo_create('26323');
SELECT pg_catalog.lo_create('26324');
SELECT pg_catalog.lo_create('26325');
SELECT pg_catalog.lo_create('26326');
SELECT pg_catalog.lo_create('26327');
SELECT pg_catalog.lo_create('26328');
SELECT pg_catalog.lo_create('26329');
SELECT pg_catalog.lo_create('26330');
SELECT pg_catalog.lo_create('26331');
SELECT pg_catalog.lo_create('26332');
SELECT pg_catalog.lo_create('26333');
SELECT pg_catalog.lo_create('26334');
SELECT pg_catalog.lo_create('26335');
SELECT pg_catalog.lo_create('26336');
SELECT pg_catalog.lo_create('26337');
SELECT pg_catalog.lo_create('26338');
SELECT pg_catalog.lo_create('26339');
SELECT pg_catalog.lo_create('26340');
SELECT pg_catalog.lo_create('26341');
SELECT pg_catalog.lo_create('26342');
SELECT pg_catalog.lo_create('26343');
SELECT pg_catalog.lo_create('26344');
SELECT pg_catalog.lo_create('26345');
SELECT pg_catalog.lo_create('26346');
SELECT pg_catalog.lo_create('26347');
SELECT pg_catalog.lo_create('26348');
SELECT pg_catalog.lo_create('26349');
SELECT pg_catalog.lo_create('26350');
SELECT pg_catalog.lo_create('26351');
SELECT pg_catalog.lo_create('26352');
SELECT pg_catalog.lo_create('26353');
SELECT pg_catalog.lo_create('26354');
SELECT pg_catalog.lo_create('26355');
SELECT pg_catalog.lo_create('26356');
SELECT pg_catalog.lo_create('26357');
SELECT pg_catalog.lo_create('26358');
SELECT pg_catalog.lo_create('26359');
SELECT pg_catalog.lo_create('26360');
SELECT pg_catalog.lo_create('26361');
SELECT pg_catalog.lo_create('26362');
SELECT pg_catalog.lo_create('26363');
SELECT pg_catalog.lo_create('26364');
SELECT pg_catalog.lo_create('26365');
SELECT pg_catalog.lo_create('26366');
SELECT pg_catalog.lo_create('26367');
SELECT pg_catalog.lo_create('26368');
SELECT pg_catalog.lo_create('26369');
SELECT pg_catalog.lo_create('26370');
SELECT pg_catalog.lo_create('26371');
SELECT pg_catalog.lo_create('26372');
SELECT pg_catalog.lo_create('26373');
SELECT pg_catalog.lo_create('26374');
SELECT pg_catalog.lo_create('26375');
SELECT pg_catalog.lo_create('26376');
SELECT pg_catalog.lo_create('26377');
SELECT pg_catalog.lo_create('26378');
SELECT pg_catalog.lo_create('26379');
SELECT pg_catalog.lo_create('26380');
SELECT pg_catalog.lo_create('26381');
SELECT pg_catalog.lo_create('26382');
SELECT pg_catalog.lo_create('26383');
SELECT pg_catalog.lo_create('26384');
SELECT pg_catalog.lo_create('26385');
SELECT pg_catalog.lo_create('26386');
SELECT pg_catalog.lo_create('26387');
SELECT pg_catalog.lo_create('26388');
SELECT pg_catalog.lo_create('26389');
SELECT pg_catalog.lo_create('26390');
SELECT pg_catalog.lo_create('26391');
SELECT pg_catalog.lo_create('26392');
SELECT pg_catalog.lo_create('26393');
SELECT pg_catalog.lo_create('26394');
SELECT pg_catalog.lo_create('26395');
SELECT pg_catalog.lo_create('26396');
SELECT pg_catalog.lo_create('26397');
SELECT pg_catalog.lo_create('26398');
SELECT pg_catalog.lo_create('26399');
SELECT pg_catalog.lo_create('26400');
SELECT pg_catalog.lo_create('26401');
SELECT pg_catalog.lo_create('26402');
SELECT pg_catalog.lo_create('26403');
SELECT pg_catalog.lo_create('26404');
SELECT pg_catalog.lo_create('26405');
SELECT pg_catalog.lo_create('26406');
SELECT pg_catalog.lo_create('26407');
SELECT pg_catalog.lo_create('26408');
SELECT pg_catalog.lo_create('26409');
SELECT pg_catalog.lo_create('26410');
SELECT pg_catalog.lo_create('26411');
SELECT pg_catalog.lo_create('26412');
SELECT pg_catalog.lo_create('26413');
SELECT pg_catalog.lo_create('26414');
SELECT pg_catalog.lo_create('26415');
SELECT pg_catalog.lo_create('26416');
SELECT pg_catalog.lo_create('26417');
SELECT pg_catalog.lo_create('26418');
SELECT pg_catalog.lo_create('26419');

--
-- Data for Name: 25052..26051; Type: BLOBS; Schema: -; Owner: -
--

-- Bloco de objetos grandes participa da transação de restaurar.sql.

SELECT pg_catalog.lo_open('25052', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25053', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d313b206e6f6d653d436c69656e74652064656d6f6e73747261c3a7c3a36f2064652076656e6461732048463b2067656e65726f3d46656d696e696e6f3b206e617363696d656e746f3d313939302d30312d30313b206370663d31303030303030303130383b20656d61696c3d64656d6f6e7374726163616f2e6772616669636f406c697672617269612e6578616d706c653b207469706f54656c65666f6e653d43656c756c61723b206464643d31313b2074656c65666f6e653d3939393939383838383b20617469766f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25054', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25055', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d313b206170656c69646f3d436173612064656d6f6e73747261c3a7c3a36f3b207265736964656e6369613d436173613b207469706f4c6f677261646f75726f3d5275613b206c6f677261646f75726f3d456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f3b206e756d65726f3d3130303b2062616972726f3d43656e74726f3b206365703d30383730303030303b206369646164653d4d6f676920646173204372757a65733b2065737461646f3d53503b20706169733d42726173696c3b206f627365727661636f65733d3b207265736964656e6369616c3d747275653b20636f6272616e63613d747275653b20656e74726567613d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25056', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25057', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25058', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b2074c3ad74756c6f3d486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303031353b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303031353b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25059', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25060', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d3130303b20637573746f3d31302e30303b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d30312d3031');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25061', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b2074c3ad74756c6f3d486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303031353b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303031353b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25062', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b2074c3ad74756c6f3d486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303031353b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303031353b206573746f7175653d3130303b20637573746f3d31302e30303b20707265c3a76f3d31322e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25063', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25064', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25065', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25066', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b2074c3ad74756c6f3d46756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303032323b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303032323b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25067', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25068', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b207175616e7469646164653d3130303b20637573746f3d31352e30303b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d30312d3031');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25069', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b2074c3ad74756c6f3d46756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303032323b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303032323b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25070', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b2074c3ad74756c6f3d46756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303032323b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303032323b206573746f7175653d3130303b20637573746f3d31352e30303b20707265c3a76f3d31382e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25071', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25072', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25073', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25074', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d333b2074c3ad74756c6f3d506572637572736f732064612048697374c3b3726961202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b48697374c3b37269615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303033393b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303033393b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25075', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25076', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d333b207175616e7469646164653d3130303b20637573746f3d32302e30303b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d30312d3031');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25077', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d333b2074c3ad74756c6f3d506572637572736f732064612048697374c3b3726961202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b48697374c3b37269615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303033393b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303033393b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25078', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d333b2074c3ad74756c6f3d506572637572736f732064612048697374c3b3726961202844656d6f6e73747261c3a7c3a36f293b206175746f723d4175746f722064652064656d6f6e73747261c3a7c3a36f2048463b2063617465676f726961733d5b48697374c3b37269615d3b20616e6f3d323032363b20656469746f72613d456469746f72612044656d6f6e73747261c3a7c3a36f2048463b20656469c3a7c3a36f3d313b204953424e3d393738363530313030303033393b2070c3a167696e61733d3136303b2073696e6f7073653d4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e3b2064696d656e73c3b565733d32312c31342c323b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d393738363530313030303033393b206573746f7175653d3130303b20637573746f3d32302e30303b20707265c3a76f3d32342e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25079', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25080', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25081', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25082', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25083', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3431353532333330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3431353532333330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25084', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3431353532333330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3431353532333330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25085', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3431353532333330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3431353532333330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25086', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3431353532333330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3431353532333330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25087', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3431353532333330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3431353532333330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25088', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25089', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b2066696e616c3d313131313b2076616c6f723d33342e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25090', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3431353532333330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3431353532333330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25091', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3431353532333330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3431353532333330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25092', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25093', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d32342e30303b2066726574653d31302e30303b20746f74616c3d33342e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978324031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25094', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25095', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d32342e30303b2066726574653d31302e30303b20746f74616c3d33342e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978324031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25096', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25097', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d312d312d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25098', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d313030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25099', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b206c6976726f3d313b207175616e7469646164653d323b206573746f7175653d3938');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25100', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d323b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25101', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d323b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25102', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25103', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25104', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25105', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31352e3731393330333530303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25106', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25107', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d31');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25108', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d31');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25109', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25110', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31352e3737343234373530303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25111', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d31');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25112', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454e5452454755453b2070656469646f3d31');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25113', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31352e3737343234373530303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25114', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d313b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31352e3737343234373530303b20656e747265677565456d3d323032362d31322d30325431393a32333a31352e373930323036363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25115', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31352e3536393131353630303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31352e3731393330333530303b20646573706163686f3d323032362d31322d30325431393a32333a31352e3737343234373530303b20656e74726567613d323032362d31322d30325431393a32333a31352e373930323036363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25116', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d30312d30355431303a30303b207374617475733d454e5452454755453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25117', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25118', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25119', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25120', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3938363132383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3938363132383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25121', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3938363132383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3938363132383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25122', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3938363132383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3938363132383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25123', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3938363132383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3938363132383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25124', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3938363132383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3938363132383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d34362e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25125', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25126', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b2066696e616c3d313131313b2076616c6f723d34362e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25127', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3938363132383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3938363132383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d34362e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25128', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31352e3938363132383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31352e3938363132383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d34362e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25129', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25130', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d33362e30303b2066726574653d31302e30303b20746f74616c3d34362e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b322046756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f2978324031382e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25131', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25132', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d33362e30303b2066726574653d31302e30303b20746f74616c3d34362e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b322046756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f2978324031382e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25133', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25134', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d322d322d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25135', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d313030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25136', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b206c6976726f3d323b207175616e7469646164653d323b206573746f7175653d3938');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25137', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b207175616e7469646164653d323b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25138', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b207175616e7469646164653d323b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25139', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25140', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25141', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25142', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31362e3239373336313230303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25143', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25144', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d32');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25145', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d32');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25146', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25147', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3332353838363130303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25148', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d32');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25149', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454e5452454755453b2070656469646f3d32');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25150', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3332353838363130303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25151', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d323b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3332353838363130303b20656e747265677565456d3d323032362d31322d30325431393a32333a31362e333534323137363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25152', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31362e3136353731363130303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31362e3239373336313230303b20646573706163686f3d323032362d31322d30325431393a32333a31362e3332353838363130303b20656e74726567613d323032362d31322d30325431393a32333a31362e333534323137363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25153', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d30312d32305431303a30303b207374617475733d454e5452454755453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25154', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25155', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25156', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25157', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3432303036363230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3432303036363230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25158', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3432303036363230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3432303036363230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25159', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3432303036363230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3432303036363230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25160', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3432303036363230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3432303036363230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25161', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3432303036363230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3432303036363230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d36302e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25162', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25163', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b2066696e616c3d313131313b2076616c6f723d36302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25164', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3432303036363230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3432303036363230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d36302e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25165', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3432303036363230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3432303036363230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d36302e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25166', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25167', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d34382e30303b2066726574653d31322e30303b20746f74616c3d36302e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978344031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25168', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25169', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d34382e30303b2066726574653d31322e30303b20746f74616c3d36302e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978344031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25170', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25171', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d332d332d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25172', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3938');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25173', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b206c6976726f3d313b207175616e7469646164653d343b206573746f7175653d3934');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25174', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d343b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25175', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d343b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25176', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25177', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25178', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25179', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31362e3632343039393630303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25180', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25181', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d33');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25182', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d33');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25183', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25184', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3635383132373530303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25185', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d33');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25186', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454e5452454755453b2070656469646f3d33');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25187', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3635383132373530303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25188', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d333b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3635383132373530303b20656e747265677565456d3d323032362d31322d30325431393a32333a31362e363731333739373030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25189', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31362e3532363736343230303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31362e3632343039393630303b20646573706163686f3d323032362d31322d30325431393a32333a31362e3635383132373530303b20656e74726567613d323032362d31322d30325431393a32333a31362e363731333739373030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25190', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d30322d31305431303a30303b207374617475733d454e5452454755453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25191', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25192', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25193', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25194', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3731393134383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3731393134383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25195', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3731393134383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3731393134383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25196', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3731393134383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3731393134383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25197', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3731393134383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3731393134383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25198', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3731393134383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3731393134383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25199', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25200', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b2066696e616c3d313131313b2076616c6f723d33342e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25201', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3731393134383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3731393134383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25202', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3731393134383b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3731393134383b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25203', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25204', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d32342e30303b2066726574653d31302e30303b20746f74616c3d33342e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3320506572637572736f732064612048697374c3b3726961202844656d6f6e73747261c3a7c3a36f2978314032342e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25205', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25206', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d32342e30303b2066726574653d31302e30303b20746f74616c3d33342e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3320506572637572736f732064612048697374c3b3726961202844656d6f6e73747261c3a7c3a36f2978314032342e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25207', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25208', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d342d342d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25209', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d313030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25210', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b206c6976726f3d333b207175616e7469646164653d313b206573746f7175653d3939');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25211', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d333b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25212', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d333b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25213', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25214', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25215', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25216', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31362e3838383537323330303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25217', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25218', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d34');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25219', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d34');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25220', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25221', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3930393031313730303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25222', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d34');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25223', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454e5452454755453b2070656469646f3d34');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25224', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3930393031313730303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25225', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d343b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31362e3930393031313730303b20656e747265677565456d3d323032362d31322d30325431393a32333a31362e393230373731333030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25226', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31362e3830383332333130303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31362e3838383537323330303b20646573706163686f3d323032362d31322d30325431393a32333a31362e3930393031313730303b20656e74726567613d323032362d31322d30325431393a32333a31362e393230373731333030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25227', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d30322d32305431303a30303b207374617475733d454e5452454755453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25228', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25229', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25230', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25231', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3935323637303230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3935323637303230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25232', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3935323637303230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3935323637303230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25233', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3935323637303230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3935323637303230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25234', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3935323637303230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3935323637303230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25235', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3935323637303230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3935323637303230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d32322e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25236', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25237', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b2066696e616c3d313131313b2076616c6f723d32322e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25238', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3935323637303230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3935323637303230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d32322e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25239', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31362e3935323637303230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31362e3935323637303230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d32322e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25240', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25241', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d31322e30303b2066726574653d31302e30303b20746f74616c3d32322e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978314031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25242', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25243', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d31322e30303b2066726574653d31302e30303b20746f74616c3d32322e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978314031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25244', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25245', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d352d352d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25246', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3934');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25247', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b206c6976726f3d313b207175616e7469646164653d313b206573746f7175653d3933');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25248', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25249', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25250', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25251', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25252', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25253', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31372e3037353438373b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25254', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25255', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d35');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25256', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d35');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25257', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25258', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3130353233303630303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25259', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d35');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25260', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454e5452454755453b2070656469646f3d35');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25261', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3130353233303630303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25262', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d353b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3130353233303630303b20656e747265677565456d3d323032362d31322d30325431393a32333a31372e313136353531363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25263', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31372e3031303735343330303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31372e3037353438373b20646573706163686f3d323032362d31322d30325431393a32333a31372e3130353233303630303b20656e74726567613d323032362d31322d30325431393a32333a31372e313136353531363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25264', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d30332d30355431303a30303b207374617475733d454e5452454755453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25265', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25266', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25267', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25268', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3134383334393430303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3134383334393430303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25269', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3134383334393430303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3134383334393430303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25270', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3134383334393430303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3134383334393430303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25271', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3134383334393430303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3134383334393430303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25272', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3134383334393430303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3134383334393430303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d36362e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25273', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25274', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b2066696e616c3d313131313b2076616c6f723d36362e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25275', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3134383334393430303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3134383334393430303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d36362e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25276', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3134383334393430303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3134383334393430303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d36362e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25277', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25278', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d35342e30303b2066726574653d31322e30303b20746f74616c3d36362e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b322046756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f2978334031382e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25279', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25280', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d35342e30303b2066726574653d31322e30303b20746f74616c3d36362e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b322046756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f2978334031382e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25281', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25282', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d362d362d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25283', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3938');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25284', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b206c6976726f3d323b207175616e7469646164653d333b206573746f7175653d3935');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25285', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b207175616e7469646164653d333b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25286', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b207175616e7469646164653d333b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25287', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25288', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25289', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25290', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31372e3237303839343930303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25291', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25292', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d36');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25293', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d36');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25294', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25295', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3238353838393630303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25296', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d36');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25297', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454e5452454755453b2070656469646f3d36');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25298', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3238353838393630303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25299', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d363b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3238353838393630303b20656e747265677565456d3d323032362d31322d30325431393a32333a31372e333035353631363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25300', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31372e3230343533313b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31372e3237303839343930303b20646573706163686f3d323032362d31322d30325431393a32333a31372e3238353838393630303b20656e74726567613d323032362d31322d30325431393a32333a31372e333035353631363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25301', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d30332d31325431303a30303b207374617475733d454e5452454755453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25302', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25303', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25304', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25305', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3334313135393530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3334313135393530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25306', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3334313135393530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3334313135393530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25307', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3334313135393530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3334313135393530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25308', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3334313135393530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3334313135393530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25309', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3334313135393530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3334313135393530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d35382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25310', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25311', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b2066696e616c3d313131313b2076616c6f723d35382e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25312', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3334313135393530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3334313135393530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d35382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25313', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3378323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3334313135393530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3334313135393530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d35382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25314', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25315', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d34382e30303b2066726574653d31302e30303b20746f74616c3d35382e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3320506572637572736f732064612048697374c3b3726961202844656d6f6e73747261c3a7c3a36f2978324032342e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25316', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25317', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d34382e30303b2066726574653d31302e30303b20746f74616c3d35382e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3320506572637572736f732064612048697374c3b3726961202844656d6f6e73747261c3a7c3a36f2978324032342e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25318', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25319', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d372d372d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25320', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3939');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25321', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b206c6976726f3d333b207175616e7469646164653d323b206573746f7175653d3937');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25322', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d333b207175616e7469646164653d323b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25323', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d333b207175616e7469646164653d323b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25324', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25325', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25326', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25327', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31372e3436323639383930303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25328', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25329', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d37');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25330', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d37');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25331', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25332', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3438383730373130303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25333', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d37');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25334', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454e5452454755453b2070656469646f3d37');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25335', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3438383730373130303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25336', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d373b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3438383730373130303b20656e747265677565456d3d323032362d31322d30325431393a32333a31372e343936393939383030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25337', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31372e3430353235393530303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31372e3436323639383930303b20646573706163686f3d323032362d31322d30325431393a32333a31372e3438383730373130303b20656e74726567613d323032362d31322d30325431393a32333a31372e343936393939383030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25338', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d30332d32305431303a30303b207374617475733d454e5452454755453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25339', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25340', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25341', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25342', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3533383033343830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3533383033343830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25343', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3533383033343830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3533383033343830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25344', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3533383033343830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3533383033343830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25345', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3533383033343830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3533383033343830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25346', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3533383033343830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3533383033343830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25347', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25348', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b2066696e616c3d313131313b2076616c6f723d33342e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25349', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3533383033343830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3533383033343830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25350', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3533383033343830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3533383033343830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25351', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25352', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d32342e30303b2066726574653d31302e30303b20746f74616c3d33342e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978324031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25353', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25354', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d32342e30303b2066726574653d31302e30303b20746f74616c3d33342e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978324031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25355', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25356', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d382d382d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25357', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3933');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25358', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b206c6976726f3d313b207175616e7469646164653d323b206573746f7175653d3931');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25359', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d323b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25360', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d323b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25361', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25362', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25363', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25364', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31372e3636383431393130303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25365', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25366', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d38');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25367', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d38');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25368', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25369', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3638353933353430303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25370', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d38');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25371', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454e5452454755453b2070656469646f3d38');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25372', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3638353933353430303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25373', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d383b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31372e3638353933353430303b20656e747265677565456d3d323032362d31322d30325431393a32333a31372e363835393335343030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25374', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31372e3630353237393630303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31372e3636383431393130303b20646573706163686f3d323032362d31322d30325431393a32333a31372e3638353933353430303b20656e74726567613d323032362d31322d30325431393a32333a31372e363835393335343030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25375', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31302d31355431303a30303b207374617475733d454e5452454755453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25376', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25377', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25378', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25379', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3736303636313630303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3736303636313630303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25380', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3736303636313630303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3736303636313630303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25381', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3736303636313630303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3736303636313630303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25382', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3736303636313630303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3736303636313630303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25383', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3736303636313630303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3736303636313630303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d34382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25384', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25385', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d393b2066696e616c3d313131313b2076616c6f723d34382e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25386', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3736303636313630303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3736303636313630303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d34382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25387', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178333b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3736303636313630303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3736303636313630303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d34382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25388', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25389', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d393b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d33362e30303b2066726574653d31322e30303b20746f74616c3d34382e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978334031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25390', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25391', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d393b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d33362e30303b2066726574653d31322e30303b20746f74616c3d34382e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978334031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25392', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31372e3833353637383830303b2076616c696461c3a7c3a36f3d6e756c6c3b20646573706163686f3d6e756c6c3b20656e74726567613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25393', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31302d32305431303a30303b207374617475733d454d2050524f43455353414d454e544f3b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25394', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25395', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25396', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25397', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3838353539363130303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3838353539363130303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25398', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3838353539363130303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3838353539363130303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25399', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3838353539363130303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3838353539363130303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25400', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3838353539363130303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3838353539363130303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25401', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3838353539363130303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3838353539363130303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20303030323d32382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25402', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25403', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31303b2066696e616c3d303030323b2076616c6f723d32382e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25404', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3838353539363130303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3838353539363130303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20303030323d32382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25405', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3278313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31372e3838353539363130303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31372e3838353539363130303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20303030323d32382e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25406', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25407', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31303b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d31382e30303b2066726574653d31302e30303b20746f74616c3d32382e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b322046756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f2978314031382e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25408', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25409', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31303b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d31382e30303b2066726574653d31302e30303b20746f74616c3d32382e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b322046756e64616d656e746f73206465205465636e6f6c6f676961202844656d6f6e73747261c3a7c3a36f2978314031382e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25410', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25411', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31303b20726573756c7461646f3d52454355534144413b207265666572656e6369613d53494d2d31302d31302d52454355534144413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25412', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25413', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d323b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d747275653b20726574697261646f456d3d323032362d31322d30325431393a32333a31372e3938353339323830303b206d6f7469766f3d436f6d70726120726570726f766164613a2070726f6475746f20646573626c6f71756561646f2065206d616e7469646f20656d206573746f7175652028524e30303238292e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25414', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25415', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d524550524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25416', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31303b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25417', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31303b207374617475733d524550524f564144413b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31372e3938353339323830303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d506167616d656e746f20726563757361646f2070656c61206f70657261646f72612e204573746f717565207072657365727661646f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25418', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31372e3936303836333430303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31372e3938353339323830303b20646573706163686f3d6e756c6c3b20656e74726567613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25419', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31302d32315431303a30303b207374617475733d524550524f564144413b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25420', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25421', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25422', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25423', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3033363937333530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3033363937333530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25424', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3033363937333530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3033363937333530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25425', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3033363937333530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3033363937333530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25426', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3033363937333530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3033363937333530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25427', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3033363937333530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3033363937333530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25428', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25429', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31313b2066696e616c3d313131313b2076616c6f723d33342e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25430', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3033363937333530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3033363937333530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25431', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3033363937333530303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3033363937333530303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d33342e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25432', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25433', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31313b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d32342e30303b2066726574653d31302e30303b20746f74616c3d33342e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978324031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25434', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25435', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31313b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d32342e30303b2066726574653d31302e30303b20746f74616c3d33342e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978324031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25436', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25437', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31313b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d31312d31312d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25438', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3931');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25439', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31313b206c6976726f3d313b207175616e7469646164653d323b206573746f7175653d3839');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25440', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d323b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25441', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d323b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25442', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25443', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25444', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31313b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25445', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31313b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31382e3133353534363930303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25446', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25447', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31382e3038303932323b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31382e3133353534363930303b20646573706163686f3d6e756c6c3b20656e74726567613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25448', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31302d32325431303a30303b207374617475733d4150524f564144413b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25449', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25450', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25451', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25452', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3139373031393330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3139373031393330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25453', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3139373031393330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3139373031393330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25454', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3139373031393330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3139373031393330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25455', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3139373031393330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3139373031393330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25456', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3139373031393330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3139373031393330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d32322e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25457', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25458', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b2066696e616c3d313131313b2076616c6f723d32322e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25459', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3139373031393330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3139373031393330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d32322e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25460', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b206974656e733d5b3178313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31382e3139373031393330303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31382e3139373031393330303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d32322e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25461', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25462', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d31322e30303b2066726574653d31302e30303b20746f74616c3d32322e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978314031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25463', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25464', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b20636c69656e74653d313b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d31322e30303b2066726574653d31302e30303b20746f74616c3d32322e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2064652044656d6f6e73747261c3a7c3a36f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3120486f72697a6f6e746573206461204c697465726174757261202844656d6f6e73747261c3a7c3a36f2978314031322e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25465', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25466', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d31322d31322d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25467', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3839');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25468', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b206c6976726f3d313b207175616e7469646164653d313b206573746f7175653d3838');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25469', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25470', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25471', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25472', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25473', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25474', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31382e3336333235363330303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25475', 131072);
SELECT pg_catalog.lowrite(0, '\x4c6976726f2066696374c3ad63696f20706172612064656d6f6e73747261c3a7c3a36f2061636164c3aa6d69636120646f2068697374c3b37269636f2064652076656e6461732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25476', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d3132');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25477', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d313b207374617475733d454d205452414e53504f5254453b2070656469646f3d3132');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25478', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25479', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31323b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31382e3338373934393230303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25480', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31322d30325431393a32333a31382e3236363135343730303b2076616c696461c3a7c3a36f3d323032362d31322d30325431393a32333a31382e3336333235363330303b20646573706163686f3d323032362d31322d30325431393a32333a31382e3338373934393230303b20656e74726567613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25481', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6d7072613d323032362d31302d32335431303a30303b207374617475733d454d205452414e53504f5254453b2064617461732061636164c3aa6d69636173207061726120524630303535');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25482', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25483', 131072);
SELECT pg_catalog.lowrite(0, '\x33206c6976726f733b2033303020756e696461646573207265636562696461733b2031322070656469646f733b203820454e5452454755453b2070726f6475746f7320656e747265677565733d3237302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25484', 131072);
SELECT pg_catalog.lowrite(0, '\x496e74726f6475c3a7c3a36f207072c3a17469636120c3a02070726f6772616d61c3a7c3a36f20656d20507974686f6e2e2054726162616c68612076617269c3a1766569732c206c69737461732c20636c61737365732065207465737465732c20636f6d2070726f6a65746f73206465206a6f676f732c2076697375616c697a61c3a7c3a36f206465206461646f7320652061706c696361c3a7c3b56573207765622e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25485', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25486', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d343b2074c3ad74756c6f3d437572736f20496e74656e7369766f20646520507974686f6e3b206175746f723d45726963204d6174746865733b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032333b20656469746f72613d4e6f76617465633b20656469c3a7c3a36f3d333b204953424e3d393738383537353232383433323b2070c3a167696e61733d3632343b2073696e6f7073653d496e74726f6475c3a7c3a36f207072c3a17469636120c3a02070726f6772616d61c3a7c3a36f20656d20507974686f6e2e2054726162616c68612076617269c3a1766569732c206c69737461732c20636c61737365732065207465737465732c20636f6d2070726f6a65746f73206465206a6f676f732c2076697375616c697a61c3a7c3a36f206465206461646f7320652061706c696361c3a7c3b56573207765622e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383537353232383433323b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25487', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25488', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d343b207175616e7469646164653d31353b20637573746f3d3134302e38333b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d31322d3032');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25489', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d343b2074c3ad74756c6f3d437572736f20496e74656e7369766f20646520507974686f6e3b206175746f723d45726963204d6174746865733b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032333b20656469746f72613d4e6f76617465633b20656469c3a7c3a36f3d333b204953424e3d393738383537353232383433323b2070c3a167696e61733d3632343b2073696e6f7073653d496e74726f6475c3a7c3a36f207072c3a17469636120c3a02070726f6772616d61c3a7c3a36f20656d20507974686f6e2e2054726162616c68612076617269c3a1766569732c206c69737461732c20636c61737365732065207465737465732c20636f6d2070726f6a65746f73206465206a6f676f732c2076697375616c697a61c3a7c3a36f206465206461646f7320652061706c696361c3a7c3b56573207765622e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383537353232383433323b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25490', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d343b2074c3ad74756c6f3d437572736f20496e74656e7369766f20646520507974686f6e3b206175746f723d45726963204d6174746865733b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032333b20656469746f72613d4e6f76617465633b20656469c3a7c3a36f3d333b204953424e3d393738383537353232383433323b2070c3a167696e61733d3632343b2073696e6f7073653d496e74726f6475c3a7c3a36f207072c3a17469636120c3a02070726f6772616d61c3a7c3a36f20656d20507974686f6e2e2054726162616c68612076617269c3a1766569732c206c69737461732c20636c61737365732065207465737465732c20636f6d2070726f6a65746f73206465206a6f676f732c2076697375616c697a61c3a7c3a36f206465206461646f7320652061706c696361c3a7c3b56573207765622e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383537353232383433323b206573746f7175653d31353b20637573746f3d3134302e38333b20707265c3a76f3d3136392e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25491', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25492', 131072);
SELECT pg_catalog.lowrite(0, '\x68747470733a2f2f6e6f76617465632e636f6d2e62722f6c6976726f732f637572736f2d696e74656e7369766f2d707974686f6e2d3365642f3b20636f6e73756c74613d323032362d31312d32343b20707265636f3d3136392e30303b20637573746f2f6573746f7175652f6d6564696461732061636164c3aa6d69636f73');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25493', 131072);
SELECT pg_catalog.lowrite(0, '\x496e74726f6475c3a7c3a36f207072c3a17469636120c3a02070726f6772616d61c3a7c3a36f20656d20507974686f6e2e2054726162616c68612076617269c3a1766569732c206c69737461732c20636c61737365732065207465737465732c20636f6d2070726f6a65746f73206465206a6f676f732c2076697375616c697a61c3a7c3a36f206465206461646f7320652061706c696361c3a7c3b56573207765622e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25494', 131072);
SELECT pg_catalog.lowrite(0, '\x4775696120696c7573747261646f2064652062757363612c206f7264656e61c3a7c3a36f2c20726563757273c3a36f2c20746162656c617320686173682c20c3a172766f726573206520677261666f732e204170726573656e746120616ec3a16c697365206465206566696369c3aa6e6369612065206578656d706c6f7320656d20507974686f6e207061726120696e696369616e7465732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25495', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25496', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d353b2074c3ad74756c6f3d456e74656e64656e646f20416c676f7269746d6f733b206175746f723d41646974796120592e2042686172676176613b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032363b20656469746f72613d4e6f76617465633b20656469c3a7c3a36f3d323b204953424e3d393738383537353232393239333b2070c3a167696e61733d3332383b2073696e6f7073653d4775696120696c7573747261646f2064652062757363612c206f7264656e61c3a7c3a36f2c20726563757273c3a36f2c20746162656c617320686173682c20c3a172766f726573206520677261666f732e204170726573656e746120616ec3a16c697365206465206566696369c3aa6e6369612065206578656d706c6f7320656d20507974686f6e207061726120696e696369616e7465732e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383537353232393239333b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25497', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25498', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d353b207175616e7469646164653d31353b20637573746f3d38302e30303b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d31322d3032');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25499', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d353b2074c3ad74756c6f3d456e74656e64656e646f20416c676f7269746d6f733b206175746f723d41646974796120592e2042686172676176613b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032363b20656469746f72613d4e6f76617465633b20656469c3a7c3a36f3d323b204953424e3d393738383537353232393239333b2070c3a167696e61733d3332383b2073696e6f7073653d4775696120696c7573747261646f2064652062757363612c206f7264656e61c3a7c3a36f2c20726563757273c3a36f2c20746162656c617320686173682c20c3a172766f726573206520677261666f732e204170726573656e746120616ec3a16c697365206465206566696369c3aa6e6369612065206578656d706c6f7320656d20507974686f6e207061726120696e696369616e7465732e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383537353232393239333b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25500', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d353b2074c3ad74756c6f3d456e74656e64656e646f20416c676f7269746d6f733b206175746f723d41646974796120592e2042686172676176613b2063617465676f726961733d5b5465636e6f6c6f6769615d3b20616e6f3d323032363b20656469746f72613d4e6f76617465633b20656469c3a7c3a36f3d323b204953424e3d393738383537353232393239333b2070c3a167696e61733d3332383b2073696e6f7073653d4775696120696c7573747261646f2064652062757363612c206f7264656e61c3a7c3a36f2c20726563757273c3a36f2c20746162656c617320686173682c20c3a172766f726573206520677261666f732e204170726573656e746120616ec3a16c697365206465206566696369c3aa6e6369612065206578656d706c6f7320656d20507974686f6e207061726120696e696369616e7465732e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383537353232393239333b206573746f7175653d31353b20637573746f3d38302e30303b20707265c3a76f3d39362e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25501', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25502', 131072);
SELECT pg_catalog.lowrite(0, '\x68747470733a2f2f6e6f76617465632e636f6d2e62722f6c6976726f732f656e74656e64656e646f2d616c676f7269746d6f732d3265642f3b20636f6e73756c74613d323032362d31312d32343b20707265636f3d39362e30303b20637573746f2f6573746f7175652f6d6564696461732061636164c3aa6d69636f73');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25503', 131072);
SELECT pg_catalog.lowrite(0, '\x4775696120696c7573747261646f2064652062757363612c206f7264656e61c3a7c3a36f2c20726563757273c3a36f2c20746162656c617320686173682c20c3a172766f726573206520677261666f732e204170726573656e746120616ec3a16c697365206465206566696369c3aa6e6369612065206578656d706c6f7320656d20507974686f6e207061726120696e696369616e7465732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25504', 131072);
SELECT pg_catalog.lowrite(0, '\x526f6d616e63652064697374c3b37069636f20736f6272652057696e73746f6e20536d69746820656d20756d6120736f6369656461646520646520766967696cc3a26e6369612c20636f6e74726f6c65206461206c696e67756167656d2065206d616e6970756c61c3a7c3a36f206461206d656dc3b37269612e2044697363757465206c69626572646164652c2076657264616465206520746f74616c6974617269736d6f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25505', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25506', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d363b2074c3ad74756c6f3d313938343b206175746f723d47656f726765204f7277656c6c3b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323030393b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353931343834393b2070c3a167696e61733d3431363b2073696e6f7073653d526f6d616e63652064697374c3b37069636f20736f6272652057696e73746f6e20536d69746820656d20756d6120736f6369656461646520646520766967696cc3a26e6369612c20636f6e74726f6c65206461206c696e67756167656d2065206d616e6970756c61c3a7c3a36f206461206d656dc3b37269612e2044697363757465206c69626572646164652c2076657264616465206520746f74616c6974617269736d6f2e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353931343834393b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25507', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25508', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d363b207175616e7469646164653d31353b20637573746f3d33392e39323b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d31322d3032');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25509', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d363b2074c3ad74756c6f3d313938343b206175746f723d47656f726765204f7277656c6c3b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323030393b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353931343834393b2070c3a167696e61733d3431363b2073696e6f7073653d526f6d616e63652064697374c3b37069636f20736f6272652057696e73746f6e20536d69746820656d20756d6120736f6369656461646520646520766967696cc3a26e6369612c20636f6e74726f6c65206461206c696e67756167656d2065206d616e6970756c61c3a7c3a36f206461206d656dc3b37269612e2044697363757465206c69626572646164652c2076657264616465206520746f74616c6974617269736d6f2e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353931343834393b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25510', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d363b2074c3ad74756c6f3d313938343b206175746f723d47656f726765204f7277656c6c3b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323030393b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353931343834393b2070c3a167696e61733d3431363b2073696e6f7073653d526f6d616e63652064697374c3b37069636f20736f6272652057696e73746f6e20536d69746820656d20756d6120736f6369656461646520646520766967696cc3a26e6369612c20636f6e74726f6c65206461206c696e67756167656d2065206d616e6970756c61c3a7c3a36f206461206d656dc3b37269612e2044697363757465206c69626572646164652c2076657264616465206520746f74616c6974617269736d6f2e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353931343834393b206573746f7175653d31353b20637573746f3d33392e39323b20707265c3a76f3d34372e3930');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25511', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25512', 131072);
SELECT pg_catalog.lowrite(0, '\x68747470733a2f2f7777772e636f6d70616e6869616461736c65747261732e636f6d2e62722f6c6976726f2f393738383533353931343834392f313938343b20636f6e73756c74613d323032362d31312d32343b20707265636f3d34372e39303b20637573746f2f6573746f7175652f6d6564696461732061636164c3aa6d69636f73');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25513', 131072);
SELECT pg_catalog.lowrite(0, '\x526f6d616e63652064697374c3b37069636f20736f6272652057696e73746f6e20536d69746820656d20756d6120736f6369656461646520646520766967696cc3a26e6369612c20636f6e74726f6c65206461206c696e67756167656d2065206d616e6970756c61c3a7c3a36f206461206d656dc3b37269612e2044697363757465206c69626572646164652c2076657264616465206520746f74616c6974617269736d6f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25514', 131072);
SELECT pg_catalog.lowrite(0, '\x46c3a162756c6120706f6cc3ad7469636120656d2071756520616e696d61697320746f6d616d20756d612066617a656e64612065206f73206e6f766f73206cc3ad646572657320726570726f64757a656d2061206f7072657373c3a36f2e2041626f72646120706f6465722c2070726f706167616e6461206520646573696775616c646164652e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25515', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25516', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d373b2074c3ad74756c6f3d41207265766f6c75c3a7c3a36f20646f7320626963686f733b206175746f723d47656f726765204f7277656c6c3b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323030373b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353930393535353b2070c3a167696e61733d3135323b2073696e6f7073653d46c3a162756c6120706f6cc3ad7469636120656d2071756520616e696d61697320746f6d616d20756d612066617a656e64612065206f73206e6f766f73206cc3ad646572657320726570726f64757a656d2061206f7072657373c3a36f2e2041626f72646120706f6465722c2070726f706167616e6461206520646573696775616c646164652e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353930393535353b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25517', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25518', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d373b207175616e7469646164653d31353b20637573746f3d32392e30383b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d31322d3032');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25519', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d373b2074c3ad74756c6f3d41207265766f6c75c3a7c3a36f20646f7320626963686f733b206175746f723d47656f726765204f7277656c6c3b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323030373b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353930393535353b2070c3a167696e61733d3135323b2073696e6f7073653d46c3a162756c6120706f6cc3ad7469636120656d2071756520616e696d61697320746f6d616d20756d612066617a656e64612065206f73206e6f766f73206cc3ad646572657320726570726f64757a656d2061206f7072657373c3a36f2e2041626f72646120706f6465722c2070726f706167616e6461206520646573696775616c646164652e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353930393535353b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25520', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d373b2074c3ad74756c6f3d41207265766f6c75c3a7c3a36f20646f7320626963686f733b206175746f723d47656f726765204f7277656c6c3b2063617465676f726961733d5b4c6974657261747572615d3b20616e6f3d323030373b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353930393535353b2070c3a167696e61733d3135323b2073696e6f7073653d46c3a162756c6120706f6cc3ad7469636120656d2071756520616e696d61697320746f6d616d20756d612066617a656e64612065206f73206e6f766f73206cc3ad646572657320726570726f64757a656d2061206f7072657373c3a36f2e2041626f72646120706f6465722c2070726f706167616e6461206520646573696775616c646164652e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353930393535353b206573746f7175653d31353b20637573746f3d32392e30383b20707265c3a76f3d33342e3930');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25521', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25522', 131072);
SELECT pg_catalog.lowrite(0, '\x68747470733a2f2f7777772e636f6d70616e6869616461736c65747261732e636f6d2e62722f6c6976726f2f393738383533353930393535352f612d7265766f6c7563616f2d646f732d626963686f733b20636f6e73756c74613d323032362d31312d32343b20707265636f3d33342e39303b20637573746f2f6573746f7175652f6d6564696461732061636164c3aa6d69636f73');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25523', 131072);
SELECT pg_catalog.lowrite(0, '\x46c3a162756c6120706f6cc3ad7469636120656d2071756520616e696d61697320746f6d616d20756d612066617a656e64612065206f73206e6f766f73206cc3ad646572657320726570726f64757a656d2061206f7072657373c3a36f2e2041626f72646120706f6465722c2070726f706167616e6461206520646573696775616c646164652e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25524', 131072);
SELECT pg_catalog.lowrite(0, '\x50616e6f72616d612064612068697374c3b37269612068756d616e612c2064617320736f6369656461646573206465206361c3a761646f7265732d636f6c65746f72657320c3a0206167726963756c747572612c20616f7320696d70c3a972696f73206520c3a0206369c3aa6e6369612e204578706c6f726120636f6f70657261c3a7c3a36f2c206372656ec3a761732065207472616e73666f726d61c3a7c3b5657320736f63696169732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25525', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25526', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d383b2074c3ad74756c6f3d53617069656e7320284e6f766120656469c3a7c3a36f293b206175746f723d597576616c204e6f6168204861726172693b2063617465676f726961733d5b48697374c3b37269615d3b20616e6f3d323032303b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353933333932353b2070c3a167696e61733d3437323b2073696e6f7073653d50616e6f72616d612064612068697374c3b37269612068756d616e612c2064617320736f6369656461646573206465206361c3a761646f7265732d636f6c65746f72657320c3a0206167726963756c747572612c20616f7320696d70c3a972696f73206520c3a0206369c3aa6e6369612e204578706c6f726120636f6f70657261c3a7c3a36f2c206372656ec3a761732065207472616e73666f726d61c3a7c3b5657320736f63696169732e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353933333932353b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25527', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25528', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d383b207175616e7469646164653d31353b20637573746f3d3130382e32353b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d31322d3032');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25529', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d383b2074c3ad74756c6f3d53617069656e7320284e6f766120656469c3a7c3a36f293b206175746f723d597576616c204e6f6168204861726172693b2063617465676f726961733d5b48697374c3b37269615d3b20616e6f3d323032303b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353933333932353b2070c3a167696e61733d3437323b2073696e6f7073653d50616e6f72616d612064612068697374c3b37269612068756d616e612c2064617320736f6369656461646573206465206361c3a761646f7265732d636f6c65746f72657320c3a0206167726963756c747572612c20616f7320696d70c3a972696f73206520c3a0206369c3aa6e6369612e204578706c6f726120636f6f70657261c3a7c3a36f2c206372656ec3a761732065207472616e73666f726d61c3a7c3b5657320736f63696169732e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353933333932353b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25530', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d383b2074c3ad74756c6f3d53617069656e7320284e6f766120656469c3a7c3a36f293b206175746f723d597576616c204e6f6168204861726172693b2063617465676f726961733d5b48697374c3b37269615d3b20616e6f3d323032303b20656469746f72613d436f6d70616e68696120646173204c65747261733b20656469c3a7c3a36f3d313b204953424e3d393738383533353933333932353b2070c3a167696e61733d3437323b2073696e6f7073653d50616e6f72616d612064612068697374c3b37269612068756d616e612c2064617320736f6369656461646573206465206361c3a761646f7265732d636f6c65746f72657320c3a0206167726963756c747572612c20616f7320696d70c3a972696f73206520c3a0206369c3aa6e6369612e204578706c6f726120636f6f70657261c3a7c3a36f2c206372656ec3a761732065207472616e73666f726d61c3a7c3b5657320736f63696169732e3b2064696d656e73c3b565733d32332c31362c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d393738383533353933333932353b206573746f7175653d31353b20637573746f3d3130382e32353b20707265c3a76f3d3132392e3930');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25531', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25532', 131072);
SELECT pg_catalog.lowrite(0, '\x68747470733a2f2f7777772e636f6d70616e6869616461736c65747261732e636f6d2e62722f6c6976726f2f393738383533353933333932352f73617069656e732d6e6f76612d65646963616f3b20636f6e73756c74613d323032362d31312d32343b20707265636f3d3132392e39303b20637573746f2f6573746f7175652f6d6564696461732061636164c3aa6d69636f73');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25533', 131072);
SELECT pg_catalog.lowrite(0, '\x50616e6f72616d612064612068697374c3b37269612068756d616e612c2064617320736f6369656461646573206465206361c3a761646f7265732d636f6c65746f72657320c3a0206167726963756c747572612c20616f7320696d70c3a972696f73206520c3a0206369c3aa6e6369612e204578706c6f726120636f6f70657261c3a7c3a36f2c206372656ec3a761732065207472616e73666f726d61c3a7c3b5657320736f63696169732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25534', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25535', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d323b206e6f6d653d416e61205465636e6f6c6f6769613b2067656e65726f3d46656d696e696e6f3b206e617363696d656e746f3d313939352d30312d30313b206370663d31303030303230303130373b20656d61696c3d616e612e63686174626f74406c697672617269612e6578616d706c653b207469706f54656c65666f6e653d43656c756c61723b206464643d31313b2074656c65666f6e653d3939393939383838383b20617469766f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25536', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25537', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d323b206170656c69646f3d436173612064656d6f6e73747261c3a7c3a36f3b207265736964656e6369613d436173613b207469706f4c6f677261646f75726f3d5275613b206c6f677261646f75726f3d456e64657265c3a76f2041636164c3aa6d69636f3b206e756d65726f3d3130303b2062616972726f3d43656e74726f3b206365703d30383730303030303b206369646164653d4d6f676920646173204372757a65733b2065737461646f3d53503b20706169733d42726173696c3b206f627365727661636f65733d3b207265736964656e6369616c3d747275653b20636f6272616e63613d747275653b20656e74726567613d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25538', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25539', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25540', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25541', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b3478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31392e3730373639373830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31392e3730373639373830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25542', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b3478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31392e3730373639373830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31392e3730373639373830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25543', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b3478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31392e3730373639373830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31392e3730373639373830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25544', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b3478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31392e3730373639373830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31392e3730373639373830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25545', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b3478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31392e3730373639373830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31392e3730373639373830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d3137392e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25546', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25547', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b2066696e616c3d313131313b2076616c6f723d3137392e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25548', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b3478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31392e3730373639373830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31392e3730373639373830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d3137392e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25549', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b3478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a31392e3730373639373830303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a31392e3730373639373830303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d3137392e30305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25550', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25551', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b20636c69656e74653d323b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d3136392e30303b2066726574653d31302e30303b20746f74616c3d3137392e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3420437572736f20496e74656e7369766f20646520507974686f6e7831403136392e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25552', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25553', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b20636c69656e74653d323b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d3136392e30303b2066726574653d31302e30303b20746f74616c3d3137392e30303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3420437572736f20496e74656e7369766f20646520507974686f6e7831403136392e30305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25554', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25555', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d31332d31332d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25556', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25557', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b206c6976726f3d343b207175616e7469646164653d313b206573746f7175653d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25558', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d343b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25559', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d343b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25560', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25561', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25562', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25563', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a31392e3737373239373630303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25564', 131072);
SELECT pg_catalog.lowrite(0, '\x496e74726f6475c3a7c3a36f207072c3a17469636120c3a02070726f6772616d61c3a7c3a36f20656d20507974686f6e2e2054726162616c68612076617269c3a1766569732c206c69737461732c20636c61737365732065207465737465732c20636f6d2070726f6a65746f73206465206a6f676f732c2076697375616c697a61c3a7c3a36f206465206461646f7320652061706c696361c3a7c3b56573207765622e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25565', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d3133');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25566', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b207374617475733d454d205452414e53504f5254453b2070656469646f3d3133');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25567', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25568', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31392e3739353234393830303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25569', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d3133');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25570', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b207374617475733d454e5452454755453b2070656469646f3d3133');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25571', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31392e3739353234393830303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25572', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31333b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a31392e3739353234393830303b20656e747265677565456d3d323032362d31322d30325431393a32333a31392e383034343434313030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25573', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25574', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d333b206e6f6d653d4272756e6f204c6974657261747572613b2067656e65726f3d4d617363756c696e6f3b206e617363696d656e746f3d313939352d30312d30313b206370663d31303030303230303239383b20656d61696c3d6272756e6f2e63686174626f74406c697672617269612e6578616d706c653b207469706f54656c65666f6e653d43656c756c61723b206464643d31313b2074656c65666f6e653d3939393939383838383b20617469766f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25575', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25576', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d333b206170656c69646f3d436173612064656d6f6e73747261c3a7c3a36f3b207265736964656e6369613d436173613b207469706f4c6f677261646f75726f3d5275613b206c6f677261646f75726f3d456e64657265c3a76f2041636164c3aa6d69636f3b206e756d65726f3d3130303b2062616972726f3d43656e74726f3b206365703d30383730303030303b206369646164653d4d6f676920646173204372757a65733b2065737461646f3d53503b20706169733d42726173696c3b206f627365727661636f65733d3b207265736964656e6369616c3d747275653b20636f6272616e63613d747275653b20656e74726567613d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25577', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25578', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25579', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25580', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b3678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a32312e3035323636313930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a32312e3035323636313930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25581', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b3678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a32312e3035323636313930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a32312e3035323636313930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25582', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b3678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a32312e3035323636313930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a32312e3035323636313930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25583', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b3678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a32312e3035323636313930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a32312e3035323636313930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25584', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b3678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a32312e3035323636313930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a32312e3035323636313930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d35372e39305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25585', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25586', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b2066696e616c3d313131313b2076616c6f723d35372e3930');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25587', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b3678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a32312e3035323636313930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a32312e3035323636313930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d35372e39305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25588', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b3678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325431393a35333a32312e3035323636313930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a32333a32312e3035323636313930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d35372e39305d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25589', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25590', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b20636c69656e74653d333b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d34372e39303b2066726574653d31302e30303b20746f74616c3d35372e39303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b36203139383478314034372e39305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25591', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25592', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b20636c69656e74653d333b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d34372e39303b2066726574653d31302e30303b20746f74616c3d35372e39303b206375706f6e733d302e3030205b5d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d436173612064656d6f6e73747261c3a7c3a36f3b20436173613b2052756120456e64657265c3a76f2041636164c3aa6d69636f2c203130303b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b36203139383478314034372e39305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25593', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25594', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d31342d31342d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25595', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25596', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b206c6976726f3d363b207175616e7469646164653d313b206573746f7175653d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25597', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d363b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25598', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d363b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25599', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25600', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25601', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25602', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a32333a32312e3131373935313230303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25603', 131072);
SELECT pg_catalog.lowrite(0, '\x526f6d616e63652064697374c3b37069636f20736f6272652057696e73746f6e20536d69746820656d20756d6120736f6369656461646520646520766967696cc3a26e6369612c20636f6e74726f6c65206461206c696e67756167656d2065206d616e6970756c61c3a7c3a36f206461206d656dc3b37269612e2044697363757465206c69626572646164652c2076657264616465206520746f74616c6974617269736d6f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25604', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25605', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b207374617475733d454d205452414e53504f5254453b2070656469646f3d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25606', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25607', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a32312e3133313834393630303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25608', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25609', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b207374617475733d454e5452454755453b2070656469646f3d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25610', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a32333a32312e3133313834393630303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25611', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31343b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a32333a32312e3133313834393630303b20656e747265677565456d3d323032362d31322d30325431393a32333a32312e313430303837383030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25612', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25613', 131072);
SELECT pg_catalog.lowrite(0, '\x35206c6976726f732072656169733b203520656e747261646173206465206573746f7175653b203220636f6d707261732061636164c3aa6d6963617320454e5452454755453b206e656e68756d20666565646261636b2066616272696361646f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25614', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25615', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25616', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25617', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25618', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25619', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25620', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25621', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25622', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25623', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25624', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25625', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25626', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25627', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25628', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25629', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25630', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25631', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25632', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25633', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25634', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25635', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25636', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25637', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25638', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25639', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25640', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25641', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25642', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25643', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25644', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25645', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25646', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25647', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25648', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25649', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25650', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25651', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25652', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25653', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25654', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25655', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25656', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25657', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25658', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25659', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25660', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25661', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25662', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25663', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25664', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25665', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25666', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25667', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25668', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25669', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25670', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25671', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25672', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25673', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25674', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25675', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25676', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25677', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25678', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25679', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25680', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25681', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25682', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25683', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25684', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25685', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25686', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25687', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25688', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25689', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25690', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25691', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25692', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25693', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25694', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25695', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25696', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25697', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25698', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25699', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25700', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25701', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25702', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25703', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25704', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25705', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25706', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25707', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25708', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25709', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25710', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25711', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25712', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25713', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25714', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25715', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25716', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25717', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25718', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25719', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25720', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25721', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25722', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25723', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25724', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25725', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25726', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25727', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25728', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25729', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25730', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25731', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25732', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25733', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25734', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25735', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25736', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25737', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25738', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25739', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25740', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25741', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25742', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25743', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25744', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25745', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25746', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25747', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25748', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25749', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25750', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25751', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25752', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25753', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25754', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25755', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25756', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25757', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25758', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25759', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25760', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25761', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25762', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25763', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25764', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25765', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25766', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25767', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25768', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25769', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25770', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25771', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25772', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25773', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25774', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25775', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25776', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25777', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25778', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25779', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25780', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25781', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25782', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25783', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25784', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25785', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25786', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25787', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25788', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25789', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25790', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25791', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25792', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25793', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25794', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25795', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25796', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25797', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25798', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25799', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25800', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25801', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25802', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25803', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25804', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25805', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25806', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25807', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25808', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25809', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25810', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25811', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25812', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25813', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25814', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25815', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25816', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25817', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25818', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25819', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25820', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25821', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25822', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25823', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25824', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25825', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25826', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25827', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25828', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25829', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25830', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25831', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25832', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25833', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25834', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25835', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25836', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25837', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25838', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25839', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25840', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25841', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25842', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25843', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25844', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25845', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25846', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25847', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25848', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25849', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25850', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25851', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25852', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25853', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25854', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25855', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25856', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25857', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25858', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25859', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25860', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25861', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25862', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25863', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25864', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25865', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25866', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25867', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25868', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25869', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25870', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25871', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25872', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25873', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25874', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25875', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25876', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25877', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25878', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25879', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25880', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25881', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25882', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25883', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25884', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25885', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25886', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25887', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25888', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25889', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25890', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25891', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25892', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25893', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25894', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25895', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25896', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25897', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25898', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25899', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25900', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25901', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25902', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25903', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25904', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25905', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25906', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25907', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25908', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25909', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25910', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25911', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25912', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25913', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25914', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25915', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25916', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25917', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25918', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25919', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25920', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25921', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25922', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25923', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25924', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25925', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25926', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25927', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25928', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25929', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25930', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25931', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25932', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25933', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25934', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25935', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25936', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25937', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25938', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25939', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25940', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25941', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25942', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25943', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25944', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25945', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25946', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25947', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25948', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25949', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25950', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25951', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25952', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25953', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25954', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25955', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25956', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25957', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25958', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25959', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25960', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25961', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25962', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25963', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25964', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25965', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25966', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25967', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25968', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25969', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25970', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25971', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25972', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25973', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25974', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25975', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25976', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25977', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25978', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25979', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25980', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25981', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25982', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25983', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25984', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25985', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25986', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25987', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25988', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25989', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25990', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25991', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25992', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25993', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25994', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25995', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25996', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25997', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25998', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('25999', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26000', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26001', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26002', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26003', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26004', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26005', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26006', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26007', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26008', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26009', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26010', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26011', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26012', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26013', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26014', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26015', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26016', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26017', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26018', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26019', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26020', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26021', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26022', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26023', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26024', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26025', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26026', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26027', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26028', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26029', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26030', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26031', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26032', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26033', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26034', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26035', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26036', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26037', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26038', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26039', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26040', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26041', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26042', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26043', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26044', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26045', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26046', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26047', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26048', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26049', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26050', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26051', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

-- Bloco de objetos grandes participa da transação de restaurar.sql.

--
-- Data for Name: 26052..26419; Type: BLOBS; Schema: -; Owner: -
--

-- Bloco de objetos grandes participa da transação de restaurar.sql.

SELECT pg_catalog.lo_open('26052', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26053', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26054', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26055', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26056', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26057', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26058', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26059', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26060', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26061', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26062', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26063', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26064', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26065', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26066', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26067', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26068', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26069', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26070', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26071', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26072', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26073', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26074', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26075', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26076', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26077', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26078', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26079', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26080', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26081', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26082', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26083', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26084', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26085', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26086', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26087', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26088', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26089', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26090', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26091', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26092', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26093', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26094', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26095', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26096', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26097', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26098', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26099', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26100', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26101', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26102', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26103', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26104', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26105', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d32302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26106', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26107', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26108', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26109', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d33352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26110', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26111', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d34302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26112', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26113', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d54524f43413b2076616c6f723d35302e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26114', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26115', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d50524f4d4f43494f4e414c3b2076616c6f723d352e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26116', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26117', 131072);
SELECT pg_catalog.lowrite(0, '\x7469706f3d50524f4d4f43494f4e414c3b2076616c6f723d332e30303b207574696c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26121', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26122', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d343b206e6f6d653d436c69656e74652074657374652031313131373138343135333b2067656e65726f3d46656d696e696e6f3b206e617363696d656e746f3d313939352d30352d32303b206370663d31313131373138343135333b20656d61696c3d636c69656e74653131313137313834313533406578656d706c6f2e636f6d3b207469706f54656c65666f6e653d43656c756c61723b206464643d31313b2074656c65666f6e653d3939393939383838383b20617469766f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26123', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26124', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d343b206170656c69646f3d5265736964656e6369616c3b207265736964656e6369613d436173613b207469706f4c6f677261646f75726f3d5275613b206c6f677261646f75726f3d44617320466c6f7265733b206e756d65726f3d3132333b2062616972726f3d43656e74726f3b206365703d30383730303030303b206369646164653d4d6f676920646173204372757a65733b2065737461646f3d53503b20706169733d42726173696c3b206f627365727661636f65733d3b207265736964656e6369616c3d747275653b20636f6272616e63613d747275653b20656e74726567613d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26125', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d343b206170656c69646f3d5265736964656e6369616c3b207265736964656e6369613d436173613b207469706f4c6f677261646f75726f3d5275613b206c6f677261646f75726f3d44617320466c6f7265733b206e756d65726f3d3132333b2062616972726f3d43656e74726f3b206365703d30383730303030303b206369646164653d4d6f676920646173204372757a65733b2065737461646f3d53503b20706169733d42726173696c3b206f627365727661636f65733d3b207265736964656e6369616c3d747275653b20636f6272616e63613d747275653b20656e74726567613d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26126', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d343b206170656c69646f3d5265736964656e6369616c3b207265736964656e6369613d436173613b207469706f4c6f677261646f75726f3d5275613b206c6f677261646f75726f3d52756120456e7361696f20566964656f20313739363235313131373139343b206e756d65726f3d3132333b2062616972726f3d43656e74726f3b206365703d30383730303030303b206369646164653d4d6f676920646173204372757a65733b2065737461646f3d53503b20706169733d42726173696c3b206f627365727661636f65733d3b207265736964656e6369616c3d747275653b20636f6272616e63613d747275653b20656e74726567613d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26127', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26128', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d313b206e6f6d653d456e7361696f2061636164c3aa6d69636f3b2062616e64656972613d566973613b2066696e616c3d313131313b20707265666572656e6369616c3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26129', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26130', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d323b206e6f6d653d456e7361696f2061636164c3aa6d69636f3b2062616e64656972613d4d6173746572636172643b2066696e616c3d343434343b20707265666572656e6369616c3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26131', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26132', 131072);
SELECT pg_catalog.lowrite(0, '\x69643d333b206e6f6d653d456e7361696f2061636164c3aa6d69636f3b2062616e64656972613d566973613b2066696e616c3d313838313b20707265666572656e6369616c3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26133', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26134', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26135', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26136', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26137', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26138', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30383a35382e3037313733323930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33383a35382e3037313733323930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26139', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30383a35382e3037313733333b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33383a35382e3037313733333b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26140', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30383a35392e3231343731303930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33383a35392e3231343731303930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26141', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30383a35392e3231343731313b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33383a35392e3231343731313b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26142', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30302e3538393936363930303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30302e3538393936363930303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26143', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30302e3538393936373b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30302e3538393936373b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26144', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30312e3733393236313230303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30312e3733393236313230303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26145', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30312e3733393236313b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30312e3733393236313b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26146', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323430303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323430303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26147', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26148', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26149', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26150', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26151', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26152', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d392e30305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26153', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d392e30305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26154', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d392e30302c204d6173746572636172642066696e616c20343434343d31302e30305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26155', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d392e30302c204d6173746572636172642066696e616c20343434343d31302e30305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26156', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d392e30302c204d6173746572636172642066696e616c20343434343d31302e30302c20566973612066696e616c20313838313d3737392e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26157', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d392e30302c204d6173746572636172642066696e616c20343434343d31302e30302c20566973612066696e616c20313838313d3737392e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26158', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b4d6173746572636172642066696e616c20343434343d31302e30302c20566973612066696e616c20313838313d3737392e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26159', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b4d6173746572636172642066696e616c20343434343d31302e30302c20566973612066696e616c20313838313d3737392e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26160', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313838313d3737392e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26161', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313838313d3737392e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26162', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26163', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26164', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d31302e30305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26165', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d31302e30305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26166', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d31302e30302c204d6173746572636172642066696e616c20343434343d31302e30305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26167', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d31302e30302c204d6173746572636172642066696e616c20343434343d31302e30305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26168', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d31302e30302c204d6173746572636172642066696e616c20343434343d31302e30302c20566973612066696e616c20313838313d3737382e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26169', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c697a61646f3d66616c73653b2076616c6f723d32302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26170', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c697a61646f3d747275653b2076616c6f723d32302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26171', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26172', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26173', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26174', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b2066696e616c3d313131313b2076616c6f723d31302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26175', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26176', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b2066696e616c3d343434343b2076616c6f723d31302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26177', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26178', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b2066696e616c3d313838313b2076616c6f723d3737382e3630');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26179', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d31302e30302c204d6173746572636172642066696e616c20343434343d31302e30302c20566973612066696e616c20313838313d3737382e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26180', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3578343b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203778323b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203878313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203478313b2072657365727661646f3d747275653b20726574697261646f3d66616c73652c203678313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a30332e3132393639323b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a30332e3132393639323b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b566973612066696e616c20313131313d31302e30302c204d6173746572636172642066696e616c20343434343d31302e30302c20566973612066696e616c20313838313d3737382e36305d3b206375706f6e733d5b44454d4f2d5432302d315d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26181', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26182', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b20636c69656e74653d343b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d3830302e36303b2066726574653d31382e30303b20746f74616c3d3831382e36303b206375706f6e733d32302e3030205b44454d4f2d5432302d313d32302e30305d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3520456e74656e64656e646f20416c676f7269746d6f7378344039362e30302c20372041207265766f6c75c3a7c3a36f20646f7320626963686f7378324033342e39302c20382053617069656e7320284e6f766120656469c3a7c3a36f297831403132392e39302c203420437572736f20496e74656e7369766f20646520507974686f6e7831403136392e30302c2036203139383478314034372e39305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26183', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26184', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b20636c69656e74653d343b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d3830302e36303b2066726574653d31382e30303b20746f74616c3d3831382e36303b206375706f6e733d32302e3030205b44454d4f2d5432302d313d32302e30305d3b206469666572656ec3a7613d302e30303b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b3520456e74656e64656e646f20416c676f7269746d6f7378344039362e30302c20372041207265766f6c75c3a7c3a36f20646f7320626963686f7378324033342e39302c20382053617069656e7320284e6f766120656469c3a7c3a36f297831403132392e39302c203420437572736f20496e74656e7369766f20646520507974686f6e7831403136392e30302c2036203139383478314034372e39305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26185', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26186', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d31352d31382d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26187', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26188', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d31352d31392d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26189', 131072);
SELECT pg_catalog.lowrite(0, '\x726573756c7461646f3d6e756c6c3b207265666572656e6369613d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26190', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b20726573756c7461646f3d4143454954413b207265666572656e6369613d53494d2d31352d32302d4143454954413b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26191', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26192', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b206c6976726f3d343b207175616e7469646164653d313b206573746f7175653d3133');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26193', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26194', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b206c6976726f3d353b207175616e7469646164653d343b206573746f7175653d3131');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26195', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26196', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b206c6976726f3d363b207175616e7469646164653d313b206573746f7175653d3133');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26197', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26198', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b206c6976726f3d373b207175616e7469646164653d323b206573746f7175653d3133');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26199', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26200', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b206c6976726f3d383b207175616e7469646164653d313b206573746f7175653d3134');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26201', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d353b207175616e7469646164653d343b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26202', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d353b207175616e7469646164653d343b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26203', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d373b207175616e7469646164653d323b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26204', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d373b207175616e7469646164653d323b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26205', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d383b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26206', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d383b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26207', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d343b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26208', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d343b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26209', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d363b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26210', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d363b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26211', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26212', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26213', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26214', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a33393a32332e3632393137363830303b206f726967656d3d4f50455241444f52412053494d554c41444120e2809420616d6269656e74652061636164c3aa6d69636f3b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26215', 131072);
SELECT pg_catalog.lowrite(0, '\x496e74726f6475c3a7c3a36f207072c3a17469636120c3a02070726f6772616d61c3a7c3a36f20656d20507974686f6e2e2054726162616c68612076617269c3a1766569732c206c69737461732c20636c61737365732065207465737465732c20636f6d2070726f6a65746f73206465206a6f676f732c2076697375616c697a61c3a7c3a36f206465206461646f7320652061706c696361c3a7c3b56573207765622e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26216', 131072);
SELECT pg_catalog.lowrite(0, '\x4775696120696c7573747261646f2064652062757363612c206f7264656e61c3a7c3a36f2c20726563757273c3a36f2c20746162656c617320686173682c20c3a172766f726573206520677261666f732e204170726573656e746120616ec3a16c697365206465206566696369c3aa6e6369612065206578656d706c6f7320656d20507974686f6e207061726120696e696369616e7465732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26217', 131072);
SELECT pg_catalog.lowrite(0, '\x526f6d616e63652064697374c3b37069636f20736f6272652057696e73746f6e20536d69746820656d20756d6120736f6369656461646520646520766967696cc3a26e6369612c20636f6e74726f6c65206461206c696e67756167656d2065206d616e6970756c61c3a7c3a36f206461206d656dc3b37269612e2044697363757465206c69626572646164652c2076657264616465206520746f74616c6974617269736d6f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26218', 131072);
SELECT pg_catalog.lowrite(0, '\x46c3a162756c6120706f6cc3ad7469636120656d2071756520616e696d61697320746f6d616d20756d612066617a656e64612065206f73206e6f766f73206cc3ad646572657320726570726f64757a656d2061206f7072657373c3a36f2e2041626f72646120706f6465722c2070726f706167616e6461206520646573696775616c646164652e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26219', 131072);
SELECT pg_catalog.lowrite(0, '\x50616e6f72616d612064612068697374c3b37269612068756d616e612c2064617320736f6369656461646573206465206361c3a761646f7265732d636f6c65746f72657320c3a0206167726963756c747572612c20616f7320696d70c3a972696f73206520c3a0206369c3aa6e6369612e204578706c6f726120636f6f70657261c3a7c3a36f2c206372656ec3a761732065207472616e73666f726d61c3a7c3b5657320736f63696169732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26220', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d4150524f564144413b2070656469646f3d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26221', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b207374617475733d454d205452414e53504f5254453b2070656469646f3d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26222', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b207374617475733d4150524f564144413b206465737061636861646f456d3d6e756c6c3b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26223', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a33393a32342e3931373937373230303b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26224', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d205452414e53504f5254453b2070656469646f3d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26225', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b207374617475733d454e5452454755453b2070656469646f3d3135');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26226', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b207374617475733d454d205452414e53504f5254453b206465737061636861646f456d3d323032362d31322d30325431393a33393a32342e3931373937373b20656e747265677565456d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26227', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31353b207374617475733d454e5452454755453b206465737061636861646f456d3d323032362d31322d30325431393a33393a32342e3931373937373b20656e747265677565456d3d323032362d31322d30325431393a33393a32362e303632313534363030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26228', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26229', 131072);
SELECT pg_catalog.lowrite(0, '\x74726f63613d313b20636f6d7072613d31353b206974656d3d31353b207175616e7469646164653d313b207374617475733d454d2054524f43413b20736f6c6963697461646f456d3d323032362d31322d30325431393a33393a32372e3836363531333430303b206175746f72697a61646f456d3d6e756c6c3b20726563656269646f456d3d6e756c6c3b207265746f726e61724573746f7175653d6e756c6c3b206375706f6d3d6e656e68756d3b20656e74726164613d6e656e68756d613b2063686176653d34393532323633302d336635322d343635332d613765322d633639333265613038323264');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26230', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26231', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206d656e736167656d3d412074726f636120233120646120636f6d7072612023313520666f69206175746f72697a6164612e20456e766965206f2070726f6475746f2070617261206f206573746162656c6563696d656e746f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26232', 131072);
SELECT pg_catalog.lowrite(0, '\x74726f63613d313b20636f6d7072613d31353b206974656d3d31353b207175616e7469646164653d313b207374617475733d454d2054524f43413b20736f6c6963697461646f456d3d323032362d31322d30325431393a33393a32372e3836363531333b206175746f72697a61646f456d3d6e756c6c3b20726563656269646f456d3d6e756c6c3b207265746f726e61724573746f7175653d6e756c6c3b206375706f6d3d6e656e68756d3b20656e74726164613d6e656e68756d613b2063686176653d34393532323633302d336635322d343635332d613765322d633639333265613038323264');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26233', 131072);
SELECT pg_catalog.lowrite(0, '\x74726f63613d313b20636f6d7072613d31353b206974656d3d31353b207175616e7469646164653d313b207374617475733d54524f4341204155544f52495a4144413b20736f6c6963697461646f456d3d323032362d31322d30325431393a33393a32372e3836363531333b206175746f72697a61646f456d3d323032362d31322d30325431393a33393a32382e3834313634383330303b20726563656269646f456d3d6e756c6c3b207265746f726e61724573746f7175653d6e756c6c3b206375706f6d3d6e656e68756d3b20656e74726164613d6e656e68756d613b2063686176653d34393532323633302d336635322d343635332d613765322d633639333265613038323264');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26234', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26235', 131072);
SELECT pg_catalog.lowrite(0, '\x656e74726164613d393b206f726967656d3d353b206c6976726f3d353b207175616e7469646164653d313b20637573746f3d38302e30303b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d31322d3032');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26236', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d353b206573746f7175653d31313b206d61696f72437573746f3d38302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26237', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d353b206573746f7175653d31323b206d61696f72437573746f3d38302e30303b2074726f63613d31');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26238', 131072);
SELECT pg_catalog.lowrite(0, '\x4775696120696c7573747261646f2064652062757363612c206f7264656e61c3a7c3a36f2c20726563757273c3a36f2c20746162656c617320686173682c20c3a172766f726573206520677261666f732e204170726573656e746120616ec3a16c697365206465206566696369c3aa6e6369612065206578656d706c6f7320656d20507974686f6e207061726120696e696369616e7465732e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26239', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26240', 131072);
SELECT pg_catalog.lowrite(0, '\x636f6469676f3d54524f43412d37376563363034392d386134332d346235642d616263352d6661633138346439613331313b20636c69656e74653d343b2076616c6f723d39362e30303b2070656469646f4f726967656d3d31353b206c6962657261646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26241', 131072);
SELECT pg_catalog.lowrite(0, '\x74726f63613d313b20636f6d7072613d31353b206974656d3d31353b207175616e7469646164653d313b207374617475733d54524f4341204155544f52495a4144413b20736f6c6963697461646f456d3d323032362d31322d30325431393a33393a32372e3836363531333b206175746f72697a61646f456d3d323032362d31322d30325431393a33393a32382e3834313634383b20726563656269646f456d3d6e756c6c3b207265746f726e61724573746f7175653d6e756c6c3b206375706f6d3d6e656e68756d3b20656e74726164613d6e656e68756d613b2063686176653d34393532323633302d336635322d343635332d613765322d633639333265613038323264');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26242', 131072);
SELECT pg_catalog.lowrite(0, '\x74726f63613d313b20636f6d7072613d31353b206974656d3d31353b207175616e7469646164653d313b207374617475733d54524f4341444f3b20736f6c6963697461646f456d3d323032362d31322d30325431393a33393a32372e3836363531333b206175746f72697a61646f456d3d323032362d31322d30325431393a33393a32382e3834313634383b20726563656269646f456d3d323032362d31322d30325431393a33393a32392e3739363737363230303b207265746f726e61724573746f7175653d747275653b206375706f6d3d54524f43412d37376563363034392d386134332d346235642d616263352d6661633138346439613331313b20656e74726164613d393b2063686176653d34393532323633302d336635322d343635332d613765322d633639333265613038323264');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26243', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26244', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26245', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26246', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3778313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a33312e3634303735333130303b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a33312e3634303735333130303b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26247', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3778313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a33312e3634303735333b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a33312e3634303735333b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26248', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3778313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a33312e3634303735333b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a33312e3634303735333b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26249', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3778313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a33312e3634303735333b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a33312e3634303735333b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26250', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3778313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a33312e3634303735333b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a33312e3634303735333b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b54524f43412d37376563363034392d386134332d346235642d616263352d6661633138346439613331315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26251', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c697a61646f3d66616c73653b2076616c6f723d39362e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26252', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c697a61646f3d747275653b2076616c6f723d39362e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26253', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26254', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b207469706f3d54524f43413b2076616c6f723d35312e31303b207574696c697a61646f3d66616c73653b206c6962657261646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26255', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d6e656e68756d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26256', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d3136');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26257', 131072);
SELECT pg_catalog.lowrite(0, '\x6f726967656d3d6e656e68756d61');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26258', 131072);
SELECT pg_catalog.lowrite(0, '\x6f726967656d3d31363b206c6962657261646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26259', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3778313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a33312e3634303735333b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a33312e3634303735333b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b54524f43412d37376563363034392d386134332d346235642d616263352d6661633138346439613331315d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26260', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b206974656e733d5b3778313b2072657365727661646f3d747275653b20726574697261646f3d66616c73655d3b207072617a6f3d323032362d31322d30325432303a30393a33312e3634303735333b20756c74696d61496e636c7573616f3d323032362d31322d30325431393a33393a33312e3634303735333b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b2063617274c3b565733d5b5d3b206375706f6e733d5b54524f43412d37376563363034392d386134332d346235642d616263352d6661633138346439613331315d3b2066696e616c697a61646f3d74727565');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26261', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26262', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31363b20636c69656e74653d343b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d33342e39303b2066726574653d31302e30303b20746f74616c3d34342e39303b206375706f6e733d39362e3030205b54524f43412d37376563363034392d386134332d346235642d616263352d6661633138346439613331313d39362e30305d3b206469666572656ec3a7613d35312e31303b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b372041207265766f6c75c3a7c3a36f20646f7320626963686f7378314033342e39305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26263', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26264', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31363b20636c69656e74653d343b207374617475733d454d2050524f43455353414d454e544f3b20737562746f74616c3d33342e39303b2066726574653d31302e30303b20746f74616c3d34342e39303b206375706f6e733d39362e3030205b54524f43412d37376563363034392d386134332d346235642d616263352d6661633138346439613331313d39362e30305d3b206469666572656ec3a7613d35312e31303b20656e64657265c3a76f3d5265736964656e6369616c3b20436173613b205275612052756120456e7361696f20566964656f20313739363235313131373139342c203132333b2043656e74726f3b2030383730303030303b204d6f676920646173204372757a65732f53503b2042726173696c3b203b206974656e733d5b372041207265766f6c75c3a7c3a36f20646f7320626963686f7378314033342e39305d');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26265', 131072);
SELECT pg_catalog.lowrite(0, '\x6573746f7175653d3133');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26266', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31363b206c6976726f3d373b207175616e7469646164653d313b206573746f7175653d3132');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26267', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6962657261646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26268', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6962657261646f3d747275653b2070656469646f3d3136');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26269', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d373b207175616e7469646164653d313b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26270', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d373b207175616e7469646164653d313b207265736572766141746976613d66616c73653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26271', 131072);
SELECT pg_catalog.lowrite(0, '\x7374617475733d454d2050524f43455353414d454e544f');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26272', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d343b207374617475733d4150524f56414441');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26273', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31363b207374617475733d454d2050524f43455353414d454e544f3b206573746f7175654261697861646f3d66616c73653b2076616c696461646f456d3d6e756c6c3b206f726967656d3d6e756c6c3b20726573756c7461646f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26274', 131072);
SELECT pg_catalog.lowrite(0, '\x70656469646f3d31363b207374617475733d4150524f564144413b206573746f7175654261697861646f3d747275653b2076616c696461646f456d3d323032362d31322d30325431393a33393a33362e3534323535353330303b206f726967656d3d56616c696461c3a7c3a36f20646f73206375706f6e733b20726573756c7461646f3d546f64617320617320666f726d617320646520706167616d656e746f20666f72616d2076616c6964616461732e204261697861206465206573746f71756520726567697374726164612e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26275', 131072);
SELECT pg_catalog.lowrite(0, '\x46c3a162756c6120706f6cc3ad7469636120656d2071756520616e696d61697320746f6d616d20756d612066617a656e64612065206f73206e6f766f73206cc3ad646572657320726570726f64757a656d2061206f7072657373c3a36f2e2041626f72646120706f6465722c2070726f706167616e6461206520646573696775616c646164652e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26278', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26279', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26280', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26281', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26282', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26283', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26284', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26285', 131072);
SELECT pg_catalog.lowrite(0, '\x63617465676f726961733d5b5465636e6f6c6f6769615d3b2063617261637465726573496e74657265737365733d3430');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26286', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26287', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26288', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26289', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26290', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26291', 131072);
SELECT pg_catalog.lowrite(0, '\x63617465676f726961733d5b4c6974657261747572615d3b2063617261637465726573496e74657265737365733d3430');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26292', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26293', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26294', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26295', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26296', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26297', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26298', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26299', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26300', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26301', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26302', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26303', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26304', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26305', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26306', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26307', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26308', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26309', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26310', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26311', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c3d747275653b2063617261637465726573436f72726563616f3d30');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26312', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26313', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c3d66616c73653b2063617261637465726573436f72726563616f3d313030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26314', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26315', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26316', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26317', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26318', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26319', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26320', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26321', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26322', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26323', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26324', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26325', 131072);
SELECT pg_catalog.lowrite(0, '\x63617465676f726961733d5b5465636e6f6c6f6769615d3b2063617261637465726573496e74657265737365733d3430');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26326', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26327', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26328', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26329', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26330', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26331', 131072);
SELECT pg_catalog.lowrite(0, '\x63617465676f726961733d5b4c6974657261747572615d3b2063617261637465726573496e74657265737365733d3430');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26332', 131072);
SELECT pg_catalog.lowrite(0, '\x617669736f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26333', 131072);
SELECT pg_catalog.lowrite(0, '\x617669736f3d4120726573657276612065787069726120656d2063696e636f206d696e75746f73206f75206d656e6f732c20c3a07320323032362d31322d30325431393a35333a31372e3736303636322e20436f6e636c7561206120636f6d70726120616e746573206465737365207072617a6f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26334', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26335', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26336', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26337', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26338', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26339', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26340', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26341', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26342', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26343', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26344', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26345', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26346', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26347', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26348', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26349', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26350', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26351', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26352', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26353', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c3d747275653b2063617261637465726573436f72726563616f3d30');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26354', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26355', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c3d66616c73653b2063617261637465726573436f72726563616f3d313030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26356', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26357', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26358', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26359', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26360', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26361', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26362', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d333b207265736572766141746976613d747275653b20726574697261646f3d66616c73653b20726574697261646f456d3d6e756c6c3b206d6f7469766f3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26363', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d313b207175616e7469646164653d333b207265736572766141746976613d66616c73653b20726574697261646f3d747275653b20726574697261646f456d3d323032362d31322d30335430313a30323a34372e3536373631373730303b206d6f7469766f3d4f207072617a6f2064652072657365727661206465203330206d696e75746f732065787069726f752e2041646963696f6e65206f73206974656e73206e6f76616d656e746520616f2063617272696e686f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26364', 131072);
SELECT pg_catalog.lowrite(0, '\x617669736f3d4120726573657276612065787069726120656d2063696e636f206d696e75746f73206f75206d656e6f732c20c3a07320323032362d31322d30325431393a35333a31372e3736303636322e20436f6e636c7561206120636f6d70726120616e746573206465737365207072617a6f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26365', 131072);
SELECT pg_catalog.lowrite(0, '\x617669736f3d4f207072617a6f2064652072657365727661206465203330206d696e75746f732065787069726f752e2041646963696f6e65206f73206974656e73206e6f76616d656e746520616f2063617272696e686f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26366', 131072);
SELECT pg_catalog.lowrite(0, '\x7265736572766145787069726164613d66616c73653b206d656e736167656d3d6e756c6c');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26367', 131072);
SELECT pg_catalog.lowrite(0, '\x7265736572766145787069726164613d747275653b206d656e736167656d3d4f207072617a6f2064652072657365727661206465203330206d696e75746f732065787069726f752e2041646963696f6e65206f73206974656e73206e6f76616d656e746520616f2063617272696e686f2e204f2070656469646f207065726d616e65636520454d2050524f43455353414d454e544f2c2073656d206261697861206465206573746f7175652e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26368', 131072);
SELECT pg_catalog.lowrite(0, '\x63617272696e686f3d34626264643632382d316564342d343934392d393939352d3636396435363561373866653b20756c74696d61496e636c7573616f456d3d323032362d31322d30325431393a32333a31372e3736303636323b20626c6f717565696f4174653d323032362d31322d30325431393a35333a31372e3736303636323b20657870697261646f3d66616c73653b206974656e73417469766f733d31');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26369', 131072);
SELECT pg_catalog.lowrite(0, '\x63617272696e686f3d34626264643632382d316564342d343934392d393939352d3636396435363561373866653b20756c74696d61496e636c7573616f456d3d323032362d31322d30325431393a32333a31372e3736303636323b20626c6f717565696f4174653d323032362d31322d30325431393a35333a31372e3736303636323b20657870697261646f3d747275653b206974656e73417469766f733d30');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26370', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26371', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26372', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26373', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26374', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26375', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26376', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26377', 131072);
SELECT pg_catalog.lowrite(0, '\x63617465676f726961733d5b5465636e6f6c6f6769615d3b2063617261637465726573496e74657265737365733d3430');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26378', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26379', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26380', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26381', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26382', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26383', 131072);
SELECT pg_catalog.lowrite(0, '\x63617465676f726961733d5b4c6974657261747572615d3b2063617261637465726573496e74657265737365733d3430');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26384', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26385', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26386', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26387', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26388', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26389', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26390', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26391', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26392', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26393', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26394', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26395', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26396', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26397', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26398', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26399', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26400', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26401', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26402', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26403', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c3d747275653b2063617261637465726573436f72726563616f3d30');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26404', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26405', 131072);
SELECT pg_catalog.lowrite(0, '\x7574696c3d66616c73653b2063617261637465726573436f72726563616f3d313030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26406', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26407', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d333b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26408', 131072);
SELECT pg_catalog.lowrite(0, '\x526567697374726f20646f2063686174626f74');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26409', 131072);
SELECT pg_catalog.lowrite(0, '\x6d6f64656c6f3d6c697672617269612d68662d7631');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26410', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26411', 131072);
SELECT pg_catalog.lowrite(0, '\x636c69656e74653d323b206974656e733d5b5d3b207072617a6f3d6e756c6c3b20756c74696d61496e636c7573616f3d6e756c6c3b20657870697261646f3d66616c73653b20617669736f3d6e756c6c3b20656e64657265c3a76f3d3b2063617274c3b565733d5b5d3b206375706f6e733d5b5d3b2066696e616c697a61646f3d66616c7365');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26412', 131072);
SELECT pg_catalog.lowrite(0, '\x4176656e7475726120646520666963c3a7c3a36f20636f6d2064726167c3b565732065206d616769612e2041206d6167696120c3a92074656d612064612068697374c3b37269612c206ec3a36f20756d612070726f70726965646164652066c3ad7369636120646f206c6976726f2e');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26413', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26414', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d393b2074c3ad74756c6f3d436f6e746f732064652044726167c3b5657320285465737465293b206175746f723d4175746f722073696e74c3a97469636f3b2063617465676f726961733d5b46616e74617369615d3b20616e6f3d323032363b20656469746f72613d456469746f72612073696e74c3a9746963612064652074657374653b20656469c3a7c3a36f3d313b204953424e3d31373936323730383731333834303b2070c3a167696e61733d3132303b2073696e6f7073653d4176656e7475726120646520666963c3a7c3a36f20636f6d2064726167c3b565732065206d616769612e2041206d6167696120c3a92074656d612064612068697374c3b37269612c206ec3a36f20756d612070726f70726965646164652066c3ad7369636120646f206c6976726f2e3b2064696d656e73c3b565733d32302c31352c323b207065736f3d302e353b20677275706f3d50616472616f3b206261727261733d31373936323730383731333834303b206573746f7175653d303b20637573746f3d303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26415', 131072);
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26416', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d393b207175616e7469646164653d32303b20637573746f3d32302e30303b20666f726e656365646f723d446973747269627569646f72612048463b20646174613d323032362d31322d3033');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26417', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d393b2074c3ad74756c6f3d436f6e746f732064652044726167c3b5657320285465737465293b206175746f723d4175746f722073696e74c3a97469636f3b2063617465676f726961733d5b46616e74617369615d3b20616e6f3d323032363b20656469746f72613d456469746f72612073696e74c3a9746963612064652074657374653b20656469c3a7c3a36f3d313b204953424e3d31373936323730383731333834303b2070c3a167696e61733d3132303b2073696e6f7073653d4176656e7475726120646520666963c3a7c3a36f20636f6d2064726167c3b565732065206d616769612e2041206d6167696120c3a92074656d612064612068697374c3b37269612c206ec3a36f20756d612070726f70726965646164652066c3ad7369636120646f206c6976726f2e3b2064696d656e73c3b565733d32302e30302c31352e30302c322e30303b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d31373936323730383731333834303b206573746f7175653d303b20637573746f3d302e30303b20707265c3a76f3d302e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26418', 131072);
SELECT pg_catalog.lowrite(0, '\x6c6976726f3d393b2074c3ad74756c6f3d436f6e746f732064652044726167c3b5657320285465737465293b206175746f723d4175746f722073696e74c3a97469636f3b2063617465676f726961733d5b46616e74617369615d3b20616e6f3d323032363b20656469746f72613d456469746f72612073696e74c3a9746963612064652074657374653b20656469c3a7c3a36f3d313b204953424e3d31373936323730383731333834303b2070c3a167696e61733d3132303b2073696e6f7073653d4176656e7475726120646520666963c3a7c3a36f20636f6d2064726167c3b565732065206d616769612e2041206d6167696120c3a92074656d612064612068697374c3b37269612c206ec3a36f20756d612070726f70726965646164652066c3ad7369636120646f206c6976726f2e3b2064696d656e73c3b565733d32302e30302c31352e30302c322e30303b207065736f3d302e35303b20677275706f3d50616472616f3b206261727261733d31373936323730383731333834303b206573746f7175653d32303b20637573746f3d32303b20707265c3a76f3d32342e3030');
SELECT pg_catalog.lo_close(0);

SELECT pg_catalog.lo_open('26419', 131072);
SELECT pg_catalog.lowrite(0, '\x4176656e7475726120646520666963c3a7c3a36f20636f6d2064726167c3b565732065206d616769612e2041206d6167696120c3a92074656d612064612068697374c3b37269612c206ec3a36f20756d612070726f70726965646164652066c3ad7369636120646f206c6976726f2e');
SELECT pg_catalog.lo_close(0);

-- Bloco de objetos grandes participa da transação de restaurar.sql.

--
-- PostgreSQL database dump complete
--

\unrestrict ZgWETqmuid9R2HRoqdyMiC4dDBh70IZsnMm9eyQc9aNwIy7Xa1gYC9AXNMQKaNm

