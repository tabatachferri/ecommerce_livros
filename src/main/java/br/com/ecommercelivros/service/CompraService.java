package br.com.ecommercelivros.service;

import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import jakarta.persistence.EntityManager;
import jakarta.persistence.LockModeType;
import jakarta.validation.Validator;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.beans.BeanUtils;
import java.math.*;
import java.time.*;
import java.util.*;

/** Intervenção: RF0031–RF0038. Regras e valores monetários são calculados no servidor. */
@Service
@Transactional
public class CompraService {
    private final LivroRepository livros;
    private final GrupoPrecificacaoRepository grupos;
    private final FornecedorRepository fornecedores;
    private final EntradaEstoqueRepository entradas;
    private final CarrinhoCompraRepository carrinhos;
    private final PedidoCompraRepository pedidos;
    private final CupomRepository cupons;
    private final ClienteRepository clientes;
    private final EnderecoClienteRepository enderecos;
    private final CartaoClienteRepository cartoes;
    private final BandeiraCartaoRepository bandeiras;
    private final LogOperacaoRepository logs;
    private final TransacaoClienteRepository transacoes;
    private final ProtecaoDados protecao;
    private final Validator validator;
    // Intervenção RN0044: reserva e disponibilidade são compartilhadas com a validação posterior do pagamento.
    private final ReservaCarrinhoService reservas;
    // Intervenção RN0032: relê o saldo protegido pelo bloqueio, inclusive quando o livro já estava no contexto JPA.
    private final EntityManager em;
    private static final BigDecimal ZERO = new BigDecimal("0.00");

    public CompraService(LivroRepository livros, GrupoPrecificacaoRepository grupos, FornecedorRepository fornecedores,
                         EntradaEstoqueRepository entradas, CarrinhoCompraRepository carrinhos, PedidoCompraRepository pedidos,
                         CupomRepository cupons, ClienteRepository clientes, EnderecoClienteRepository enderecos,
                         CartaoClienteRepository cartoes, BandeiraCartaoRepository bandeiras, LogOperacaoRepository logs,
                         TransacaoClienteRepository transacoes, ProtecaoDados protecao, Validator validator,
                         ReservaCarrinhoService reservas, EntityManager em) {
        this.livros=livros; this.grupos=grupos; this.fornecedores=fornecedores; this.entradas=entradas;
        this.carrinhos=carrinhos; this.pedidos=pedidos; this.cupons=cupons; this.clientes=clientes;
        this.enderecos=enderecos; this.cartoes=cartoes; this.bandeiras=bandeiras; this.logs=logs;
        this.transacoes=transacoes; this.protecao=protecao; this.validator=validator; this.reservas=reservas; this.em=em;
    }
    private void exigir(boolean condicao, String mensagem) { if (!condicao) throw new IllegalArgumentException(mensagem); }
    private void validar(Object form) {
        var erros = validator.validate(form);
        exigir(erros.isEmpty(), erros.stream().map(e -> e.getPropertyPath()+": "+e.getMessage()).sorted().reduce((a,b)->a+"; "+b).orElse("Dados inválidos."));
    }
    private BigDecimal dinheiro(BigDecimal valor) { return valor.setScale(2, RoundingMode.UNNECESSARY); }

