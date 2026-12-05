# Livraria HF — exemplo de configuração, sem senhas reais.
# O projeto não carrega arquivos .env automaticamente.
# Para o roteiro recomendado, iniciar-demonstracao.ps1 configura estes valores
# e solicita a senha do PostgreSQL e a configuração administrativa no terminal.
# Não é necessário executar este arquivo antes do launcher.

$env:LIVRARIA_DB_URL = 'jdbc:postgresql://127.0.0.1:5432/ecommerce_livros_entrega_final'
$env:LIVRARIA_DB_USUARIO = 'postgres'
$env:LIVRARIA_IA_HABILITADA = 'true'
$env:LIVRARIA_IA_MODELO = 'livraria-hf-v1'

# LIVRARIA_DB_SENHA: informe pelo prompt seguro do launcher; não grave aqui.
# LIVRARIA_ADMIN_USUARIO e LIVRARIA_ADMIN_SENHA_HASH:
# configure pelo scripts/configurar-admin.ps1 do projeto, na sessão de execução.
# LIVRARIA_CHAVE_CARTOES: a carga acadêmica requer a chave demonstrativa do projeto.
# Não substitua a chave de um banco preenchido sem migração de criptografia.
# Endpoint padrão da IA: http://127.0.0.1:11434 (propriedade livraria.ia.url).
# Não há chave de API paga necessária para o modelo GGUF local entregue.
