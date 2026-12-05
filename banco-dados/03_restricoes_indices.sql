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

--
-- PostgreSQL database dump
--

\restrict 37n7H0AoZnAqbq9ikDQX6Y0L9WpCZj3JlZURhoz3c9sj7lXVv87XFcTnFnYdX7f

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

SET default_tablespace = '';

--
-- Name: bandeira_cartao bandeira_cartao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.bandeira_cartao
    ADD CONSTRAINT bandeira_cartao_pkey PRIMARY KEY (nome);


--
-- Name: carrinho_compra carrinho_compra_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carrinho_compra
    ADD CONSTRAINT carrinho_compra_pkey PRIMARY KEY (id);


--
-- Name: cartao_cliente cartao_cliente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cartao_cliente
    ADD CONSTRAINT cartao_cliente_pkey PRIMARY KEY (id);


--
-- Name: cliente cliente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT cliente_pkey PRIMARY KEY (id);


--
-- Name: controle_reserva controle_reserva_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.controle_reserva
    ADD CONSTRAINT controle_reserva_pkey PRIMARY KEY (id);


--
-- Name: cupom cupom_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cupom
    ADD CONSTRAINT cupom_pkey PRIMARY KEY (id);


--
-- Name: endereco_cliente endereco_cliente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco_cliente
    ADD CONSTRAINT endereco_cliente_pkey PRIMARY KEY (id);


--
-- Name: entrada_estoque entrada_estoque_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entrada_estoque
    ADD CONSTRAINT entrada_estoque_pkey PRIMARY KEY (id);


--
-- Name: feedback_chat feedback_chat_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_chat
    ADD CONSTRAINT feedback_chat_pkey PRIMARY KEY (mensagem_id);


--
-- Name: fornecedor fornecedor_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.fornecedor
    ADD CONSTRAINT fornecedor_pkey PRIMARY KEY (nome);


--
-- Name: grupo_precificacao grupo_precificacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.grupo_precificacao
    ADD CONSTRAINT grupo_precificacao_pkey PRIMARY KEY (nome);


--
-- Name: item_carrinho item_carrinho_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_carrinho
    ADD CONSTRAINT item_carrinho_pkey PRIMARY KEY (id);


--
-- Name: item_pedido item_pedido_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_pedido
    ADD CONSTRAINT item_pedido_pkey PRIMARY KEY (id);


--
-- Name: livro livro_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.livro
    ADD CONSTRAINT livro_pkey PRIMARY KEY (id);


--
-- Name: log_cliente log_cliente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_cliente
    ADD CONSTRAINT log_cliente_pkey PRIMARY KEY (id);


--
-- Name: log_operacao log_operacao_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.log_operacao
    ADD CONSTRAINT log_operacao_pkey PRIMARY KEY (id);


--
-- Name: mensagem_chat mensagem_chat_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensagem_chat
    ADD CONSTRAINT mensagem_chat_pkey PRIMARY KEY (id);


--
-- Name: notificacao_troca notificacao_troca_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificacao_troca
    ADD CONSTRAINT notificacao_troca_pkey PRIMARY KEY (id);


--
-- Name: pagamento_pedido pagamento_pedido_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pagamento_pedido
    ADD CONSTRAINT pagamento_pedido_pkey PRIMARY KEY (id);


--
-- Name: pedido_compra pedido_compra_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_compra
    ADD CONSTRAINT pedido_compra_pkey PRIMARY KEY (id);


--
-- Name: pedido_troca pedido_troca_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_troca
    ADD CONSTRAINT pedido_troca_pkey PRIMARY KEY (id);


--
-- Name: preferencia_leitura_categoria preferencia_leitura_categoria_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_leitura_categoria
    ADD CONSTRAINT preferencia_leitura_categoria_pkey PRIMARY KEY (cliente_id, categoria);


--
-- Name: preferencia_leitura preferencia_leitura_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_leitura
    ADD CONSTRAINT preferencia_leitura_pkey PRIMARY KEY (cliente_id);


--
-- Name: transacao_cliente transacao_cliente_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transacao_cliente
    ADD CONSTRAINT transacao_cliente_pkey PRIMARY KEY (id);


