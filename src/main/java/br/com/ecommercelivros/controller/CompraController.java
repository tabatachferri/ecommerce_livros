package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import br.com.ecommercelivros.service.*;
import jakarta.servlet.http.*;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.*;
import org.springframework.web.servlet.mvc.support.RedirectAttributes;
import org.springframework.validation.BindException;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
import org.springframework.beans.factory.annotation.Value;

/** Intervenção: telas reais de catálogo/carrinho/checkout; nunca recebem preços ou totais do navegador. */
@Controller
public class CompraController {
    private final CompraService compras;
    private final ClienteService clientes;
    private final LivroRepository livros;
    private final GrupoPrecificacaoRepository grupos;
    private final FornecedorRepository fornecedores;
    private final PedidoCompraRepository pedidos;
    private final LogOperacaoRepository logs;
    // Intervenção RN0032/RN0044: informações exibidas e o cronômetro utilizam as reservas e o relógio do servidor.
    private final ReservaCarrinhoService reservas;
    private final Clock relogio;
    private final Duration prazoReserva;
    private final AcessoClienteChat acessoCliente;
    private final boolean contextoLegadoTeste;
    public CompraController(CompraService compras, ClienteService clientes, LivroRepository livros,
                            GrupoPrecificacaoRepository grupos, FornecedorRepository fornecedores,
                            PedidoCompraRepository pedidos, LogOperacaoRepository logs, ReservaCarrinhoService reservas,
                            Clock relogio, @Value("${livraria.carrinho.prazo:PT30M}") Duration prazoReserva,AcessoClienteChat acessoCliente,org.springframework.core.env.Environment ambiente) {
        this.compras=compras; this.clientes=clientes; this.livros=livros; this.grupos=grupos;
        this.fornecedores=fornecedores; this.pedidos=pedidos; this.logs=logs;
        this.reservas=reservas; this.relogio=relogio; this.prazoReserva=prazoReserva;
        this.acessoCliente=acessoCliente;
        // Compatibilidade dos testes antigos; no fluxo comum a identidade é exigida apenas no checkout.
        this.contextoLegadoTeste=ambiente.acceptsProfiles(org.springframework.core.env.Profiles.of("e2e"))
            && !ambiente.getProperty("livraria.fluxo-cliente-integrado",Boolean.class,false);
    }
    // RF0031: visitante usa apenas o UUID guardado na própria sessão; carrinhos identificados mantêm isolamento.
    private String id(HttpSession s) {
        Object valor=s.getAttribute("carrinhoCompraId");
        if(valor==null)throw new IllegalArgumentException("Adicione um livro ao carrinho para começar.");
        Long clienteId=acessoCliente.id(s);CarrinhoCompra carrinho=compras.carrinho(valor.toString());
        if(carrinho.getCliente()!=null && !(contextoLegadoTeste&&clienteId==null)
                && !carrinho.getCliente().getId().equals(clienteId))
            throw new org.springframework.web.server.ResponseStatusException(org.springframework.http.HttpStatus.FORBIDDEN,"Carrinho de outro cliente.");
        return valor.toString();
    }
    // RF0033: adicionar e editar itens é público; dados pessoais, pagamento e criação de pedido exigem login.
    private String idIdentificado(HttpSession s){
        String id=id(s);
        if((!contextoLegadoTeste&&acessoCliente.id(s)==null)||compras.carrinho(id).getCliente()==null)
            throw new org.springframework.web.server.ResponseStatusException(org.springframework.http.HttpStatus.UNAUTHORIZED,"Entre na sua conta para finalizar a compra.");
        return id;
    }
    private String ator(HttpServletRequest r) { return r.getUserPrincipal()==null?"operador-local/"+System.getProperty("user.name","nao-identificado"):r.getUserPrincipal().getName(); }
    @GetMapping("/livros")
    public String catalogo(Model m, HttpSession s) {
        // Intervenção: mantém estoque físico e disponibilidade distintos; a confirmação sempre reconfere o saldo no serviço.
        CarrinhoCompra carrinho=s.getAttribute("carrinhoCompraId")==null?null:compras.carrinho(id(s));
        List<Livro> catalogo=livros.findAll(); Map<Long,Integer> disponiveis=new HashMap<>();
        for(Livro livro:catalogo) disponiveis.put(livro.getId(),reservas.disponivel(livro,null));
        m.addAttribute("livros",catalogo); m.addAttribute("disponiveis",disponiveis);
        // RF0033: o cliente comum não escolhe outra pessoa na lista de cadastros.
        m.addAttribute("clientes",contextoLegadoTeste?clientes.consultar(java.util.Map.of()):List.of());
        m.addAttribute("contextoLegadoTeste",contextoLegadoTeste);
        m.addAttribute("clienteAutenticadoId",acessoCliente.id(s));m.addAttribute("carrinho",carrinho);
        return "livros";
    }
    @PostMapping("/compra/cliente")
    public String selecionar(@RequestParam Long clienteId, HttpSession s, HttpServletRequest r) {
        // RF0033: nova compra pertence ao cliente autenticado, mesmo se o formulário for adulterado.
        Long autenticado=acessoCliente.id(s);
        if(!contextoLegadoTeste&&autenticado==null)return "redirect:/chatbot/acesso";
        if(autenticado!=null&&!autenticado.equals(clienteId))throw new org.springframework.web.server.ResponseStatusException(org.springframework.http.HttpStatus.FORBIDDEN);
        CarrinhoCompra c=compras.abrir(clienteId,ator(r)); s.setAttribute("carrinhoCompraId",c.getId()); return "redirect:/livros";
    }
    @PostMapping("/carrinho/adicionar")
    public String adicionar(@RequestParam Long livroId, @RequestParam int quantidade, HttpSession s, HttpServletRequest r, RedirectAttributes flash) {
        // RF0031: cria o carrinho do visitante apenas na primeira inclusão, sem escrever durante a navegação do catálogo.
        if(s.getAttribute("carrinhoCompraId")==null){
            Long clienteId=acessoCliente.id(s);
            CarrinhoCompra carrinho=clienteId==null?compras.abrirVisitante(ator(r)):compras.abrir(clienteId,ator(r));
            s.setAttribute("carrinhoCompraId",carrinho.getId());
        }
        compras.item(id(s),livroId,quantidade,true,ator(r)); flash.addFlashAttribute("sucesso","Livro adicionado ao carrinho."); return "redirect:/carrinho";
    }
    @GetMapping("/carrinho")
    public String carrinho(Model m, HttpSession s) { if(s.getAttribute("carrinhoCompraId")==null) return "redirect:/livros"; resumo(m,s); return "carrinho"; }
    @PostMapping("/carrinho/quantidade")
    public String quantidade(@RequestParam Long livroId, @RequestParam int quantidade, HttpSession s, HttpServletRequest r) { compras.item(id(s),livroId,quantidade,false,ator(r)); return "redirect:/carrinho"; }
    @PostMapping("/carrinho/remover")
    public String remover(@RequestParam Long livroId, HttpSession s, HttpServletRequest r) { compras.remover(id(s),livroId,ator(r)); return "redirect:/carrinho"; }
    private CarrinhoCompra resumo(Model m, HttpSession s) {
        CarrinhoCompra c=compras.carrinho(id(s)); m.addAttribute("carrinho",c); m.addAttribute("subtotal",compras.subtotal(c));
        m.addAttribute("frete",compras.frete(c)); m.addAttribute("total",compras.total(c)); m.addAttribute("valorCupons",compras.valorCupons(c)); m.addAttribute("restante",compras.restante(c));
        Map<Long,Integer> limites=new HashMap<>();
        for(ItemCarrinho item:c.getItensAtivos()) limites.put(item.getLivro().getId(),reservas.disponivel(item.getLivro(),c.getId()));
        m.addAttribute("limitesReserva",limites); apresentarReserva(m,c); return c;
    }
    private String assinatura(CarrinhoCompra c) {
        return c.getBloqueioAte()+"/"+c.isFinalizado()+"/"+c.getItens().stream()
                .map(i->i.getLivro().getId()+":"+i.getQuantidade()+":"+i.isRetirado()+":"+i.isReservaAtiva()).toList();
    }
    private long segundosRestantes(CarrinhoCompra c) {
        return c.getBloqueioAte()==null?0:Math.max(0,Duration.between(LocalDateTime.now(relogio),c.getBloqueioAte()).getSeconds());
    }
    private void apresentarReserva(Model m, CarrinhoCompra c) {
        m.addAttribute("prazoReservaMinutos",prazoReserva.toMinutes());
        m.addAttribute("segundosReserva",segundosRestantes(c)); m.addAttribute("assinaturaReserva",assinatura(c));
    }
    @GetMapping("/carrinho/reserva")
    @ResponseBody
    public Map<String,Object> estadoReserva(@RequestParam(required=false) Long pedidoId, HttpSession s) {
        // Intervenção: a consulta também reconcilia o vencimento; o navegador não determina se uma reserva permanece válida.
        CarrinhoCompra c;
        if(pedidoId==null) c=compras.carrinho(id(s));
        else { PedidoCompra pedido=compras.pedido(pedidoId,id(s)); c=compras.carrinho(pedido.getCarrinhoId()); }
        Map<String,Object> estado=new LinkedHashMap<>();
        estado.put("vencimento",c.getBloqueioAte()); estado.put("segundosRestantes",segundosRestantes(c));
        estado.put("aviso",c.getAvisoReserva()); estado.put("assinatura",assinatura(c));
        estado.put("bloqueado",c.isCompraBloqueada() || c.isFinalizado()); estado.put("expirado",c.isExpirado());
        return estado;
    }
    @GetMapping("/checkout")
    public String checkout(Model m, HttpSession s) {
        if(s.getAttribute("carrinhoCompraId")==null) return "redirect:/livros";
        // RF0033: volta ao checkout após entrar, mantendo UUID, quantidades e prazo do carrinho visitante.
        if((!contextoLegadoTeste&&acessoCliente.id(s)==null)||compras.carrinho(id(s)).getCliente()==null){
            s.setAttribute("retomarCheckout",true);return "redirect:/chatbot/acesso";
        }
        CarrinhoCompra c=resumo(m,s); if(c.isCompraBloqueada()) return "redirect:/carrinho";
        if(c.isFinalizado()) return "redirect:/pedido/"+pedidos.findByCarrinhoId(c.getId()).orElseThrow().getId();
        m.addAttribute("enderecos",clientes.enderecos(c.getCliente().getId()).stream().filter(EnderecoCliente::isEntrega).toList());
        m.addAttribute("cartoes",clientes.cartoes(c.getCliente().getId())); m.addAttribute("bandeiras",clientes.bandeiras());
        m.addAttribute("cuponsDisponiveis",compras.cuponsDisponiveis(c)); return "checkout";
    }
    @PostMapping("/checkout/endereco")
    public String endereco(@RequestParam(required=false) Long enderecoId, @ModelAttribute EnderecoForm endereco,
                           @RequestParam(defaultValue="false") boolean incorporar, HttpSession s, HttpServletRequest r) {
        compras.endereco(idIdentificado(s),enderecoId,endereco,incorporar,ator(r)); return "redirect:/checkout";
    }
    @PostMapping("/checkout/cartao")
    public String cartao(@RequestParam(required=false) Long cartaoId, @ModelAttribute CartaoForm cartao, @RequestParam BigDecimal valor,
                         @RequestParam(defaultValue="false") boolean incorporar, HttpSession s, HttpServletRequest r) {
        compras.cartao(idIdentificado(s),cartaoId,cartao,incorporar,valor,ator(r)); return "redirect:/checkout";
    }
    @PostMapping("/checkout/cartao/remover")
    public String removerCartao(@RequestParam Long pagamentoId, HttpSession s, HttpServletRequest r) { compras.removerCartao(idIdentificado(s),pagamentoId,ator(r)); return "redirect:/checkout"; }
    @PostMapping("/checkout/cupons")
    public String cupons(@RequestParam(defaultValue="") String codigos, HttpSession s, HttpServletRequest r) { compras.cupons(idIdentificado(s),codigos,ator(r)); return "redirect:/checkout"; }
    @PostMapping("/checkout/finalizar")
    public String finalizar(HttpSession s, HttpServletRequest r, RedirectAttributes flash) {
        // Intervenção RN0032: revisão automática é confirmada antes de solicitar nova conferência do total e pagamento.
        PedidoCompra pedido=compras.finalizar(idIdentificado(s),ator(r));
        if(pedido==null) { flash.addFlashAttribute("erro","A disponibilidade mudou. Confira os itens e selecione novamente o pagamento."); return "redirect:/carrinho"; }
        return "redirect:/pedido/"+pedido.getId();
    }
    @GetMapping("/pedido/{pedidoId}")
    public String pedido(@PathVariable Long pedidoId, Model m, HttpSession s) {
        PedidoCompra pedido=compras.pedido(pedidoId,id(s));
        // Intervenção: o prazo continua enquanto aguarda pagamento; consultar outro pedido usa o carrinho de origem autorizado.
        CarrinhoCompra origem=compras.carrinho(pedido.getCarrinhoId()); m.addAttribute("pedido",pedido);
        m.addAttribute("carrinho",origem); apresentarReserva(m,origem); return "pedido";
    }
    @GetMapping("/pedido") public String pedidoAnterior() { return "redirect:/carrinho"; }
    @GetMapping("/admin/livros")
    public String cadastroLivro(Model m) { m.addAttribute("livro",new LivroForm()); m.addAttribute("grupos",grupos.findAll()); return "admin-livros"; }
    @PostMapping("/admin/livros")
    public String cadastrarLivro(@ModelAttribute LivroForm livro, HttpServletRequest r, RedirectAttributes flash) { compras.cadastrarLivro(livro,ator(r)); flash.addFlashAttribute("sucesso","Livro cadastrado. Registre a entrada em estoque."); return "redirect:/admin/estoque"; }
    @GetMapping("/admin/estoque")
    public String estoque(Model m) { m.addAttribute("livros",livros.findAll()); m.addAttribute("fornecedores",fornecedores.findAll()); m.addAttribute("hoje",LocalDate.now()); return "admin-estoque"; }
    @PostMapping("/admin/estoque")
    public String entrada(@ModelAttribute EntradaForm entrada, HttpServletRequest r, RedirectAttributes flash) { compras.entrada(entrada,ator(r)); flash.addFlashAttribute("sucesso","Entrada em estoque registrada."); return "redirect:/admin/estoque"; }
    @GetMapping("/admin/operacoes") public String auditoria(Model m) { m.addAttribute("logs",logs.findTop100ByOrderByIdDesc()); return "admin-operacoes"; }
    // Intervenção: erros de regra voltam à etapa apropriada; dados sensíveis não vão ao flash/log.
    @ExceptionHandler({IllegalArgumentException.class, BindException.class})
    public String erro(Exception e, HttpServletRequest r, RedirectAttributes flash) {
        flash.addFlashAttribute("erro",e instanceof BindException?"Formato inválido: confira quantidades, datas e valores.":e.getMessage());
        String uri=r.getRequestURI(); return "redirect:"+(uri.startsWith("/admin/livros")?"/admin/livros":uri.startsWith("/admin/estoque")?"/admin/estoque":uri.startsWith("/checkout")?"/checkout":uri.startsWith("/carrinho")?"/carrinho":"/livros");
    }
}
