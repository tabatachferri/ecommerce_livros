"""Gera um notebook autocontido para execução manual no Colab, sem contratar APIs."""
import json
from pathlib import Path
import textwrap

PASTA = Path(__file__).parent
celulas = []


def texto(conteudo):
    celulas.append({"cell_type": "markdown", "metadata": {}, "source": textwrap.dedent(conteudo).strip()})


def codigo(conteudo):
    celulas.append({"cell_type": "code", "metadata": {}, "source": textwrap.dedent(conteudo).strip(),
                    "execution_count": None, "outputs": []})


texto("""
# Livraria HF — ajuste fino com vendas e feedback (RNF0044)
Execute as células na ordem. O treinamento usa GPU T4 no Colab e produz um modelo GGUF para o Ollama local.
Não há API paga. A disponibilidade da GPU gratuita depende do Colab.

Os exemplos derivados automaticamente do catálogo e das vendas são **sintéticos baseados no banco**.
As avaliações são registros reais do sistema acadêmico. Respostas rejeitadas não são usadas como alvos corretos.
Revise as correções propostas antes de autorizar o treinamento. Os testes de perguntas novas ficam separados.
""")
texto("## 1. Conferir GPU e bibliotecas")
codigo('''
# RNF0044: prepara apenas as bibliotecas ausentes, preservando o PyTorch do Colab.
import sys, subprocess, importlib.util, json, hashlib, random, time, gc, zipfile
from pathlib import Path
from datetime import datetime, timezone
from collections import Counter

faltantes = [p for p in ["transformers", "peft", "datasets", "accelerate", "safetensors"]
             if importlib.util.find_spec(p) is None]
if faltantes:
    subprocess.check_call([sys.executable, "-m", "pip", "install", "-q", *faltantes])

import torch
from importlib.metadata import version
assert torch.cuda.is_available(), "Selecione GPU T4 em Ambiente de execução > Alterar tipo de ambiente."
print("GPU:", torch.cuda.get_device_name(0))
VERSOES = {p: version(p) for p in ["torch", "transformers", "peft", "datasets", "accelerate"]}
print(VERSOES)
VERSAO = "livraria-hf-" + datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S")
PASTA = Path("/content/treinamento-hf") / VERSAO
PASTA.mkdir(parents=True, exist_ok=True)
SEMENTE = 42
random.seed(SEMENTE)
torch.manual_seed(SEMENTE)
''')
texto("## 2. Enviar a exportação do PostgreSQL\nEscolha o arquivo `dados-treinamento-chatbot.json` baixado da livraria.")
codigo('''
# Usa a exportação real e registra seu hash para comprovar quais dados foram utilizados.
from google.colab import files
enviados = files.upload()
assert len(enviados) == 1, "Envie somente o JSON exportado da livraria."
nome_exportacao, bytes_exportacao = next(iter(enviados.items()))
exportacao = json.loads(bytes_exportacao.decode("utf-8-sig"))
assert exportacao.get("formato") == "livraria-hf-rnf0044-v1", "Arquivo com formato inesperado."
HASH_EXPORTACAO = hashlib.sha256(bytes_exportacao).hexdigest()
(PASTA / "dados-origem.json").write_bytes(bytes_exportacao)
print("Clientes com compras:", exportacao["clientesComCompras"])
print("Avaliações registradas:", exportacao["totalAvaliacoes"])
print("SHA-256 da exportação:", HASH_EXPORTACAO)
''')
texto("## 3. Preparar exemplos e revisar as correções\nEsta célula mostra as propostas para cada resposta marcada como Não útil. Leia-as antes de continuar.")
modulo = (PASTA / "preparar_dados_chatbot.py").read_text(encoding="utf-8")
codigo(modulo + '''

# Para novos feedbacks que não possam ser corrigidos pelos fatos, informe aqui uma resposta correta revisada.
# Exemplo de formato: {99: "Resposta corrigida e conferida no catálogo."}
RESPOSTAS_CORRIGIDAS = {}
treino, revisoes, verificacao = preparar(exportacao, RESPOSTAS_CORRIGIDAS)
print("Exemplos propostos:", len(treino))
print("Origens:", dict(Counter(e["origem"] for e in treino)))
print("Perguntas separadas para verificação:", len(verificacao))
for revisao in revisoes:
    print("\\nMENSAGEM", revisao["mensagemId"])
    print("Pergunta:", revisao["pergunta"])
    print("Observação do cliente:", revisao["observacaoCliente"] or "Sem observação escrita.")
    print("RESPOSTA CORRIGIDA PROPOSTA:", revisao["respostaCorretaProposta"])
print("\\nSUGESTÕES DERIVADAS DOS DOIS PERFIS:")
for cliente in exportacao["clientes"]:
    print("Cliente", cliente["clienteId"], "—", resposta_personalizada(cliente["contextoAtual"]))
(PASTA / "correcoes-para-revisao.json").write_text(json.dumps(revisoes, ensure_ascii=False, indent=2), encoding="utf-8")
''')
texto("""
## 4. Confirmar a revisão
Confira se as propostas não inventam títulos e reconhecem as compras entregues. Se houver erro, preencha
`RESPOSTAS_CORRIGIDAS` na célula anterior com o ID e a resposta correta, e execute-a novamente.
Depois de revisar, troque **False** por **True** abaixo. Essa confirmação registra uma revisão humana;
não altera as avaliações originais no PostgreSQL.
""")
codigo('''
# Confirme somente depois de ler as propostas e os exemplos dos dois perfis.
APROVAR_CORRECOES = False
assert APROVAR_CORRECOES, "Leia a seção 3 e altere para True somente se as correções estiverem certas."
pendentes = [r["mensagemId"] for r in revisoes if not r["respostaCorretaProposta"]]
assert not pendentes, f"Preencha RESPOSTAS_CORRIGIDAS para as mensagens: {pendentes}"
assert len(treino) >= 20, "A massa precisa ser ampliada com mais exemplos distintos."
assert any("feedback" in e["origem"] for e in treino), "É necessário incorporar feedback registrado."
assert len({e["clienteId"] for e in treino}) >= 2

def salvar_jsonl(caminho, registros):
    caminho.write_text("".join(json.dumps(r, ensure_ascii=False) + "\\n" for r in registros), encoding="utf-8")

salvar_jsonl(PASTA / "treino-revisado.jsonl", treino)
salvar_jsonl(PASTA / "verificacao-separada.jsonl", verificacao)
HASH_TREINO = hashlib.sha256((PASTA / "treino-revisado.jsonl").read_bytes()).hexdigest()
print("Massa revisada:", len(treino), "exemplos. Não foram duplicadas linhas para inflar a quantidade.")
''')
texto("## 5. Carregar o modelo-base e registrar respostas antes do ajuste\nO modelo é aberto e será baixado para o Colab, sem chave de API.")
codigo('''
from transformers import AutoTokenizer, AutoModelForCausalLM
MODELO_BASE = "Qwen/Qwen2.5-1.5B-Instruct"
tokenizador = AutoTokenizer.from_pretrained(MODELO_BASE)
if tokenizador.pad_token_id is None:
    tokenizador.pad_token = tokenizador.eos_token
tokenizador.padding_side = "right"
modelo = AutoModelForCausalLM.from_pretrained(MODELO_BASE, dtype=torch.float16, attn_implementation="sdpa").to("cuda")
REVISAO_BASE = getattr(modelo.config, "_commit_hash", None)

# Perguntas de verificação não são linhas da massa de treinamento.
def gerar_verificacao(modelo_atual):
    modelo_atual.eval()
    saidas = []
    for caso in verificacao:
        entrada = tokenizador.apply_chat_template(caso["messages"][:-1], tokenize=True,
            add_generation_prompt=True, return_dict=True, return_tensors="pt").to("cuda")
        inicio = time.perf_counter()
        with torch.inference_mode():
            saida = modelo_atual.generate(**entrada, max_new_tokens=220, do_sample=False,
                                         pad_token_id=tokenizador.pad_token_id)
        resposta = tokenizador.decode(saida[0][entrada["input_ids"].shape[1]:], skip_special_tokens=True)
        saidas.append({"clienteId": caso["clienteId"], "pergunta": caso["messages"][1]["content"],
                       "resposta": resposta, "referenciaRevisada": caso["messages"][-1]["content"],
                       "segundos": round(time.perf_counter() - inicio, 3)})
    return saidas

antes = gerar_verificacao(modelo)
(PASTA / "respostas-antes.json").write_text(json.dumps(antes, ensure_ascii=False, indent=2), encoding="utf-8")
for resultado in antes:
    print("Cliente", resultado["clienteId"], "—", resultado["resposta"])
''')
texto("""
## 6. Executar o ajuste fino LoRA
Esta é a etapa que altera parâmetros do modelo. A função de perda considera somente a resposta correta;
o texto da pergunta e o contexto recebem máscara. Há três épocas sobre exemplos distintos e revisados.
Não é treinamento do zero nem simples alteração de prompt.
""")
codigo('''
from peft import LoraConfig, TaskType, get_peft_model
from transformers import Trainer, TrainingArguments
from datasets import Dataset

MAX_TOKENS = 2048
linhas = []
for exemplo_treino in treino:
    prefixo = tokenizador.apply_chat_template(exemplo_treino["messages"][:-1], tokenize=False, add_generation_prompt=True)
    pergunta_ids = tokenizador(prefixo, add_special_tokens=False)["input_ids"]
    resposta_ids = tokenizador(exemplo_treino["messages"][-1]["content"] + tokenizador.eos_token,
                               add_special_tokens=False)["input_ids"]
    assert len(pergunta_ids) + len(resposta_ids) <= MAX_TOKENS, (
        f"Exemplo {exemplo_treino['id']} excedeu {MAX_TOKENS} tokens. Reduza o contexto antes de treinar; não corte a resposta.")
    linhas.append({"input_ids": pergunta_ids + resposta_ids,
                   "attention_mask": [1] * (len(pergunta_ids) + len(resposta_ids)),
                   "labels": [-100] * len(pergunta_ids) + resposta_ids})

# Treina adaptadores pequenos, mantendo os parâmetros originais congelados.
configuracao_lora = LoraConfig(task_type=TaskType.CAUSAL_LM, r=8, lora_alpha=16,
                               lora_dropout=0.05, target_modules=["q_proj", "v_proj"], bias="none")
modelo = get_peft_model(modelo, configuracao_lora)
modelo.config.use_cache = False
modelo.enable_input_require_grads()
modelo.print_trainable_parameters()

def hash_adaptadores(modelo_atual):
    digest = hashlib.sha256()
    for nome, parametro in sorted(modelo_atual.named_parameters()):
        if parametro.requires_grad:
            digest.update(nome.encode("utf-8"))
            digest.update(parametro.detach().float().cpu().numpy().tobytes())
    return digest.hexdigest()

HASH_ADAPTADORES_ANTES = hash_adaptadores(modelo)

# Padding recebe máscara -100 para não ensinar o modelo a reproduzir preenchimento.
def montar_lote(registros):
    tamanho = max(len(r["input_ids"]) for r in registros)
    lote = {"input_ids": [], "attention_mask": [], "labels": []}
    for registro in registros:
        faltam = tamanho - len(registro["input_ids"])
        lote["input_ids"].append(registro["input_ids"] + [tokenizador.pad_token_id] * faltam)
        lote["attention_mask"].append(registro["attention_mask"] + [0] * faltam)
        lote["labels"].append(registro["labels"] + [-100] * faltam)
    return {chave: torch.tensor(valor, dtype=torch.long) for chave, valor in lote.items()}

argumentos = TrainingArguments(output_dir=str(PASTA / "execucao"), num_train_epochs=3,
    per_device_train_batch_size=1, gradient_accumulation_steps=4, learning_rate=1e-4,
    # RNF0044: warmup_steps inteiro funciona no Transformers 4.x e 5.x; warmup_ratio foi removido no 5.x.
    warmup_steps=max(1, ((len(linhas) + 3) // 4 * 3) // 20), weight_decay=0.01, fp16=True, bf16=False,
    gradient_checkpointing=True, gradient_checkpointing_kwargs={"use_reentrant": False},
    logging_steps=5, save_strategy="no", report_to=[], optim="adamw_torch",
    dataloader_num_workers=0, seed=SEMENTE)
treinador = Trainer(model=modelo, args=argumentos, train_dataset=Dataset.from_list(linhas),
                    data_collator=montar_lote, processing_class=tokenizador)
INICIO_TREINO = datetime.now(timezone.utc).isoformat()
resultado_treino = treinador.train()
FIM_TREINO = datetime.now(timezone.utc).isoformat()
HASH_ADAPTADORES_DEPOIS = hash_adaptadores(modelo)
assert HASH_ADAPTADORES_ANTES != HASH_ADAPTADORES_DEPOIS, "Os parâmetros não mudaram; não considere o treinamento concluído."
modelo.save_pretrained(PASTA / "adaptador")
tokenizador.save_pretrained(PASTA / "adaptador")
print("Ajuste fino concluído: os parâmetros dos adaptadores foram alterados.")
''')
texto("## 7. Comparar respostas e salvar as evidências\nLeia as respostas geradas; a mudança dos parâmetros não garante melhora de qualidade.")
codigo('''
modelo.config.use_cache = True
depois = gerar_verificacao(modelo)
(PASTA / "respostas-depois.json").write_text(json.dumps(depois, ensure_ascii=False, indent=2), encoding="utf-8")
for a, d in zip(antes, depois):
    print("\\nCLIENTE", d["clienteId"], "—", d["pergunta"])
    print("ANTES:", a["resposta"])
    print("DEPOIS:", d["resposta"])
    print("REFERÊNCIA:", d["referenciaRevisada"])

relatorio = {"versao": VERSAO, "requisito": "RNF0044 - Recomendação com IA Generativa",
    "metodo": "Ajuste fino supervisionado com LoRA", "modeloBase": MODELO_BASE, "revisaoBase": REVISAO_BASE,
    "inicioUTC": INICIO_TREINO, "fimUTC": FIM_TREINO, "gpu": torch.cuda.get_device_name(0),
    "bibliotecas": VERSOES, "semente": SEMENTE, "epocas": 3, "taxaAprendizado": 1e-4,
    "lora": {"r": 8, "alpha": 16, "modulos": ["q_proj", "v_proj"]},
    "hashExportacao": HASH_EXPORTACAO, "hashTreino": HASH_TREINO,
    "hashAdaptadoresAntes": HASH_ADAPTADORES_ANTES, "hashAdaptadoresDepois": HASH_ADAPTADORES_DEPOIS,
    "parametrosAlterados": True, "revisaoHumanaConfirmada": APROVAR_CORRECOES,
    "clientes": sorted({e["clienteId"] for e in treino}), "exemplos": len(treino),
    "origens": dict(Counter(e["origem"] for e in treino)),
    "mensagensFeedbackUsadas": sorted({e["mensagemId"] for e in treino if e["mensagemId"] is not None}),
    "perguntasSeparadas": len(verificacao), "metricas": resultado_treino.metrics,
    "logTreinamento": treinador.state.log_history,
    "incorporacaoNovosDados": "Reexportar vendas e avaliações atuais, revisar as novas correções, treinar nova versão e substituir o modelo configurado após validar as respostas.",
    "limites": "Exemplos derivados de uma base acadêmica pequena. Não comprova qualidade em qualquer pergunta; requer avaliação funcional e humana."}
(PASTA / "relatorio-treinamento.json").write_text(json.dumps(relatorio, ensure_ascii=False, indent=2), encoding="utf-8")
print("Evidências salvas em:", PASTA)
''')
texto("""
## 8. Preparar o modelo para o Ollama
Execute depois de conferir as respostas. Esta etapa une o adaptador ao modelo-base e converte para GGUF Q4_K_M,
reduzindo o arquivo para uso no computador. O repositório usado é o oficial do llama.cpp e seu commit será registrado.
""")
codigo('''
# Salva os parâmetros ajustados unidos ao modelo-base.
pasta_modelo = PASTA / "modelo-fundido"
modelo_fundido = modelo.merge_and_unload()
modelo_fundido.save_pretrained(pasta_modelo, safe_serialization=True, max_shard_size="2GB")
tokenizador.save_pretrained(pasta_modelo)
del treinador, modelo, modelo_fundido
gc.collect()
torch.cuda.empty_cache()

def executar(comando):
    print("Executando:", " ".join(map(str, comando)))
    processo = subprocess.run(list(map(str, comando)), text=True, stdout=subprocess.PIPE, stderr=subprocess.STDOUT)
    if processo.returncode:
        print(processo.stdout[-7000:])
        raise RuntimeError("Falha na conversão. Preserve a pasta e envie o erro; não repita o treinamento.")
    return processo.stdout

repo = PASTA / "llama.cpp"
if not repo.exists():
    executar(["git", "clone", "--depth", "1", "https://github.com/ggml-org/llama.cpp.git", repo])
commit = executar(["git", "-C", repo, "rev-parse", "HEAD"]).strip()
# Dependências de conversão; não substitui o ambiente de treino já utilizado.
executar([sys.executable, "-m", "pip", "install", "-q", "sentencepiece", "tiktoken"])
executar(["cmake", "-S", repo, "-B", repo / "build", "-DGGML_CUDA=OFF", "-DLLAMA_CURL=OFF", "-DCMAKE_BUILD_TYPE=Release"])
executar(["cmake", "--build", repo / "build", "--target", "llama-quantize", "--config", "Release", "-j", "2"])
gguf_f16 = PASTA / "modelo-ajustado-f16.gguf"
GGUF_FINAL = PASTA / "livraria-hf-ajustado-q4_k_m.gguf"
executar([sys.executable, repo / "convert_hf_to_gguf.py", pasta_modelo,
          "--outfile", gguf_f16, "--outtype", "f16"])
executar([repo / "build/bin/llama-quantize", gguf_f16, GGUF_FINAL, "Q4_K_M"])

def hash_arquivo(caminho):
    digest = hashlib.sha256()
    with caminho.open("rb") as arquivo:
        for bloco in iter(lambda: arquivo.read(8 * 1024 * 1024), b""):
            digest.update(bloco)
    return digest.hexdigest()

relatorio["conversao"] = {"repositorio": "https://github.com/ggml-org/llama.cpp", "commit": commit,
    "quantizacao": "Q4_K_M", "arquivo": GGUF_FINAL.name, "sha256": hash_arquivo(GGUF_FINAL),
    "tamanhoBytes": GGUF_FINAL.stat().st_size}
(PASTA / "relatorio-treinamento.json").write_text(json.dumps(relatorio, ensure_ascii=False, indent=2), encoding="utf-8")
(PASTA / "Modelfile").write_text('FROM ./livraria-hf-ajustado-q4_k_m.gguf\\nPARAMETER temperature 0\\nPARAMETER num_ctx 8192\\nPARAMETER num_predict 300\\n', encoding="utf-8")
print("Modelo ajustado e quantizado pronto:", GGUF_FINAL)
''')
texto("""
## 9. Baixar o modelo e as evidências
São dois downloads. Aguarde o primeiro terminar antes de executar a célula seguinte.
Guarde também o notebook com suas saídas; ele comprova o procedimento executado.
""")
codigo('''
# Baixa o modelo final; o arquivo GGUF contém os parâmetros ajustados.
from google.colab import files
files.download(str(GGUF_FINAL))
''')
codigo('''
# Empacota os dados, revisão, adaptador, métricas e instruções locais; não inclui cópias gigantes do modelo-base.
ARQUIVO_EVIDENCIAS = PASTA / "evidencias-treinamento-hf.zip"
nomes = ["dados-origem.json", "correcoes-para-revisao.json", "treino-revisado.jsonl",
         "verificacao-separada.jsonl", "respostas-antes.json", "respostas-depois.json",
         "relatorio-treinamento.json", "Modelfile"]
with zipfile.ZipFile(ARQUIVO_EVIDENCIAS, "w", zipfile.ZIP_DEFLATED) as pacote:
    for nome in nomes:
        pacote.write(PASTA / nome, nome)
    for caminho in (PASTA / "adaptador").rglob("*"):
        if caminho.is_file():
            pacote.write(caminho, caminho.relative_to(PASTA))
files.download(str(ARQUIVO_EVIDENCIAS))
print("Próxima etapa: importar o GGUF no Ollama, conferir o template de conversa e executar os testes reais do chatbot.")
''')
texto("""
## Atualização contínua
Quando houver novas vendas e avaliações, baixe uma nova exportação na livraria e repita este procedimento,
revisando as novas correções. Cada execução cria uma versão e registra o hash dos dados. Só substitua o
modelo em uso depois de comparar respostas e realizar os testes funcionais. Feedback não treina o modelo instantaneamente.

Referências: [LoRA/PEFT](https://huggingface.co/docs/peft/quicktour),
[modelo-base](https://huggingface.co/Qwen/Qwen2.5-1.5B-Instruct),
[llama.cpp](https://github.com/ggml-org/llama.cpp),
[importação no Ollama](https://docs.ollama.com/import).
""")

notebook = {"nbformat": 4, "nbformat_minor": 5, "metadata": {
    "accelerator": "GPU", "colab": {"name": "Treinamento_Chatbot_HF.ipynb", "gpuType": "T4"},
    "kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"},
    "language_info": {"name": "python"}}, "cells": celulas}

if __name__ == "__main__":
    import ast
    for indice, celula in enumerate(celulas):
        celula["id"] = f"hf-{indice:02d}"
        if celula["cell_type"] == "code":
            ast.parse(celula["source"])
    destino = PASTA / "Treinamento_Chatbot_HF.ipynb"
    destino.write_text(json.dumps(notebook, ensure_ascii=False, indent=2), encoding="utf-8")
    print(destino)