--
-- Name: pedido_troca uk1n9ifp1wjuw457vktdadl24xo; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_troca
    ADD CONSTRAINT uk1n9ifp1wjuw457vktdadl24xo UNIQUE (cupom_id);


--
-- Name: cupom uk3kcmt1d0xxfdloitavaeescse; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cupom
    ADD CONSTRAINT uk3kcmt1d0xxfdloitavaeescse UNIQUE (codigo);


--
-- Name: pedido_compra uk8d4duaocyw341vwkd4upjo1ef; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_compra
    ADD CONSTRAINT uk8d4duaocyw341vwkd4upjo1ef UNIQUE (carrinho_id);


--
-- Name: pedido_troca uk_troca_chave_item; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_troca
    ADD CONSTRAINT uk_troca_chave_item UNIQUE (chave_solicitacao, item_pedido_id);


--
-- Name: pedido_troca ukb45slls4033bv3fi59c1g7rui; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_troca
    ADD CONSTRAINT ukb45slls4033bv3fi59c1g7rui UNIQUE (entrada_estoque_id);


--
-- Name: cliente ukcmxo70m08n43599l3h0h07cc6; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT ukcmxo70m08n43599l3h0h07cc6 UNIQUE (email);


--
-- Name: livro ukk8si93wtslp275pv65gity1gg; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.livro
    ADD CONSTRAINT ukk8si93wtslp275pv65gity1gg UNIQUE (isbn);


--
-- Name: pedido_compra ukl9y4pk7jf94gpriw70njt73wf; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_compra
    ADD CONSTRAINT ukl9y4pk7jf94gpriw70njt73wf UNIQUE (cupom_gerado_id);


--
-- Name: transacao_cliente ukmhnc9td62bi2rvr3v7my6r1yq; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transacao_cliente
    ADD CONSTRAINT ukmhnc9td62bi2rvr3v7my6r1yq UNIQUE (pedido_id);


--
-- Name: notificacao_troca uknjqho713mgvd9v1g2l0j21dkh; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificacao_troca
    ADD CONSTRAINT uknjqho713mgvd9v1g2l0j21dkh UNIQUE (troca_id);


--
-- Name: cliente ukr1u8010d60num5vc8fp0q1j2a; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cliente
    ADD CONSTRAINT ukr1u8010d60num5vc8fp0q1j2a UNIQUE (cpf);


--
-- Name: item_pedido_categoria uks54osokcec1jrfhyoft1dj6tw; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_pedido_categoria
    ADD CONSTRAINT uks54osokcec1jrfhyoft1dj6tw UNIQUE (item_pedido_id, categoria);


--
-- Name: uso_cupom uso_cupom_pkey; Type: CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uso_cupom
    ADD CONSTRAINT uso_cupom_pkey PRIMARY KEY (id);


--
-- Name: idx_categoria_historico; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_categoria_historico ON public.item_pedido_categoria USING btree (categoria, item_pedido_id);


--
-- Name: idx_chat_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_chat_cliente ON public.mensagem_chat USING btree (cliente_id, id);


--
-- Name: idx_item_pedido_historico; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_item_pedido_historico ON public.item_pedido USING btree (pedido_id);


--
-- Name: idx_pedido_status_data; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX idx_pedido_status_data ON public.pedido_compra USING btree (status, data_hora);


--
-- Name: ix_carrinho_prazo; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_carrinho_prazo ON public.carrinho_compra USING btree (bloqueio_ate, finalizado);


--
-- Name: ix_item_reserva_ativa; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_item_reserva_ativa ON public.item_carrinho USING btree (reserva_ativa, retirado);


--
-- Name: ix_item_reserva_carrinho; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_item_reserva_carrinho ON public.item_carrinho USING btree (carrinho_id, retirado, reserva_ativa);


--
-- Name: ix_item_reserva_livro; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_item_reserva_livro ON public.item_carrinho USING btree (livro_id, reserva_ativa, retirado);


--
-- Name: ix_notificacao_troca_cliente; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_notificacao_troca_cliente ON public.notificacao_troca USING btree (cliente_id, id);


--
-- Name: ix_troca_compra; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_troca_compra ON public.pedido_troca USING btree (pedido_compra_id);


--
-- Name: ix_troca_estado; Type: INDEX; Schema: public; Owner: -
--

CREATE INDEX ix_troca_estado ON public.pedido_troca USING btree (status);


