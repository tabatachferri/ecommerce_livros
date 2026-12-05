"""RNF0044: adapta o notebook para GPU gratuita, dados privados e saída persistível do Kaggle."""
import ast
import json
import textwrap
from pathlib import Path

PASTA = Path(__file__).parent
notebook = json.loads((PASTA / "Treinamento_Chatbot_HF.ipynb").read_text(encoding="utf-8"))

PREPARACAO = '''
# RNF0044: usa uma GPU por execução e mantém a chamada à IA fora de serviços pagos.
import os
os.environ["CUDA_VISIBLE_DEVICES"] = "0"
os.environ["TOKENIZERS_PARALLELISM"] = "false"
os.environ["USE_TF"] = "0"
os.environ["USE_FLAX"] = "0"

import sys, subprocess, importlib.util, json, hashlib, random, time, gc, zipfile
from pathlib import Path
from datetime import datetime, timezone
from collections import Counter
from importlib.metadata import version, PackageNotFoundError
from packaging.version import Version

# Confere versões mínimas das interfaces usadas, sem trocar o PyTorch/CUDA fornecido pelo Kaggle.
requisitos = {
    "transformers": ("4.56", "transformers>=4.56,<6"),
    "peft": ("0.17", "peft>=0.17,<0.23"),
    "datasets": ("3", "datasets>=3,<5"),
    "accelerate": ("1", "accelerate>=1,<2"),
    "safetensors": ("0.4", "safetensors>=0.4"),
}
instalar = []
for pacote, (minimo, requisito) in requisitos.items():
    try:
        if Version(version(pacote)) < Version(minimo):
            instalar.append(requisito)
    except PackageNotFoundError:
        instalar.append(requisito)
if instalar:
    subprocess.check_call([sys.executable, "-m", "pip", "install", "-q", *instalar])

# RNF0044: FP16 + LoRA não usa TorchAO; remove a versão opcional incompatível pré-instalada.
# Não atualiza PyTorch/CUDA, preservando o ambiente de GPU fornecido pelo Kaggle.
if importlib.util.find_spec("torchao") is not None:
    subprocess.check_call([sys.executable, "-m", "pip", "uninstall", "-y", "torchao"])
    importlib.invalidate_caches()

import torch
assert torch.cuda.is_available(), "Ative Settings > Accelerator > GPU T4 x2 no Kaggle antes de executar."
capacidade = torch.cuda.get_device_capability(0)
arquiteturas = [int(a[3:]) for a in torch.cuda.get_arch_list() if a.startswith("sm_") and a[3:].isdigit()]
assert not arquiteturas or capacidade[0] * 10 + capacidade[1] >= min(arquiteturas), (
    "A GPU selecionada é antiga para este PyTorch. Selecione T4; não inicie treino em CPU.")
print("GPU usada:", torch.cuda.get_device_name(0))
VERSOES = {p: version(p) for p in ["torch", "transformers", "peft", "datasets", "accelerate"]}
print(VERSOES)
VERSAO = "livraria-hf-" + datetime.now(timezone.utc).strftime("%Y%m%d-%H%M%S")
PASTA = Path("/kaggle/working/treinamento-hf") / VERSAO
PASTA.mkdir(parents=True, exist_ok=True)
SEMENTE = 42
random.seed(SEMENTE)
torch.manual_seed(SEMENTE)
'''

CARREGAMENTO = '''
# RNF0044: lê o JSON adicionado como Input privado do notebook, sem funções específicas do Colab.
# Se houver várias exportações anexadas, informe explicitamente o caminho desejado nesta variável.
ARQUIVO_DADOS = ""
if ARQUIVO_DADOS:
    candidatos = [Path(ARQUIVO_DADOS)]
else:
    candidatos = []
    for caminho in Path("/kaggle/input").rglob("*.json"):
        try:
            conteudo = json.loads(caminho.read_text(encoding="utf-8-sig"))
            if isinstance(conteudo, dict) and conteudo.get("formato") == "livraria-hf-rnf0044-v1":
                candidatos.append(caminho)
        except (ValueError, UnicodeError):
            pass
assert candidatos, "Adicione dados-treinamento-chatbot.json em Add Input antes de executar."
assert len(candidatos) == 1, "Há várias exportações; preencha ARQUIVO_DADOS com o caminho da versão que usará."
arquivo_exportacao = candidatos[0]
bytes_exportacao = arquivo_exportacao.read_bytes()
exportacao = json.loads(bytes_exportacao.decode("utf-8-sig"))
assert exportacao.get("formato") == "livraria-hf-rnf0044-v1", "Formato inesperado."
HASH_EXPORTACAO = hashlib.sha256(bytes_exportacao).hexdigest()
(PASTA / "dados-origem.json").write_bytes(bytes_exportacao)
print("Arquivo:", arquivo_exportacao)
print("Clientes com compras:", exportacao["clientesComCompras"])
print("Avaliações registradas:", exportacao["totalAvaliacoes"])
print("SHA-256:", HASH_EXPORTACAO)
'''