    // RNF0012: toda escrita usa auditoria na mesma transação, sem credenciais de cartão.
    private void log(String ator, String op, String ref, String antes, String depois) {
        LogOperacao l=new LogOperacao(); l.setUsuario(ator); l.setOperacao(op); l.setReferencia(ref);
        l.setDataHora(LocalDateTime.now()); l.setAntes(antes); l.setDepois(depois); logs.save(l);
    }
    private String resumo(Livro l) { return "livro="+l.getId()+"; título="+l.getTitulo()+"; autor="+l.getAutor()+"; categorias="+l.getCategorias()+"; ano="+l.getAno()+"; editora="+l.getEditora()+"; edição="+l.getEdicao()+"; ISBN="+l.getIsbn()+"; páginas="+l.getPaginas()+"; sinopse="+l.getSinopse()+"; dimensões="+l.getAltura()+","+l.getLargura()+","+l.getProfundidade()+"; peso="+l.getPeso()+"; grupo="+l.getGrupo().getNome()+"; barras="+l.getCodigoBarras()+"; estoque="+l.getEstoque()+"; custo="+l.getMaiorCusto()+"; preço="+l.getPreco(); }
    // Intervenção RNF0012: registra também o prazo e o estado de reserva/retirada, preservando a máscara dos cartões.
    private String resumo(CarrinhoCompra c) { return "cliente="+(c.getCliente()==null?"":c.getCliente().getId())+"; itens="+c.getItens().stream().map(i->i.getLivro().getId()+"x"+i.getQuantidade()+"; reservado="+i.isReservaAtiva()+"; retirado="+i.isRetirado()).toList()+"; prazo="+c.getBloqueioAte()+"; ultimaInclusao="+c.getUltimaInclusaoEm()+"; expirado="+c.isExpirado()+"; aviso="+c.getAvisoReserva()+"; endereço="+enderecoTexto(c.getEndereco())+"; cartões="+c.getPagamentos().stream().map(p->p.getBandeira()+" final "+p.getUltimosDigitos()+"="+p.getValor()).toList()+"; cupons="+c.getCodigosCupons()+"; finalizado="+c.isFinalizado(); }
    public String enderecoTexto(EnderecoPedido e) { return e==null?"":e.getApelido()+"; "+e.getTipoResidencia()+"; "+e.getTipoLogradouro()+" "+e.getLogradouro()+", "+e.getNumero()+"; "+e.getBairro()+"; "+e.getCep()+"; "+e.getCidade()+"/"+e.getEstado()+"; "+e.getPais()+"; "+e.getObservacoes(); }

    /** Pré-condição da entrega: o livro é criado pela funcionalidade, não por tabela fictícia. */
    public Livro cadastrarLivro(LivroForm f, String ator) {
        validar(f); exigir(livros.findAll().stream().noneMatch(l->l.getIsbn().equals(f.getIsbn().trim())),"ISBN já cadastrado.");
        GrupoPrecificacao grupo=grupos.findById(f.getGrupo()).orElseThrow(()->new IllegalArgumentException("Selecione um grupo de precificação cadastrado."));
        Livro l=new Livro(); BeanUtils.copyProperties(f,l); l.setTitulo(f.getTitulo().trim()); l.setIsbn(f.getIsbn().trim());
        l.setCategorias(Arrays.stream(f.getCategorias().split(",")).map(String::trim).filter(s->!s.isEmpty()).distinct().toList());
        exigir(!l.getCategorias().isEmpty(),"Informe ao menos uma categoria (RN0011)."); l.setGrupo(grupo); livros.saveAndFlush(l);
        log(ator,"CADASTRAR_LIVRO",l.getId().toString(),"",resumo(l)); return l;
    }
    public void entrada(EntradaForm f, String ator) {
        validar(f); Livro l=livros.bloquear(f.getLivroId()).orElseThrow(()->new IllegalArgumentException("Livro não encontrado."));
        Fornecedor fornecedor=fornecedores.findById(f.getFornecedor()).orElseThrow(()->new IllegalArgumentException("Fornecedor não cadastrado."));
        String antes=resumo(l); EntradaEstoque e=new EntradaEstoque(); e.setLivro(l); e.setQuantidade(f.getQuantidade());
        e.setCusto(dinheiro(f.getCusto())); e.setFornecedor(fornecedor); e.setDataEntrada(f.getDataEntrada()); entradas.saveAndFlush(e);
        l.setEstoque(Math.addExact(l.getEstoque(),f.getQuantidade())); l.setMaiorCusto(l.getMaiorCusto().max(f.getCusto()));
        log(ator,"ENTRADA_ESTOQUE",e.getId().toString(),"","livro="+l.getId()+"; quantidade="+e.getQuantidade()+"; custo="+e.getCusto()+"; fornecedor="+f.getFornecedor()+"; data="+f.getDataEntrada());
        log(ator,"ATUALIZAR_ESTOQUE_PRECO",l.getId().toString(),antes,resumo(l));
    }

