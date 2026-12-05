package br.com.ecommercelivros.config;

import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import jakarta.validation.Validator;
import org.springframework.boot.ApplicationArguments;
import org.springframework.boot.ApplicationRunner;
import org.springframework.context.annotation.Profile;
import org.springframework.core.annotation.Order;
import org.springframework.core.env.Environment;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.validation.BeanPropertyBindingResult;

import java.math.BigDecimal;
import java.time.*;
import java.util.*;

/** Intervenção RF0055: carga acadêmica explícita no PostgreSQL persistente.
 * Usa os serviços reais de cadastro, estoque, compra, pagamento e entrega;
 * somente as datas são ajustadas para representar vendas de meses anteriores. */
@Component
@Profile("carga-grafico")
@Order(50)
public class CargaVendasDemonstracao implements ApplicationRunner {
    private static final String ATOR = "demonstracao-grafico-postgres/v1";
    private static final String MARCADOR = "CARGA_VENDAS_GRAFICO_V1";
    private static final String EMAIL = "demonstracao.grafico@livraria.example";
    private final Environment env;
    private final JdbcTemplate jdbc;
    private final CompraService compras;
    private final ClienteService cadastro;
    private final PagamentoService pagamentos;
    private final EntregaService entregas;
    private final ClienteRepository clientes;
    private final EnderecoClienteRepository enderecos;
    private final LivroRepository livros;
    private final LogOperacaoRepository logs;
    private final TransacaoClienteRepository transacoes;
    private final Validator validator;

    public CargaVendasDemonstracao(Environment env, JdbcTemplate jdbc, CompraService compras,
            ClienteService cadastro, PagamentoService pagamentos, EntregaService entregas,
            ClienteRepository clientes, EnderecoClienteRepository enderecos, LivroRepository livros,
            LogOperacaoRepository logs, TransacaoClienteRepository transacoes, Validator validator) {
        this.env=env; this.jdbc=jdbc; this.compras=compras; this.cadastro=cadastro;
        this.pagamentos=pagamentos; this.entregas=entregas; this.clientes=clientes;
        this.enderecos=enderecos; this.livros=livros; this.logs=logs;
        this.transacoes=transacoes; this.validator=validator;
    }

    @Override
    @Transactional
    public void run(ApplicationArguments args) {
        // Intervenção: não permite carga acidental no H2, em servidor remoto ou com operadora financeira real.
        if (!env.getProperty("livraria.carga-grafico.confirmada", Boolean.class, false)
                || !Arrays.asList(env.getActiveProfiles()).containsAll(List.of("postgres", "demonstracao"))
                || !env.getProperty("spring.datasource.url", "").matches(
                    "jdbc:postgresql://(?:localhost|127\\.0\\.0\\.1):[0-9]+/ecommerce_livros")) {
            throw new IllegalStateException("Carga exige confirmação explícita e perfis postgres,demonstracao no banco local ecommerce_livros.");
        }
        // Intervenção: trava transacional impede duas cargas simultâneas; o marcador evita duplicação ao repetir.
        jdbc.queryForObject("SELECT pg_advisory_xact_lock(?)", (rs, n) -> 0, 1840482423);
        if (jdbc.queryForObject("SELECT count(*) FROM log_operacao WHERE operacao=? AND usuario=?",
                Long.class, MARCADOR, ATOR) > 0) {
            System.out.println("CARGA_GRAFICO: já aplicada; nenhum cadastro ou pedido duplicado.");
            return;
        }
        if (clientes.existsByEmailAndIdNot(EMAIL, -1L))
            throw new IllegalStateException("E-mail reservado da demonstração já existe sem o marcador. Confira antes de executar.");

        // Intervenção: cliente próprio da demonstração preserva integralmente o cliente cadastrado pela aluna.
        Cliente cliente = cliente();
        Livro literatura=livro("Literatura", "Horizontes da Literatura", "10.00", "978650100001");
        Livro tecnologia=livro("Tecnologia", "Fundamentos de Tecnologia", "15.00", "978650100002");
        Livro historia=livro("História", "Percursos da História", "20.00", "978650100003");

        venda(cliente,literatura,2,"ENTREGUE","2026-01-05T10:00:00");
        venda(cliente,tecnologia,2,"ENTREGUE","2026-01-20T10:00:00");
        venda(cliente,literatura,4,"ENTREGUE","2026-02-10T10:00:00");
        venda(cliente,historia,1,"ENTREGUE","2026-02-20T10:00:00");
        venda(cliente,literatura,1,"ENTREGUE","2026-03-05T10:00:00");
        venda(cliente,tecnologia,3,"ENTREGUE","2026-03-12T10:00:00");
        venda(cliente,historia,2,"ENTREGUE","2026-03-20T10:00:00");
        venda(cliente,literatura,2,"ENTREGUE","2026-10-15T10:00:00");
        venda(cliente,literatura,3,"EM PROCESSAMENTO","2026-10-20T10:00:00");
        venda(cliente,tecnologia,1,"REPROVADA","2026-10-21T10:00:00");
        venda(cliente,literatura,2,"APROVADA","2026-10-22T10:00:00");
        venda(cliente,literatura,1,"EM TRANSPORTE","2026-10-23T10:00:00");

        // Intervenção RNF0012: marcador e cadastros confirmam juntos; qualquer falha reverte a carga inteira.
        registrar(MARCADOR, cliente.getId().toString(), "", "3 livros; 300 unidades recebidas; 12 pedidos; 8 ENTREGUE; produtos entregues=270.00");
        logs.flush();
        System.out.println("CARGA_GRAFICO: preparação concluída; 3 livros, 3 entradas de estoque e 12 pedidos (8 ENTREGUE).");
    }