--
-- Name: mensagem_chat fk1748m9exmpa9sp29rxbf1t67e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.mensagem_chat
    ADD CONSTRAINT fk1748m9exmpa9sp29rxbf1t67e FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: feedback_chat fk2jsq68lr960o6c4cc9rd0twss; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.feedback_chat
    ADD CONSTRAINT fk2jsq68lr960o6c4cc9rd0twss FOREIGN KEY (mensagem_id) REFERENCES public.mensagem_chat(id);


--
-- Name: pedido_compra fk42k7xsyas0t7565f9omloildo; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_compra
    ADD CONSTRAINT fk42k7xsyas0t7565f9omloildo FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: uso_cupom fk4ot28brpfgixmdmgw2b1l88em; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uso_cupom
    ADD CONSTRAINT fk4ot28brpfgixmdmgw2b1l88em FOREIGN KEY (cupom_id) REFERENCES public.cupom(id);


--
-- Name: pagamento_pedido fk7jm6ivv04bib3nj6shjbnt1xv; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pagamento_pedido
    ADD CONSTRAINT fk7jm6ivv04bib3nj6shjbnt1xv FOREIGN KEY (pedido_id) REFERENCES public.pedido_compra(id);


--
-- Name: item_pedido_categoria fk7oaafj7liqlpkkr1bbbnky6ey; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_pedido_categoria
    ADD CONSTRAINT fk7oaafj7liqlpkkr1bbbnky6ey FOREIGN KEY (item_pedido_id) REFERENCES public.item_pedido(id);


--
-- Name: pedido_troca fk8qxt8lb6b6w5camvli28y4vjr; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_troca
    ADD CONSTRAINT fk8qxt8lb6b6w5camvli28y4vjr FOREIGN KEY (entrada_estoque_id) REFERENCES public.entrada_estoque(id);


--
-- Name: livro fk9r3q1d7fr3rmuoubu0s1w9a8v; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.livro
    ADD CONSTRAINT fk9r3q1d7fr3rmuoubu0s1w9a8v FOREIGN KEY (grupo_nome) REFERENCES public.grupo_precificacao(nome);


--
-- Name: preferencia_leitura_categoria fkai5lhltc3jyafjrnjn97n3lcg; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_leitura_categoria
    ADD CONSTRAINT fkai5lhltc3jyafjrnjn97n3lcg FOREIGN KEY (cliente_id) REFERENCES public.preferencia_leitura(cliente_id);


--
-- Name: transacao_cliente fkbi45o0qu8l4libjwi15a5ttej; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transacao_cliente
    ADD CONSTRAINT fkbi45o0qu8l4libjwi15a5ttej FOREIGN KEY (pedido_id) REFERENCES public.pedido_compra(id);


--
-- Name: pedido_troca fkc81dt45qgpck6ukst1pe9kl93; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_troca
    ADD CONSTRAINT fkc81dt45qgpck6ukst1pe9kl93 FOREIGN KEY (item_pedido_id) REFERENCES public.item_pedido(id);


--
-- Name: entrada_estoque fkcjlyhcryiwy1wl9dauuwgt4aa; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entrada_estoque
    ADD CONSTRAINT fkcjlyhcryiwy1wl9dauuwgt4aa FOREIGN KEY (livro_id) REFERENCES public.livro(id);


--
-- Name: pedido_troca fkd534so97w6r3cpvt08q0x4hhg; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_troca
    ADD CONSTRAINT fkd534so97w6r3cpvt08q0x4hhg FOREIGN KEY (cupom_id) REFERENCES public.cupom(id);


--
-- Name: endereco_cliente fkd6un3en2xyru631i7syrncn4h; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.endereco_cliente
    ADD CONSTRAINT fkd6un3en2xyru631i7syrncn4h FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: uso_cupom fkfyftvp9gd72dii41wuislnfel; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.uso_cupom
    ADD CONSTRAINT fkfyftvp9gd72dii41wuislnfel FOREIGN KEY (pedido_id) REFERENCES public.pedido_compra(id);