    public CarrinhoCompra abrir(Long clienteId, String ator) {
        Cliente cliente=clientes.findById(clienteId).orElseThrow(()->new IllegalArgumentException("Cliente não encontrado."));
        // Intervenção: ID UUID já atribuído faz o JPA usar merge; retorna a instância gerenciada.
        CarrinhoCompra c=new CarrinhoCompra(); c.setId(UUID.randomUUID().toString()); c.setCliente(cliente); c=carrinhos.save(c);
        log(ator,"ABRIR_CARRINHO",c.getId(),"",resumo(c)); return c;
    }
    // RF0031/RN0044: visitante possui carrinho da sessão sem criar um cliente fictício; reserva segue a regra comum.
    public CarrinhoCompra abrirVisitante(String ator){
        CarrinhoCompra carrinho=new CarrinhoCompra();carrinho.setId(UUID.randomUUID().toString());
        carrinho=carrinhos.save(carrinho);log(ator,"ABRIR_CARRINHO_VISITANTE",carrinho.getId(),"",resumo(carrinho));return carrinho;
    }
    // RF0033: login assume somente o carrinho anônimo da própria sessão, sem renovar prazo ou recompor itens expirados.
    public CarrinhoCompra identificarVisitante(String id,Long clienteId,String ator){
        CarrinhoCompra carrinho=carrinho(id);
        exigir(!carrinho.isFinalizado(),"Carrinho já finalizado.");
        exigir(carrinho.getCliente()==null||clienteId.equals(carrinho.getCliente().getId()),"Carrinho pertence a outro cliente.");
        Cliente cliente=clientes.findById(clienteId).orElseThrow(()->new IllegalArgumentException("Cliente não encontrado."));
        exigir(cliente.isAtivo(),"Cliente inativo.");
        if(carrinho.getCliente()==null){String antes=resumo(carrinho);carrinho.setCliente(cliente);log(ator,"IDENTIFICAR_CARRINHO",id,antes,resumo(carrinho));}
        return carrinho;
    }
    public CarrinhoCompra carrinho(String id) {
        // Intervenção RN0032/RN0044: revisão de leitura pode confirmar ajuste/expiração; não pode ser readOnly.
        reservas.bloquear();
        CarrinhoCompra c=carrinhos.bloquear(id).orElseThrow(()->new IllegalArgumentException("Selecione o cliente para começar a compra."));
        if (reservas.revisar(c,"sistema/reserva-carrinho")) invalidarSelecao(c);
        return c;
    }
    private void invalidarSelecao(CarrinhoCompra c) {
        // Intervenção RN0032: mudanças automáticas exigem revisar o pagamento, sem reutilizar valores do total anterior.
        // Pagamentos já vinculados ao pedido são snapshots e permanecem preservados.
        if (!c.isFinalizado() && (!c.getPagamentos().isEmpty() || !c.getCodigosCupons().isEmpty())) {
            String antes=resumo(c); c.getPagamentos().clear(); c.getCodigosCupons().clear();
            log("sistema/reserva-carrinho","REVISAR_PAGAMENTO_CARRINHO",c.getId(),antes,resumo(c));
        }
    }
    private CarrinhoCompra editar(String id) {
        CarrinhoCompra c=carrinho(id);
        exigir(!c.isFinalizado(),"Esta compra já foi finalizada. Inicie outro carrinho."); return c;
    }
    public void item(String id, Long livroId, int quantidade, boolean adicionar, String ator) {
        CarrinhoCompra c=editar(id); Livro l=livros.bloquear(livroId).orElseThrow(()->new IllegalArgumentException("Livro não encontrado."));
        // Intervenção RN0032/RN0044: uma entrada concorrente pode ter ocorrido após a leitura do carrinho.
        em.refresh(l,LockModeType.PESSIMISTIC_WRITE);
        ItemCarrinho item=c.getItens().stream().filter(i->i.getLivro().getId().equals(livroId)).findFirst().orElse(null);
        // Intervenção RNF0042: readição começa com a quantidade solicitada; unidades expiradas não voltam automaticamente.
        long nova=adicionar?(long)quantidade+(item==null || item.isRetirado()?0:item.getQuantidade()):quantidade;
        exigir(quantidade>0 && nova<=Integer.MAX_VALUE,"Informe quantidade positiva.");
        exigir(adicionar || (item!=null && !item.isRetirado()),"Adicione o item novamente ao carrinho antes de comprar (RNF0042).");
        exigir(l.isAtivo() && nova<=reservas.disponivel(l,id),"Quantidade indisponível em estoque: considere as reservas de outros carrinhos (RN0031/RN0044).");
        String antes=resumo(c); if(item==null) { exigir(adicionar,"Item não está no carrinho."); item=new ItemCarrinho(); item.setCarrinho(c); item.setLivro(l); c.getItens().add(item); }
        item.setQuantidade((int)nova); item.setReservaAtiva(true); item.setRetirado(false); item.setMotivoRetirada(null); item.setRetiradoEm(null);
        // Intervenção RN0044: somente uma inclusão bem-sucedida renova o prazo global de todos os itens.
        if(adicionar) reservas.renovar(c);
        log(ator,adicionar?"ADICIONAR_ITEM":"ALTERAR_QUANTIDADE",id,antes,resumo(c));
    }
    public void remover(String id, Long livroId, String ator) {
        CarrinhoCompra c=editar(id); String antes=resumo(c); exigir(c.getItens().removeIf(i->i.getLivro().getId().equals(livroId)),"Item não está no carrinho.");
        log(ator,"EXCLUIR_ITEM",id,antes,resumo(c));
    }
    public BigDecimal subtotal(CarrinhoCompra c) { return c.getItens().stream().map(ItemCarrinho::getSubtotal).reduce(ZERO,BigDecimal::add); }
    /** RF0034: base R$ 8 SP, R$ 12 demais Sudeste, R$ 20 demais estados; mais R$ 2/kg iniciado.
     * Critério de demonstração documentado; peso cadastrado em kg e endereço determinam o frete. */
    public BigDecimal frete(CarrinhoCompra c) {
        if(c.getEndereco()==null || c.getItensAtivos().isEmpty()) return ZERO;
        String estado=c.getEndereco().getEstado().trim().toUpperCase(Locale.ROOT);
        BigDecimal base=new BigDecimal(estado.equals("SP")?"8.00":List.of("RJ","MG","ES").contains(estado)?"12.00":"20.00");
        BigDecimal peso=c.getItensAtivos().stream().map(i->i.getLivro().getPeso().multiply(BigDecimal.valueOf(i.getQuantidade()))).reduce(BigDecimal.ZERO,BigDecimal::add);
        return base.add(peso.setScale(0,RoundingMode.CEILING).multiply(new BigDecimal("2.00")));
    }
    public BigDecimal total(CarrinhoCompra c) { return subtotal(c).add(frete(c)); }