    private Cliente cliente() {
        ClienteForm f=new ClienteForm();
        f.setNome("Cliente demonstração de vendas HF"); f.setGenero("Feminino");
        f.setCpf(cpfLivre()); f.setEmail(EMAIL); f.setDataNascimento(LocalDate.of(1990,1,1));
        f.setTipoTelefone("Celular"); f.setDdd("11"); f.setTelefone("999998888");
        // Intervenção: senha sintética aleatória é armazenada somente como hash, sem ser exibida ou gravada em relatório.
        f.setSenha(UUID.randomUUID()+"Aa@"); f.setConfirmacaoSenha(f.getSenha());
        EnderecoForm e=new EnderecoForm(); e.setApelido("Casa demonstração"); e.setTipoResidencia("Casa");
        e.setTipoLogradouro("Rua"); e.setLogradouro("Endereço de Demonstração"); e.setNumero("100");
        e.setBairro("Centro"); e.setCep("08700000"); e.setCidade("Mogi das Cruzes"); e.setEstado("SP"); e.setPais("Brasil");
        f.setEndereco(e);
        // Intervenção: aplica as mesmas validações de formato, obrigatoriedade, CPF e unicidade do cadastro pela tela.
        var erros=new BeanPropertyBindingResult(f,"cliente");
        validator.validate(f).forEach(v -> erros.reject("formato",v.getMessage()));
        cadastro.validar(f,null,erros);
        if(erros.hasErrors()) throw new IllegalStateException("Cliente da demonstração inválido: "+erros.getAllErrors());
        return cadastro.cadastrar(f,ATOR);
    }

    private String cpfLivre() {
        // Intervenção: gera CPF sintético com dígitos verificadores e evita usar um CPF já presente na base.
        for(int base=100000001;base<100001000;base++) {
            String cpf=Integer.toString(base);
            for(int tamanho=9;tamanho<=10;tamanho++) {
                int soma=0;
                for(int i=0;i<tamanho;i++) soma+=(cpf.charAt(i)-'0')*(tamanho+1-i);
                int digito=(soma*10)%11; cpf+=digito==10?0:digito;
            }
            if(!clientes.existsByCpfAndIdNot(cpf,-1L)) return cpf;
        }
        throw new IllegalStateException("Não foi possível reservar CPF sintético para a demonstração.");
    }

