-- Intervenção RNF0013/RN0025: carga idempotente do domínio necessário ao cadastro de cartões.
INSERT INTO bandeira_cartao (nome) SELECT 'Visa' WHERE NOT EXISTS (SELECT 1 FROM bandeira_cartao WHERE nome = 'Visa');
INSERT INTO bandeira_cartao (nome) SELECT 'Mastercard' WHERE NOT EXISTS (SELECT 1 FROM bandeira_cartao WHERE nome = 'Mastercard');
INSERT INTO bandeira_cartao (nome) SELECT 'Elo' WHERE NOT EXISTS (SELECT 1 FROM bandeira_cartao WHERE nome = 'Elo');
INSERT INTO bandeira_cartao (nome) SELECT 'American Express' WHERE NOT EXISTS (SELECT 1 FROM bandeira_cartao WHERE nome = 'American Express');
INSERT INTO bandeira_cartao (nome) SELECT 'Hipercard' WHERE NOT EXISTS (SELECT 1 FROM bandeira_cartao WHERE nome = 'Hipercard');
-- Intervenção RNF0013/RF0052: domínios usados pelas funcionalidades de preparação da compra.
INSERT INTO grupo_precificacao (nome, margem) SELECT 'Padrao', 20.00 WHERE NOT EXISTS (SELECT 1 FROM grupo_precificacao WHERE nome = 'Padrao');
INSERT INTO grupo_precificacao (nome, margem) SELECT 'Especial', 30.00 WHERE NOT EXISTS (SELECT 1 FROM grupo_precificacao WHERE nome = 'Especial');
INSERT INTO fornecedor (nome) SELECT 'Distribuidora HF' WHERE NOT EXISTS (SELECT 1 FROM fornecedor WHERE nome = 'Distribuidora HF');
-- Intervenção RN0044: linha idempotente usada como mutex de reservas antes das escritas de carrinho e pagamento.
INSERT INTO controle_reserva (id) SELECT 1 WHERE NOT EXISTS (SELECT 1 FROM controle_reserva WHERE id = 1);