    public void endereco(String id, Long enderecoId, EnderecoForm novo, boolean incorporar, String ator) {
        CarrinhoCompra c=editar(id); String antes=resumo(c); EnderecoPedido snapshot=new EnderecoPedido();
        if(enderecoId!=null) {
            EnderecoCliente e=enderecos.findById(enderecoId).orElseThrow(()->new IllegalArgumentException("Endereço não encontrado."));
            exigir(e.getCliente().getId().equals(c.getCliente().getId()) && e.isEntrega(),"Selecione endereço de entrega deste cliente."); BeanUtils.copyProperties(e,snapshot);
        } else {
            // RN0023: apelido sugerido não acrescenta um campo obrigatório ao endereço do checkout.
            if(novo.getApelido()==null || novo.getApelido().isBlank()) novo.setApelido("Entrega"); validar(novo); BeanUtils.copyProperties(novo,snapshot);
            if(incorporar) {
                clientes.buscarParaEscrita(c.getCliente().getId()).orElseThrow(); EnderecoCliente e=new EnderecoCliente(); BeanUtils.copyProperties(novo,e);
                e.setCliente(c.getCliente()); e.setResidencial(false); e.setCobranca(false); e.setEntrega(true); enderecos.saveAndFlush(e);
                log(ator,"INCORPORAR_ENDERECO",e.getId().toString(),"",enderecoTexto(snapshot));
            }
        }
        c.setEndereco(snapshot); log(ator,"SELECIONAR_ENDERECO",id,antes,resumo(c));
    }
    public void cartao(String id, Long cartaoId, CartaoForm novo, boolean incorporar, BigDecimal valor, String ator) {
        CarrinhoCompra c=editar(id); exigir(valor!=null && valor.signum()>0 && valor.scale()<=2,"Informe valor positivo em reais, com até duas casas decimais.");
        String antes=resumo(c); PagamentoPedido p=new PagamentoPedido(); p.setCarrinho(c); p.setValor(dinheiro(valor));
        if(cartaoId!=null) {
            CartaoCliente cartao=cartoes.findById(cartaoId).orElseThrow(()->new IllegalArgumentException("Cartão não encontrado."));
            exigir(cartao.getCliente().getId().equals(c.getCliente().getId()),"Selecione cartão deste cliente.");
            exigir(c.getPagamentos().stream().noneMatch(x->cartaoId.equals(x.getCartaoPerfilId())),"Este cartão já está selecionado. Remova-o para alterar o valor.");
            BeanUtils.copyProperties(cartao,p,"id","cliente","preferencial"); p.setCartaoPerfilId(cartaoId);
        } else {
            validar(novo); exigir(bandeiras.existsById(novo.getBandeira()),"Bandeira não cadastrada (RN0025).");
            p.setNomeImpresso(novo.getNomeImpresso().trim()); p.setBandeira(novo.getBandeira()); p.setUltimosDigitos(novo.getNumero().substring(novo.getNumero().length()-4));
            p.setNumeroProtegido(protecao.protegerCartao(novo.getNumero()));
            if(incorporar) {
                clientes.buscarParaEscrita(c.getCliente().getId()).orElseThrow(); CartaoCliente cartao=new CartaoCliente(); BeanUtils.copyProperties(p,cartao,"id"); cartao.setCliente(c.getCliente());
                cartao.setPreferencial(cartoes.findByClienteIdOrderByIdAsc(c.getCliente().getId()).isEmpty()); cartoes.saveAndFlush(cartao); p.setCartaoPerfilId(cartao.getId());
                log(ator,"INCORPORAR_CARTAO",cartao.getId().toString(),"","cliente="+c.getCliente().getId()+"; nome="+cartao.getNomeImpresso()+"; bandeira="+cartao.getBandeira()+"; final="+cartao.getUltimosDigitos()+"; preferencial="+cartao.isPreferencial());
            }
        }
        c.getPagamentos().add(p); log(ator,"ADICIONAR_PAGAMENTO",id,antes,resumo(c));
    }
    public void removerCartao(String id, Long pagamentoId, String ator) {
        CarrinhoCompra c=editar(id); String antes=resumo(c); exigir(c.getPagamentos().removeIf(p->p.getId().equals(pagamentoId)),"Pagamento não encontrado.");
        log(ator,"REMOVER_PAGAMENTO",id,antes,resumo(c));
    }
    /** RN0033/RN0036: todos os valores inteiros são somados; rejeita qualquer cupom removível sem faltar pagamento. */
    private List<Cupom> selecionarCupons(CarrinhoCompra c, List<String> codigos) {
        exigir(new HashSet<>(codigos).size()==codigos.size(),"Não repita o mesmo cupom."); List<Cupom> lista=new ArrayList<>();
        // Ordem estável de bloqueio evita interbloqueio entre compras concorrentes.
        for(String codigo:codigos.stream().sorted().toList()) {
            Cupom cupom=cupons.bloquear(codigo).orElseThrow(()->new IllegalArgumentException("Cupom não encontrado: "+codigo));
            exigir(!cupom.isUtilizado(),"Cupom já utilizado.");
            // Intervenção RN0037: crédito de diferença fica indisponível enquanto a compra de origem não for aprovada.
            exigir(cupom.isLiberado(),"Cupom aguarda aprovação da compra de origem.");
            exigir(("TROCA".equals(cupom.getTipo()) || "PROMOCIONAL".equals(cupom.getTipo())) && cupom.getValor()!=null && cupom.getValor().signum()>0,"Cupom inválido (RN0037).");
            exigir(cupom.getCliente()==null || cupom.getCliente().getId().equals(c.getCliente().getId()),"Cupom pertence a outro cliente."); lista.add(cupom);
        }
        exigir(lista.stream().filter(x->"PROMOCIONAL".equals(x.getTipo())).count()<=1,"Apenas um cupom promocional por compra (RN0033).");
        BigDecimal soma=lista.stream().map(Cupom::getValor).reduce(ZERO,BigDecimal::add);
        exigir(lista.stream().noneMatch(x->soma.subtract(x.getValor()).compareTo(total(c))>=0),"Há cupom desnecessário: retire-o (RN0036)."); return lista;
    }
    public void cupons(String id, String codigos, String ator) {
        CarrinhoCompra c=editar(id); exigir(c.getEndereco()!=null && !c.getItens().isEmpty(),"Selecione itens e endereço antes dos cupons.");
        List<String> lista=Arrays.stream(codigos.split(",")).map(String::trim).filter(s->!s.isEmpty()).toList(); selecionarCupons(c,lista);
        String antes=resumo(c); c.setCodigosCupons(new ArrayList<>(lista)); log(ator,"SELECIONAR_CUPONS",id,antes,resumo(c));
    }
    @Transactional(readOnly=true)
    public BigDecimal valorCupons(CarrinhoCompra c) { return cupons.findAll().stream().filter(x->c.getCodigosCupons().contains(x.getCodigo())).map(Cupom::getValor).reduce(ZERO,BigDecimal::add); }
    // RF0037: consulta dos cupons disponíveis para selecionar os códigos sem manipular o banco.
    @Transactional(readOnly=true)
    public List<Cupom> cuponsDisponiveis(CarrinhoCompra c) {
        return cupons.findAll().stream().filter(x->x.isLiberado() && !x.isUtilizado() && (x.getCliente()==null || x.getCliente().getId().equals(c.getCliente().getId()))).toList();
    }
    public BigDecimal restante(CarrinhoCompra c) { return total(c).subtract(valorCupons(c)).max(ZERO); }

