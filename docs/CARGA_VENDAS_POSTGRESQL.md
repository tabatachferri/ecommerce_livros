# Livros, estoque e vendas para o gráfico

Esta preparação cria dados acadêmicos no banco persistente local `ecommerce_livros`. Os títulos e o cliente da carga são fictícios e estão identificados como demonstração. O cliente anteriormente cadastrado é preservado.

## Execução explícita

No terminal PowerShell do IntelliJ, dentro da pasta do projeto:

```powershell
.\scripts\cadastrar-vendas-grafico.ps1
```

A senha do PostgreSQL é solicitada localmente se não estiver configurada na sessão. O script compila, salva uma cópia de segurança em `tmp/carga-vendas`, executa a carga e fecha a conexão. Não abre outra instância do sistema na porta 8080. Ao terminar, consulta o próprio banco e grava as contagens e os totais em `output/demonstracao-vendas-postgres.json`, sem dados pessoais ou senhas.

Não habilite `carga-grafico` na inicialização cotidiana. Para utilizar o sistema com os dados persistidos, use `scripts/iniciar-grafico.ps1 -Demonstracao`. A carga não é executada por esse comando de uso comum.

## Cadastros preparados

* Um cliente sintético separado do cadastro anterior, com endereço completo de residência, cobrança e entrega.
* Três livros fictícios: Horizontes da Literatura, Fundamentos de Tecnologia e Percursos da História, todos identificados como Demonstração.
* Uma entrada de 100 unidades de cada livro, com custos de R$ 10, R$ 15 e R$ 20. No grupo Padrao, os preços são R$ 12, R$ 18 e R$ 24.
* Doze pedidos: oito ENTREGUE, um EM PROCESSAMENTO, um REPROVADA, um APROVADA e um EM TRANSPORTE.

Os serviços do sistema realizam cadastro, validações, carrinho, endereço, cartão sintético, finalização, validação do pagamento, baixa de estoque, despacho e confirmação da entrega. Nenhuma cobrança é enviada a instituição financeira. O perfil `demonstracao` usa a operadora acadêmica já existente.

Para representar meses anteriores, as datas dos pedidos sintéticos, de suas transações e de suas etapas são ajustadas explicitamente e auditadas como `DATAR_VENDA_DEMONSTRACAO`. Não são vendas reais ocorridas no passado. As datas dos logs registram o momento efetivo da preparação.

## Valores esperados no gráfico

Selecione início **01/01/2026**, fim **31/10/2026** e as categorias Literatura, Tecnologia e História.

| Mês | Literatura | Tecnologia | História |
| --- | ---: | ---: | ---: |
| 01/2026 | R$ 24,00 | R$ 36,00 | R$ 0,00 |
| 02/2026 | R$ 48,00 | R$ 0,00 | R$ 24,00 |
| 03/2026 | R$ 12,00 | R$ 54,00 | R$ 48,00 |
| 04/2026 a 09/2026 | R$ 0,00 | R$ 0,00 | R$ 0,00 |
| 10/2026 | R$ 24,00 | R$ 0,00 | R$ 0,00 |

O total dos produtos ENTREGUE desta carga é **R$ 270,00**, sem frete. Os outros quatro estados não entram no cálculo. Se o pedido EM TRANSPORTE da demonstração for confirmado como entregue, Literatura em outubro aumenta em R$ 12,00 na consulta seguinte.

Depois da carga, antes de novas operações, os estoques físicos dos três livros são 88, 95 e 97 unidades. A compra EM PROCESSAMENTO mantém uma reserva separada enquanto vigente; a disponibilidade pode ser menor que o estoque físico. A baixa é efetuada pelo serviço de pagamento, sem lançar uma segunda saída na entrega.

## Preservação e repetição

A carga é aditiva, transacional e exige confirmação explícita. Ela não apaga nem sobrescreve clientes, livros, entradas ou pedidos anteriores. Uma trava transacional PostgreSQL e um marcador em `log_operacao` impedem duplicação em execuções repetidas ou simultâneas. Se um ISBN ou e-mail reservado estiver em uso sem o marcador, a rotina interrompe a execução para conferência.

O agendador de revisão de carrinhos fica desabilitado nessa execução pontual para evitar manutenção dos carrinhos preexistentes em segundo plano. A rotina normal da aplicação mantém seu funcionamento habitual.

## Conferência no pgAdmin

```sql
-- Confere quantidades sem alterar registros.
SELECT 'Clientes' AS cadastro, count(*) AS quantidade FROM cliente
UNION ALL SELECT 'Livros', count(*) FROM livro
UNION ALL SELECT 'Entradas de estoque', count(*) FROM entrada_estoque
UNION ALL SELECT 'Pedidos', count(*) FROM pedido_compra;

-- Confere os estados das compras persistidas.
SELECT status, count(*) AS quantidade
FROM pedido_compra GROUP BY status ORDER BY status;

-- Compara a soma dos produtos entregues com o gráfico por mês e categoria.
SELECT to_char(p.data_hora, 'MM/YYYY') AS mes, c.categoria,
       sum(i.quantidade * i.preco_unitario) AS valor
FROM pedido_compra p
JOIN item_pedido i ON i.pedido_id=p.id
JOIN item_pedido_categoria c ON c.item_pedido_id=i.id
WHERE p.status='ENTREGUE'
  AND p.data_hora >= '2026-01-01' AND p.data_hora < '2026-11-01'
GROUP BY to_char(p.data_hora, 'MM/YYYY'), c.categoria
ORDER BY mes, categoria;
```

Se houver outros cadastros e vendas na base, as quantidades e os valores gerais também os incluem. Os valores esperados acima dizem respeito aos novos dados da demonstração.
