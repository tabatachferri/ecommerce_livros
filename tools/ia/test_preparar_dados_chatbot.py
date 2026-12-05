"""Testes da preparação; não simulam treino nem respostas do modelo."""
import copy
import unittest
from preparar_dados_chatbot import preparar


class PreparacaoTests(unittest.TestCase):
    def dados(self):
        livros = [{"id": 1, "titulo": "Livro A", "autor": "Autor", "categorias": ["Tecnologia"], "preco": 18, "estoqueFisico": 3},
                  {"id": 2, "titulo": "Livro B", "autor": "Autor", "categorias": ["História"], "preco": 24, "estoqueFisico": 3}]
        a = {"cliente": "cliente-1", "preferencias": ["Tecnologia"], "catalogo": livros,
             "comprasEntregues": [{"pedidoId": 14, "livroId": 1, "titulo": "Livro A", "categorias": ["Tecnologia"], "quantidade": 1}]}
        b = copy.deepcopy(a);b["cliente"] = "cliente-2";b["preferencias"] = ["História"]
        return {"formato": "livraria-hf-rnf0044-v1", "clientes": [
            {"clienteId": 1, "contextoAtual": a, "avaliacoes": [{"mensagemId": 7, "util": False,
             "pergunta": "Quais livros de Tecnologia existem?", "respostaOriginal": "ERRO_REJEITADO",
             "correcao": "Não misture categorias", "contextoDaResposta": a}]},
            {"clienteId": 2, "contextoAtual": b, "avaliacoes": []}]}

    def test_feedback_negativo_nao_vira_resposta_alvo(self):
        treino, revisoes, _ = preparar(self.dados())
        exemplo = next(e for e in treino if e["mensagemId"] == 7)
        self.assertNotIn("ERRO_REJEITADO", exemplo["messages"][-1]["content"])
        self.assertIn("Livro A", exemplo["messages"][-1]["content"])
        self.assertNotIn("Livro B", exemplo["messages"][-1]["content"])
        self.assertEqual("ERRO_REJEITADO", revisoes[0]["respostaRejeitada"])

    def test_perfis_distintos_e_perguntas_separadas(self):
        treino, _, avaliacao = preparar(self.dados())
        respostas = {e["clienteId"]: e["messages"][-1]["content"] for e in avaliacao if "meu perfil" in e["messages"][1]["content"]}
        self.assertNotEqual(respostas[1], respostas[2])
        self.assertTrue({e["messages"][1]["content"] for e in treino}.isdisjoint(
            {e["messages"][1]["content"] for e in avaliacao}))

    def test_correcao_desconhecida_exige_revisao(self):
        dados = self.dados();dados["clientes"][0]["avaliacoes"][0]["pergunta"] = "Pergunta sem informação para corrigir"
        treino, revisoes, _ = preparar(dados)
        self.assertIsNone(revisoes[0]["respostaCorretaProposta"])
        self.assertFalse(any(e["mensagemId"] == 7 for e in treino))


if __name__ == "__main__":
    unittest.main()