for celula in notebook["cells"]:
    fonte = celula["source"]
    if isinstance(fonte, list):
        fonte = "".join(fonte)
    if celula["cell_type"] == "code":
        if "faltantes =" in fonte and "VERSOES =" in fonte:
            fonte = textwrap.dedent(PREPARACAO).strip()
        elif "enviados = files.upload()" in fonte:
            fonte = textwrap.dedent(CARREGAMENTO).strip()
        elif "files.download(str(GGUF_FINAL))" in fonte:
            fonte = textwrap.dedent('''
                # O arquivo está no painel Output; o link abaixo é uma conveniência do notebook.
                from IPython.display import display, FileLink
                print("Modelo final:", GGUF_FINAL)
                display(FileLink(str(GGUF_FINAL.relative_to(Path("/kaggle/working")))))
            ''').strip()
        elif "files.download(str(ARQUIVO_EVIDENCIAS))" in fonte:
            fonte = fonte.replace('files.download(str(ARQUIVO_EVIDENCIAS))',
                'print("Pacote de evidências:", ARQUIVO_EVIDENCIAS)\n'
                'display(FileLink(str(ARQUIVO_EVIDENCIAS.relative_to(Path("/kaggle/working")))))')
        # A alternativa torch_dtype conserva compatibilidade com Transformers 4.56 e 5.x.
        # RNF0044: importações explícitas permitem recarregar a seção 5 após uma falha.
        if 'MODELO_BASE = "Qwen/' in fonte:
            fonte = 'import torch\n' + fonte
        # O catálogo ampliado exige mais contexto; nunca corta a resposta usada como alvo de treinamento.
        fonte = fonte.replace('MAX_TOKENS = 2048', 'MAX_TOKENS = 4096')
        # RNF0044: registra quem revisou sem atribuir revisão humana a uma execução assistida.
        fonte = fonte.replace('APROVAR_CORRECOES = False', 'RESPONSAVEL_REVISAO = "Operador do notebook"\nAPROVAR_CORRECOES = False')
        fonte = fonte.replace('"revisaoHumanaConfirmada": APROVAR_CORRECOES,',
            '"revisaoConfirmada": APROVAR_CORRECOES, "responsavelRevisao": RESPONSAVEL_REVISAO,')
        fonte = fonte.replace('dtype=torch.float16, attn_implementation=', 'torch_dtype=torch.float16, attn_implementation=')
        fonte = fonte.replace('"metodo": "Ajuste fino supervisionado com LoRA",',
            '"ambiente": "Kaggle", "gpu": torch.cuda.get_device_name(0),\n'
            '    "metodo": "Ajuste fino supervisionado com LoRA",')
        assert "google.colab" not in fonte and "files.upload" not in fonte and "files.download" not in fonte
        assert "/content/" not in fonte
        ast.parse(fonte)
    else:
        fonte = fonte.replace('Essa confirmação registra uma revisão humana;',
            'Essa confirmação registra a revisão identificada na variável RESPONSAVEL_REVISAO;')
        fonte = fonte.replace("GPU T4 no Colab", "GPU T4 no Kaggle").replace("depende do Colab", "depende do Kaggle")
        fonte = fonte.replace("## 2. Enviar a exportação do PostgreSQL\nEscolha o arquivo `dados-treinamento-chatbot.json` baixado da livraria.",
            "## 2. Ler a exportação do PostgreSQL\nAntes de executar, adicione `dados-treinamento-chatbot.json` ao Input do notebook como um dataset privado.")
        fonte = fonte.replace("## 9. Baixar o modelo e as evidências\nSão dois downloads. Aguarde o primeiro terminar antes de executar a célula seguinte.\nGuarde também o notebook com suas saídas; ele comprova o procedimento executado.",
            "## 9. Baixar o modelo e as evidências\nUse o painel Output do Kaggle ou os links das células para baixar o GGUF e o ZIP de evidências. Guarde o notebook com suas saídas. Preserve a privacidade dos dados e do notebook.")
    celula["source"] = fonte

notebook["cells"][0]["source"] += textwrap.dedent('''

## Configuração do Kaggle
1. Importe este notebook em um notebook privado do Kaggle.
2. Adicione a exportação JSON como Input privado. Ative Internet para baixar bibliotecas e o modelo público.
3. Quando os arquivos estiverem prontos, selecione GPU T4 x2; o código usa apenas a primeira GPU.
4. Execute seções 1 a 3, revise as propostas e confirme na seção 4 antes de treinar.
5. Ao terminar, baixe o modelo e as evidências do painel Output e encerre a sessão para parar o consumo da quota.
O notebook não publica os dados nem aciona API paga. Não é necessário conectar faturamento do Google Cloud.
''')
notebook["metadata"] = {"kernelspec": {"display_name": "Python 3", "language": "python", "name": "python3"},
    "language_info": {"name": "python"}}
destino = PASTA / "Treinamento_Chatbot_HF_Kaggle.ipynb"
destino.write_text(json.dumps(notebook, ensure_ascii=False, indent=2), encoding="utf-8")
print(destino)