    private Livro livro(String categoria, String titulo, String custo, String prefixoIsbn) {
        int soma=0; for(int i=0;i<12;i++) soma+=(prefixoIsbn.charAt(i)-'0')*(i%2==0?1:3);
        String isbn=prefixoIsbn+(10-soma%10)%10;
        // Intervenção: não sobrescreve um livro do catálogo que já utilize o ISBN reservado.
        if(livros.findAll().stream().anyMatch(l -> isbn.equals(l.getIsbn())))
            throw new IllegalStateException("ISBN reservado já existe sem o marcador: "+isbn);
        LivroForm f=new LivroForm(); f.setTitulo(titulo+" (Demonstração)"); f.setAutor("Autor de demonstração HF");
        f.setCategorias(categoria); f.setAno(2026); f.setEditora("Editora Demonstração HF"); f.setEdicao("1");
        f.setIsbn(isbn); f.setCodigoBarras(isbn); f.setPaginas(160); f.setSinopse("Livro fictício para demonstração acadêmica do histórico de vendas.");
        f.setAltura(new BigDecimal("21")); f.setLargura(new BigDecimal("14")); f.setProfundidade(new BigDecimal("2"));
        f.setPeso(new BigDecimal("0.50")); f.setGrupo("Padrao");
        Livro l=compras.cadastrarLivro(f,ATOR);
        EntradaForm entrada=new EntradaForm(); entrada.setLivroId(l.getId()); entrada.setQuantidade(100);
        entrada.setCusto(new BigDecimal(custo)); entrada.setFornecedor("Distribuidora HF"); entrada.setDataEntrada(LocalDate.of(2026,1,1));
        compras.entrada(entrada,ATOR);
        return l;
    }

    private void venda(Cliente cliente, Livro livro, int quantidade, String status, String data) {
        CarrinhoCompra carrinho=compras.abrir(cliente.getId(),ATOR);
        compras.item(carrinho.getId(),livro.getId(),quantidade,true,ATOR);
        compras.endereco(carrinho.getId(),enderecos.findByClienteIdOrderByIdAsc(cliente.getId()).getFirst().getId(),null,false,ATOR);
        CartaoForm cartao=new CartaoForm(); cartao.setNomeImpresso("Cliente demonstração HF"); cartao.setBandeira("Visa");
        cartao.setNumero(status.equals("REPROVADA")?"4000000000000002":"4111111111111111"); cartao.setCodigoSeguranca("123");
        compras.cartao(carrinho.getId(),null,cartao,false,compras.total(carrinho),ATOR);
        PedidoCompra pedido=compras.finalizar(carrinho.getId(),ATOR);
        // Intervenção: alcança cada estado pelas regras reais, incluindo a baixa de estoque apenas após aprovação.
        if(!status.equals("EM PROCESSAMENTO")) pagamentos.validar(pedido.getId(),ATOR);
        if(status.equals("EM TRANSPORTE")||status.equals("ENTREGUE")) entregas.despachar(pedido.getId(),ATOR);
        if(status.equals("ENTREGUE")) entregas.confirmarEntrega(pedido.getId(),ATOR);
        if(!pedido.getStatus().equals(status)) throw new IllegalStateException("Estado esperado não alcançado: "+status);

        // Intervenção: identifica como importação acadêmica o ajuste das datas, preservando sequência cronológica e auditoria.
        String antes="compra="+pedido.getDataHora()+"; validação="+pedido.getValidadoEm()+"; despacho="+pedido.getDespachadoEm()+"; entrega="+pedido.getEntregueEm();
        LocalDateTime historico=LocalDateTime.parse(data); pedido.setDataHora(historico);
        if(pedido.getValidadoEm()!=null) pedido.setValidadoEm(historico.plusHours(1));
        if(pedido.getDespachadoEm()!=null) pedido.setDespachadoEm(historico.plusDays(1));
        if(pedido.getEntregueEm()!=null) pedido.setEntregueEm(historico.plusDays(3));
        transacoes.findByPedidoId(pedido.getId()).ifPresent(t -> t.setDataHora(historico));
        registrar("DATAR_VENDA_DEMONSTRACAO",pedido.getId().toString(),antes,"compra="+historico+"; status="+status+"; datas acadêmicas para RF0055");
    }

    private void registrar(String operacao, String referencia, String antes, String depois) {
        LogOperacao log=new LogOperacao(); log.setDataHora(LocalDateTime.now()); log.setUsuario(ATOR);
        log.setOperacao(operacao); log.setReferencia(referencia); log.setAntes(antes); log.setDepois(depois); logs.save(log);
    }
}
