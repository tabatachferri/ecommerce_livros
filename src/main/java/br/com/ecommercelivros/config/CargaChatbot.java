package br.com.ecommercelivros.config;
import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import java.math.*;
import java.time.*;
import java.util.*;
import org.springframework.boot.*;
import org.springframework.context.annotation.Profile;
import org.springframework.core.env.Environment;
import org.springframework.core.io.ClassPathResource;
import org.springframework.jdbc.core.JdbcTemplate;
import org.springframework.stereotype.Component;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.json.JsonMapper;

// RNF0044: carga explícita, transacional e idempotente; preserva livros, pedidos e avaliações anteriores.
@Component @Profile("carga-chatbot") @org.springframework.core.annotation.Order(50)
public class CargaChatbot implements ApplicationRunner {
    private static final String ATOR="demonstracao-chatbot/v1";
    private final Environment env; private final JdbcTemplate jdbc; private final JsonMapper json;
    private final CompraService compras; private final LivroRepository livros; private final LogOperacaoRepository logs;
    private final ClienteRepository clientes; private final EnderecoClienteRepository enderecos;
    private final PagamentoService pagamentos; private final EntregaService entregas;
    private final ClienteService cadastro;
    public CargaChatbot(Environment env,JdbcTemplate jdbc,JsonMapper json,CompraService compras,LivroRepository livros,
            LogOperacaoRepository logs,ClienteRepository clientes,EnderecoClienteRepository enderecos,PagamentoService pagamentos,EntregaService entregas,ClienteService cadastro){
        this.env=env;this.jdbc=jdbc;this.json=json;this.compras=compras;this.livros=livros;this.logs=logs;
        this.clientes=clientes;this.enderecos=enderecos;this.pagamentos=pagamentos;this.entregas=entregas;
        this.cadastro=cadastro;
    }
    @Override @Transactional public void run(ApplicationArguments args) throws Exception {
        // RNF0044: não executa em servidor remoto, nem utiliza operadora financeira real.
        if(!env.getProperty("livraria.carga-chatbot.confirmada",Boolean.class,false)
            || !Arrays.asList(env.getActiveProfiles()).containsAll(List.of("postgres","demonstracao"))
            || !env.getProperty("spring.datasource.url","").matches("jdbc:postgresql://(?:localhost|127\\.0\\.0\\.1):[0-9]+/ecommerce_livros"))
            throw new IllegalStateException("Carga exige confirmação, PostgreSQL local e operadora de demonstração.");
        jdbc.queryForObject("select pg_advisory_xact_lock(?)",(rs,n)->0,1840482424);
        if(jdbc.queryForObject("select count(*) from log_operacao where usuario=? and operacao='CARGA_CHATBOT_V1'",Long.class,ATOR)>0){
            System.out.println("CARGA_CHATBOT já aplicada, sem duplicação.");return;
        }
        var criados=new ArrayList<Livro>();
        try(var in=new ClassPathResource("catalogo-chatbot-real.json").getInputStream()){
            for(var item:json.readTree(in).path("livros")){
                String isbn=item.path("isbn").asText();
                if(livros.findAll().stream().anyMatch(l->isbn.equals(l.getIsbn())))
                    throw new IllegalStateException("ISBN já existente sem marcador: "+isbn);
                var f=new LivroForm();f.setTitulo(item.path("titulo").asText());f.setAutor(item.path("autor").asText());
                f.setCategorias(item.path("categoria").asText());f.setIsbn(isbn);f.setCodigoBarras(isbn);
                f.setEditora(item.path("editora").asText());f.setEdicao(item.path("edicao").asText());
                f.setAno(item.path("ano").asInt());f.setPaginas(item.path("paginas").asInt());f.setSinopse(item.path("sinopse").asText());
                // Medidas logísticas acadêmicas: não são anunciadas como ficha técnica verificada da edição.
                f.setAltura(new BigDecimal("23"));f.setLargura(new BigDecimal("16"));f.setProfundidade(new BigDecimal("2"));f.setPeso(new BigDecimal("0.5"));f.setGrupo("Padrao");
                Livro livro=compras.cadastrarLivro(f,ATOR);
                // RN0051: respeita maior custo + margem; o custo é derivado para reproduzir o preço real consultado.
                BigDecimal preco=new BigDecimal(item.path("preco").asText());
                BigDecimal custo=preco.divide(BigDecimal.ONE.add(livro.getGrupo().getMargem().movePointLeft(2)),2,RoundingMode.HALF_UP);
                var entrada=new EntradaForm();entrada.setLivroId(livro.getId());entrada.setQuantidade(15);entrada.setCusto(custo);
                entrada.setFornecedor("Distribuidora HF");entrada.setDataEntrada(LocalDate.now());compras.entrada(entrada,ATOR);
                if(livro.getPreco().compareTo(preco)!=0)throw new IllegalStateException("Preço calculado difere da referência: "+isbn);
                registrar("FONTE_LIVRO_REAL",isbn,item.path("url").asText()+"; consulta=2026-11-24; preco="+preco+"; custo/estoque/medidas acadêmicos");
                criados.add(livro);
            }
        }
        // RNF0044: vendas sintéticas passam pelo caso de uso real de venda, aprovação, despacho e entrega.
        // Mantém os históricos anteriores e acrescenta interesses distintos aos clientes já usados na apresentação.
        // RNF0044: contas próprias de apresentação, sem trocar senhas dos clientes anteriores.
        venda(clienteDemo("Ana Tecnologia","ana.chatbot@livraria.example"),criados.get(0));
        venda(clienteDemo("Bruno Literatura","bruno.chatbot@livraria.example"),criados.get(2));
        registrar("CARGA_CHATBOT_V1","catalogo","5 livros reais; 5 entradas de estoque; 2 compras acadêmicas ENTREGUE; nenhum feedback fabricado");
        System.out.println("CARGA_CHATBOT concluída: cinco livros reais e duas vendas acadêmicas entregues.");
    }
    private Long clienteDemo(String nome,String email){
        if(clientes.findAll().stream().anyMatch(c->email.equals(c.getEmail())))throw new IllegalStateException("E-mail reservado já existe sem marcador.");
        var f=new ClienteForm();f.setNome(nome);f.setGenero(nome.startsWith("Ana")?"Feminino":"Masculino");f.setEmail(email);
        // Credencial exclusivamente sintética da apresentação; cadastro persiste somente seu hash.
        f.setSenha("Chatbot@2026");f.setConfirmacaoSenha(f.getSenha());f.setCpf(cpfLivre());
        f.setDataNascimento(LocalDate.of(1995,1,1));f.setTipoTelefone("Celular");f.setDdd("11");f.setTelefone("999998888");
        var e=new EnderecoForm();e.setApelido("Casa demonstração");e.setTipoResidencia("Casa");e.setTipoLogradouro("Rua");
        e.setLogradouro("Endereço Acadêmico");e.setNumero("100");e.setBairro("Centro");e.setCep("08700000");
        e.setCidade("Mogi das Cruzes");e.setEstado("SP");e.setPais("Brasil");f.setEndereco(e);
        var erros=new org.springframework.validation.BeanPropertyBindingResult(f,"cliente");cadastro.validar(f,null,erros);
        if(erros.hasErrors())throw new IllegalStateException("Cadastro acadêmico inválido: "+erros.getAllErrors());
        return cadastro.cadastrar(f,ATOR).getId();
    }
    private String cpfLivre(){
        for(int base=100002001;base<100003000;base++){
            String cpf=Integer.toString(base);
            for(int n=9;n<=10;n++){int soma=0;for(int i=0;i<n;i++)soma+=(cpf.charAt(i)-'0')*(n+1-i);int d=(soma*10)%11;cpf+=d==10?0:d;}
            if(!clientes.existsByCpfAndIdNot(cpf,-1L))return cpf;
        }
        throw new IllegalStateException("Não foi possível gerar CPF sintético livre.");
    }
    private void venda(Long clienteId,Livro livro){
        var cliente=clientes.findById(clienteId).orElseThrow();
        if(!cliente.isAtivo())throw new IllegalStateException("Cliente de demonstração inativo.");
        var c=compras.abrir(clienteId,ATOR);compras.item(c.getId(),livro.getId(),1,true,ATOR);
        var e=enderecos.findByClienteIdOrderByIdAsc(clienteId).stream().filter(EnderecoCliente::isEntrega).findFirst().orElseThrow();
        compras.endereco(c.getId(),e.getId(),null,false,ATOR);
        var cartao=new CartaoForm();cartao.setNomeImpresso("CLIENTE DEMONSTRACAO");cartao.setBandeira("Visa");
        cartao.setNumero("4111111111111111");cartao.setCodigoSeguranca("123");
        compras.cartao(c.getId(),null,cartao,false,compras.total(c),ATOR);
        var pedido=compras.finalizar(c.getId(),ATOR);pagamentos.validar(pedido.getId(),ATOR);
        entregas.despachar(pedido.getId(),ATOR);entregas.confirmarEntrega(pedido.getId(),ATOR);
        if(!"ENTREGUE".equals(pedido.getStatus()))throw new IllegalStateException("Venda não entregue.");
    }
    private void registrar(String op,String referencia,String depois){
        var log=new LogOperacao();log.setUsuario(ATOR);log.setOperacao(op);log.setReferencia(referencia);
        log.setDataHora(LocalDateTime.now());log.setAntes("");log.setDepois(depois);logs.save(log);
    }
}
