package br.com.ecommercelivros.config;
import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import org.springframework.stereotype.Component;
import org.springframework.context.annotation.Profile;
import org.springframework.boot.ApplicationRunner;
import org.springframework.boot.ApplicationArguments;
import org.springframework.core.env.Environment;
import org.springframework.transaction.annotation.Transactional;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;

/** Intervenção RF0055: massa histórica reproduzível, preparada pelos serviços do caso de uso de venda.
 * Somente a data histórica é ajustada na fixture; não há endpoint para fabricar resultados ou mudar status. */
@Component @Profile("grafico-e2e")
@org.springframework.core.annotation.Order(10)
public class DadosGraficoE2e implements ApplicationRunner {
    private final CompraService compras; private final PagamentoService pagamentos; private final EntregaService entregas;
    private final ClienteRepository clientes; private final EnderecoClienteRepository enderecos; private final GrupoPrecificacaoRepository grupos;
    private final FornecedorRepository fornecedores; private final PedidoCompraRepository pedidos; private final TransacaoClienteRepository transacoes;
    public DadosGraficoE2e(CompraService compras,PagamentoService pagamentos,EntregaService entregas,ClienteRepository clientes,
        EnderecoClienteRepository enderecos,GrupoPrecificacaoRepository grupos,FornecedorRepository fornecedores,PedidoCompraRepository pedidos,
        TransacaoClienteRepository transacoes,Environment env) {
        String url=env.getProperty("spring.datasource.url","");
        if(!url.matches("jdbc:postgresql://(?:localhost|127\\.0\\.0\\.1):[0-9]+/livraria_grafico_e2e"))
            throw new IllegalStateException("A massa gráfica exige PostgreSQL local exclusivo livraria_grafico_e2e.");
        this.compras=compras;this.pagamentos=pagamentos;this.entregas=entregas;this.clientes=clientes;this.enderecos=enderecos;
        this.grupos=grupos;this.fornecedores=fornecedores;this.pedidos=pedidos;this.transacoes=transacoes;
    }
    @Override @Transactional public void run(ApplicationArguments args) {
        // Intervenção: a base é reutilizável; a carga não duplica pedidos na reinicialização.
        if(pedidos.count()>0) return;
        Cliente c=clientes.findAll().stream().filter(x->x.getEmail().equals("historico@exemplo.com")).findFirst().orElseThrow();
        Livro a=livro("Literatura", "10.00", "GRAF-LIT"), b=livro("Tecnologia","15.00","GRAF-TEC"), h=livro("História","20.00","GRAF-HIS");
        venda(c,a,2,"ENTREGUE","2026-01-05T10:00:00");
        venda(c,a,1,"ENTREGUE","2026-01-31T23:59:59");
        venda(c,b,2,"ENTREGUE","2026-01-20T10:00:00");
        venda(c,a,4,"ENTREGUE","2026-02-10T10:00:00");
        venda(c,b,3,"ENTREGUE","2026-03-01T00:00:00");
        venda(c,h,2,"ENTREGUE","2026-03-15T10:00:00");
        venda(c,a,3,"EM PROCESSAMENTO","2026-02-15T10:00:00");
        venda(c,b,1,"REPROVADA","2026-02-16T10:00:00");
        venda(c,a,2,"APROVADA","2026-03-10T10:00:00");
        venda(c,a,1,"EM TRANSPORTE","2026-03-12T10:00:00");
        venda(c,a,9,"ENTREGUE","2025-12-31T23:59:59");
        venda(c,a,8,"ENTREGUE","2026-04-01T00:00:00");
    }
    private Livro livro(String categoria,String custo,String isbn) {
        LivroForm f=new LivroForm(); f.setTitulo("Gráfico "+categoria);f.setAutor("Autor teste");f.setCategorias(categoria);
        f.setAno(2026);f.setEditora("HF");f.setEdicao("1");f.setIsbn(isbn);f.setCodigoBarras(isbn);f.setPaginas(100);f.setSinopse("Massa histórica de teste");
        f.setAltura(BigDecimal.TEN);f.setLargura(BigDecimal.TEN);f.setProfundidade(BigDecimal.ONE);f.setPeso(new BigDecimal("0.5"));
        f.setGrupo(grupos.findAll().stream().filter(g->g.getNome().equals("Padrao")).findFirst().orElseThrow().getNome());
        Livro l=compras.cadastrarLivro(f,"fixture-grafico");
        EntradaForm e=new EntradaForm();e.setLivroId(l.getId());e.setQuantidade(100);e.setCusto(new BigDecimal(custo));e.setFornecedor(fornecedores.findAll().getFirst().getNome());e.setDataEntrada(LocalDate.of(2025,1,1));compras.entrada(e,"fixture-grafico");return l;
    }
    private void venda(Cliente c,Livro livro,int quantidade,String estado,String data) {
        CarrinhoCompra carrinho=compras.abrir(c.getId(),"fixture-grafico");String id=carrinho.getId();
        compras.item(id,livro.getId(),quantidade,true,"fixture-grafico");
        compras.endereco(id,enderecos.findByClienteIdOrderByIdAsc(c.getId()).getFirst().getId(),null,false,"fixture-grafico");
        CartaoForm cartao=new CartaoForm();cartao.setNumero(estado.equals("REPROVADA")?"4000000000000002":"4111111111111111");
        cartao.setNomeImpresso("Cliente gráfico");cartao.setBandeira("Visa");cartao.setCodigoSeguranca("123");
        compras.cartao(id,null,cartao,false,compras.total(carrinho),"fixture-grafico");
        PedidoCompra p=compras.finalizar(id,"fixture-grafico");
        if(!estado.equals("EM PROCESSAMENTO")) pagamentos.validar(p.getId(),"fixture-grafico");
        if(estado.equals("EM TRANSPORTE")||estado.equals("ENTREGUE")) entregas.despachar(p.getId(),"fixture-grafico");
        if(estado.equals("ENTREGUE")) entregas.confirmarEntrega(p.getId(),"fixture-grafico");
        if(!p.getStatus().equals(estado)) throw new IllegalStateException("Fixture não alcançou "+estado+": "+p.getStatus());
        p.setDataHora(LocalDateTime.parse(data));
        // Intervenção: histórico do cliente conserva a mesma data de referência do pedido histórico.
        transacoes.findByPedidoId(p.getId()).ifPresent(t->t.setDataHora(p.getDataHora()));
    }
}