--
-- Name: cupom fkgq3lf4kud8ahifr3f6a8q6n1d; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cupom
    ADD CONSTRAINT fkgq3lf4kud8ahifr3f6a8q6n1d FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: pedido_compra fkhsfo0w7obvt0j9v5icqy4d1ok; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_compra
    ADD CONSTRAINT fkhsfo0w7obvt0j9v5icqy4d1ok FOREIGN KEY (cupom_gerado_id) REFERENCES public.cupom(id);


--
-- Name: pagamento_pedido fkhv8trjy45p16ui04qg1o9orak; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pagamento_pedido
    ADD CONSTRAINT fkhv8trjy45p16ui04qg1o9orak FOREIGN KEY (carrinho_id) REFERENCES public.carrinho_compra(id);


--
-- Name: transacao_cliente fkjk6stf8h6vn4cqa65by4jspye; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.transacao_cliente
    ADD CONSTRAINT fkjk6stf8h6vn4cqa65by4jspye FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: cartao_cliente fkjkxmqh6e42gxnrcipp55clb71; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.cartao_cliente
    ADD CONSTRAINT fkjkxmqh6e42gxnrcipp55clb71 FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: preferencia_leitura fkjqgtjoodq680uimawhcjnftl0; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.preferencia_leitura
    ADD CONSTRAINT fkjqgtjoodq680uimawhcjnftl0 FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: notificacao_troca fkjvt4sjephxhkfwmte0dx08tih; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificacao_troca
    ADD CONSTRAINT fkjvt4sjephxhkfwmte0dx08tih FOREIGN KEY (troca_id) REFERENCES public.pedido_troca(id);


--
-- Name: item_carrinho fklb0cvcdw4l4kav69u4ilfht5e; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_carrinho
    ADD CONSTRAINT fklb0cvcdw4l4kav69u4ilfht5e FOREIGN KEY (livro_id) REFERENCES public.livro(id);


--
-- Name: notificacao_troca fkmmmhwvmvgh04mwl64duwj2xco; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.notificacao_troca
    ADD CONSTRAINT fkmmmhwvmvgh04mwl64duwj2xco FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: livro_categorias fkmrmdl5o6wlaooh0quhlajqhwq; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.livro_categorias
    ADD CONSTRAINT fkmrmdl5o6wlaooh0quhlajqhwq FOREIGN KEY (livro_id) REFERENCES public.livro(id);


--
-- Name: item_carrinho fkpergjswqo8061a90ic2s4hkpv; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_carrinho
    ADD CONSTRAINT fkpergjswqo8061a90ic2s4hkpv FOREIGN KEY (carrinho_id) REFERENCES public.carrinho_compra(id);


--
-- Name: carrinho_compra fkpt5cblq2h4pgfhtgm022fuvpv; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carrinho_compra
    ADD CONSTRAINT fkpt5cblq2h4pgfhtgm022fuvpv FOREIGN KEY (cliente_id) REFERENCES public.cliente(id);


--
-- Name: item_pedido fkptou46bq9po79w1ul3xh1fkgd; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.item_pedido
    ADD CONSTRAINT fkptou46bq9po79w1ul3xh1fkgd FOREIGN KEY (pedido_id) REFERENCES public.pedido_compra(id);


--
-- Name: pedido_troca fkqigudlkerawcs08tginftch3f; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.pedido_troca
    ADD CONSTRAINT fkqigudlkerawcs08tginftch3f FOREIGN KEY (pedido_compra_id) REFERENCES public.pedido_compra(id);


--
-- Name: entrada_estoque fkqvro8taygfxwier2xr6rm2ugh; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.entrada_estoque
    ADD CONSTRAINT fkqvro8taygfxwier2xr6rm2ugh FOREIGN KEY (fornecedor_nome) REFERENCES public.fornecedor(nome);


--
-- Name: carrinho_compra_codigos_cupons fkvjhtqsq0dpgt7hqyaonwj877; Type: FK CONSTRAINT; Schema: public; Owner: -
--

ALTER TABLE ONLY public.carrinho_compra_codigos_cupons
    ADD CONSTRAINT fkvjhtqsq0dpgt7hqyaonwj877 FOREIGN KEY (carrinho_compra_id) REFERENCES public.carrinho_compra(id);


--
-- PostgreSQL database dump complete
--

\unrestrict 37n7H0AoZnAqbq9ikDQX6Y0L9WpCZj3JlZURhoz3c9sj7lXVv87XFcTnFnYdX7f