    /** RF0038: persistência atômica e repetição segura do mesmo envio, sem aprovar pagamento ou baixar estoque. */
    public PedidoCompra finalizar(String id, String ator) {
        // Intervenção: todos os comandos de reserva obtêm a mesma trava no banco antes de carrinho/cupom/livro.
        reservas.bloquear();
        CarrinhoCompra c=carrinhos.bloquear(id).orElseThrow(()->new IllegalArgumentException("Carrinho não encontrado."));
        // RF0033: mesmo uma chamada direta ao serviço não cria pedido sem um cliente identificado.
        exigir(c.getCliente()!=null,"Entre na sua conta para finalizar a compra.");
        boolean ajustado=reservas.revisar(c,ator);
        if(c.isFinalizado()) return pedidos.findByCarrinhoId(id).orElseThrow();
        // Intervenção RN0032: confirma os ajustes e retorna ao carrinho sem exceção que desfaria a revisão transacional.
        if(ajustado) { invalidarSelecao(c); return null; }
        exigir(!c.isCompraBloqueada(),"Adicione novamente os itens retirados antes de finalizar a compra (RNF0042).");
        exigir(!c.getItensAtivos().isEmpty(),"Inclua itens no carrinho."); exigir(c.getEndereco()!=null,"Selecione o endereço de entrega.");
        List<Cupom> selecionados=selecionarCupons(c,c.getCodigosCupons()); BigDecimal credito=selecionados.stream().map(Cupom::getValor).reduce(ZERO,BigDecimal::add);
        BigDecimal total=total(c), restante=total.subtract(credito).max(ZERO);
        BigDecimal pago=c.getPagamentos().stream().map(PagamentoPedido::getValor).reduce(ZERO,BigDecimal::add);
        exigir(pago.compareTo(restante)==0,"A soma dos cartões deve ser exatamente R$ "+restante+" após usar o valor máximo dos cupons (RN0035).");
        exigir(restante.signum()>0 || c.getPagamentos().isEmpty(),"Remova cartões quando os cupons cobrirem toda a compra.");
        // RN0034/RN0035: ter cupom não dispensa o mínimo em qualquer divisão do pagamento.
        // A exceção só cobre saldo TOTAL positivo inferior a R$ 10 após usar os cupons.
        // Saldo zero já exige ausência de cartões; saldo de exatamente R$ 10 não usa a exceção.
        BigDecimal minimoCartao=new BigDecimal("10.00");
        boolean saldoReduzidoPorCupons=credito.signum()>0 && restante.signum()>0 && restante.compareTo(minimoCartao)<0;
        for(PagamentoPedido p:c.getPagamentos()) exigir(p.getValor().compareTo(minimoCartao)>=0 || saldoReduzidoPorCupons,
            "Cada cartão deve pagar ao menos R$ 10,00. A exceção vale somente quando o saldo total após os cupons for menor que R$ 10,00 (RN0034/RN0035).");
        String antes=resumo(c); PedidoCompra pedido=new PedidoCompra(); pedido.setCarrinhoId(id); pedido.setCliente(c.getCliente()); pedido.setDataHora(LocalDateTime.now());
        pedido.setStatus("EM PROCESSAMENTO"); EnderecoPedido e=new EnderecoPedido(); BeanUtils.copyProperties(c.getEndereco(),e); pedido.setEndereco(e);
        pedido.setSubtotal(subtotal(c)); pedido.setFrete(frete(c)); pedido.setTotal(total); pedido.setValorCupons(credito); pedido.setCreditoGerado(credito.subtract(total).max(ZERO));
        for(ItemCarrinho i:c.getItensAtivos()) { ItemPedido item=new ItemPedido(); item.setPedido(pedido); item.setLivroId(i.getLivro().getId()); item.setTitulo(i.getLivro().getTitulo()); item.setQuantidade(i.getQuantidade()); item.setPrecoUnitario(i.getLivro().getPreco());
            // Intervenção RF0055: preserva a classificação existente no momento da compra.
            item.setCategorias(i.getLivro().getCategorias()); pedido.getItens().add(item); }
        for(Cupom cupom:selecionados) {
            UsoCupom uso=new UsoCupom(); uso.setPedido(pedido); uso.setCupom(cupom); uso.setValor(cupom.getValor()); pedido.getCupons().add(uso);
            if("TROCA".equals(cupom.getTipo())) { cupom.setUtilizado(true); log(ator,"UTILIZAR_CUPOM",cupom.getCodigo(),"utilizado=false; valor="+cupom.getValor(),"utilizado=true; valor="+cupom.getValor()); }
        }
        if(pedido.getCreditoGerado().signum()>0) {
            // Intervenção RN0036/RN0037: emite a diferença, mas impede gasto antes de validar a compra que a originou.
            Cupom novo=new Cupom(); novo.setCodigo("TROCA-"+UUID.randomUUID()); novo.setTipo("TROCA"); novo.setCliente(c.getCliente()); novo.setValor(pedido.getCreditoGerado()); novo.setLiberado(false); cupons.save(novo); pedido.setCupomGerado(novo);
            log(ator,"GERAR_CUPOM_DIFERENCA",novo.getCodigo(),"","cliente="+c.getCliente().getId()+"; tipo=TROCA; valor="+novo.getValor()+"; utilizado=false; liberado=false");
        }
        pedidos.saveAndFlush(pedido);
        // Intervenção: o cupom de troca só pode ser devolvido por este pedido em caso de reprovação.
        for(Cupom cupom:selecionados) if("TROCA".equals(cupom.getTipo())) {
            cupom.setPedidoUtilizacaoId(pedido.getId());
            log(ator,"VINCULAR_USO_CUPOM",cupom.getCodigo(),"pedido=nenhum","pedido="+pedido.getId());
        }
        if(pedido.getCupomGerado()!=null) {
            pedido.getCupomGerado().setPedidoOrigemId(pedido.getId());
            log(ator,"VINCULAR_ORIGEM_CUPOM",pedido.getCupomGerado().getCodigo(),"origem=nenhuma","origem="+pedido.getId()+"; liberado=false");
        }
        for(PagamentoPedido p:c.getPagamentos()) { p.setPedido(pedido); pedido.getPagamentos().add(p); log(ator,"VINCULAR_PAGAMENTO",p.getId().toString(),"pedido=nenhum","pedido="+pedido.getId()+"; final="+p.getUltimosDigitos()+"; valor="+p.getValor()); }
        c.setFinalizado(true); log(ator,"FINALIZAR_CARRINHO",id,antes,resumo(c));
        // Intervenção RN0038: a validação posterior atualiza este registro, sem duplicar a transação do cliente.
        TransacaoCliente t=new TransacaoCliente(); t.setPedido(pedido); t.setCliente(c.getCliente()); t.setDataHora(pedido.getDataHora()); t.setValor(total); t.setStatus(pedido.getStatus()); t.setDescricao("Pedido #"+pedido.getId()); transacoes.save(t);
        // RNF0012: o registro agregado inclui os dados dos itens e dos usos de cupom inseridos em cascata.
        String detalhes="pedido="+pedido.getId()+"; cliente="+c.getCliente().getId()+"; status="+pedido.getStatus()+"; subtotal="+pedido.getSubtotal()+"; frete="+pedido.getFrete()+"; total="+total+"; cupons="+credito+" "+selecionados.stream().map(x->x.getCodigo()+"="+x.getValor()).toList()+"; diferença="+pedido.getCreditoGerado()+"; endereço="+enderecoTexto(e)+"; itens="+pedido.getItens().stream().map(i->i.getLivroId()+" "+i.getTitulo()+"x"+i.getQuantidade()+"@"+i.getPrecoUnitario()).toList();
        log(ator,"CRIAR_PEDIDO",pedido.getId().toString(),"",detalhes); log(ator,"REGISTRAR_TRANSACAO_CLIENTE",c.getCliente().getId().toString(),"",detalhes); return pedido;
    }
    // Intervenção: a consulta pode atualizar a expiração do carrinho de origem, mantendo o snapshot do pedido intacto.
    public PedidoCompra pedido(Long pedidoId, String carrinhoId) {
        PedidoCompra p=pedidos.findById(pedidoId).orElseThrow(()->new IllegalArgumentException("Pedido não encontrado."));
        // Intervenção: permite consultar a compra anterior depois de abrir novo carrinho do mesmo cliente.
        CarrinhoCompra atual=carrinho(carrinhoId);
        exigir(atual.getCliente()!=null && p.getCliente().getId().equals(atual.getCliente().getId()),"Pedido não pertence a esta sessão."); return p;
    }
}
