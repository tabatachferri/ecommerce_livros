package br.com.ecommercelivros.service;

import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import java.math.BigDecimal;
import java.time.*;
import java.util.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import tools.jackson.databind.json.JsonMapper;

// Intervenção RNF0044 (IA): persistência e preparação dos dados reais, separadas do tempo de geração da IA.
@Service
@Transactional(readOnly=true)
public class ChatbotDadosService {
    private final ClienteRepository clientes;
    private final LivroRepository livros;
    private final PedidoCompraRepository pedidos;
    private final PreferenciaLeituraRepository preferencias;
    private final MensagemChatRepository mensagens;
    private final FeedbackChatRepository feedbacks;
    private final LogOperacaoRepository logs;
    private final JsonMapper json;
    private final Clock relogio;

    public ChatbotDadosService(ClienteRepository clientes,LivroRepository livros,PedidoCompraRepository pedidos,
            PreferenciaLeituraRepository preferencias,MensagemChatRepository mensagens,FeedbackChatRepository feedbacks,
            LogOperacaoRepository logs,JsonMapper json,Clock relogio) {
        this.clientes=clientes;this.livros=livros;this.pedidos=pedidos;this.preferencias=preferencias;
        this.mensagens=mensagens;this.feedbacks=feedbacks;this.logs=logs;this.json=json;this.relogio=relogio;
    }

    public record LivroContexto(Long id,String titulo,String autor,List<String> categorias,String sinopse,BigDecimal preco,int estoqueFisico) { }
    public record CompraAnterior(Long pedidoId,Long livroId,String titulo,List<String> categorias,int quantidade) { }
    public record ContextoIA(String cliente,List<String> preferencias,String interesses,List<LivroContexto> catalogo,List<CompraAnterior> comprasEntregues) { }
    public record Interacao(Long id,String pergunta,String resposta,String modelo,Boolean util,String correcao) { }
    public record Pagina(String nome,Set<String> preferencias,String interesses,List<String> categorias,
                         List<CompraAnterior> compras,List<Interacao> interacoes) { }
    public record Preparacao(String contexto,List<GeradorRespostaChat.Turno> historico) { }

    private Cliente clienteAtivo(Long id) {
        var cliente=clientes.findById(id).orElseThrow(()->new IllegalArgumentException("Cliente não encontrado."));
        if(!cliente.isAtivo()) throw new IllegalArgumentException("Selecione um cliente ativo no catálogo.");
        return cliente;
    }

    public List<String> categorias() {
        return livros.findAll().stream().filter(Livro::isAtivo).flatMap(l->l.getCategorias().stream()).distinct().sorted().toList();
    }

    // Intervenção: usar somente ENTREGUE é o critério documentado desta implementação para compras concluídas;
    // não é uma nova regra atribuída ao DRS, e pedidos pendentes não são tratados como livros já comprados.
    private List<CompraAnterior> comprasEntregues(Long clienteId) {
        var resultado=new ArrayList<CompraAnterior>();
        for(var pedido:pedidos.findByClienteIdOrderByIdDesc(clienteId)) {
            if(!"ENTREGUE".equals(pedido.getStatus())) continue;
            for(var item:pedido.getItens()) resultado.add(new CompraAnterior(pedido.getId(),item.getLivroId(),item.getTitulo(),
                    item.getCategorias().stream().sorted().toList(),item.getQuantidade()));
        }
        return resultado;
    }

    public Pagina pagina(Long clienteId) {
        var cliente=clienteAtivo(clienteId);
        var preferencia=preferencias.findById(clienteId).orElse(null);
        var avaliacoes=new HashMap<Long,FeedbackChat>();
        for(var feedback:feedbacks.findByMensagem_Cliente_Id(clienteId)) avaliacoes.put(feedback.getMensagemId(),feedback);
        var interacoes=new ArrayList<Interacao>();
        var recentes=new ArrayList<>(mensagens.findTop20ByClienteIdOrderByIdDesc(clienteId));
        Collections.reverse(recentes);
        for(var mensagem:recentes) {
            var feedback=avaliacoes.get(mensagem.getId());
            interacoes.add(new Interacao(mensagem.getId(),mensagem.getPergunta(),mensagem.getResposta(),mensagem.getModelo(),
                feedback==null?null:feedback.isUtil(),feedback==null?"":feedback.getCorrecao()));
        }
        return new Pagina(cliente.getNome(),preferencia==null?Set.of():Set.copyOf(preferencia.getCategorias()),
            preferencia==null?"":preferencia.getInteresses(),categorias(),comprasEntregues(clienteId),interacoes);
    }

    // Chat público: somente catálogo; nenhum cadastro, pedido ou preferência de terceiros é consultado.
    public String contextoVisitante() {
        var catalogo=livros.findAll().stream().filter(Livro::isAtivo)
            .map(l->new LivroContexto(l.getId(),l.getTitulo(),l.getAutor(),List.copyOf(l.getCategorias()),l.getSinopse(),l.getPreco(),l.getEstoque())).toList();
        return json.writeValueAsString(new ContextoIA("visitante",List.of(),"",catalogo,List.of()));
    }

    public Preparacao preparar(Long clienteId) {
        clienteAtivo(clienteId);
        var preferencia=preferencias.findById(clienteId).orElse(null);
        var catalogo=new ArrayList<LivroContexto>();
        for(var livro:livros.findAll()) if(livro.isAtivo()) catalogo.add(new LivroContexto(livro.getId(),livro.getTitulo(),
            livro.getAutor(),List.copyOf(livro.getCategorias()),livro.getSinopse(),livro.getPreco(),livro.getEstoque()));
        // Intervenção: o contexto do modelo não contém nome, CPF, e-mail, senha, endereço ou cartão do cadastro.
        var contexto=new ContextoIA("cliente-"+clienteId,preferencia==null?List.of():preferencia.getCategorias().stream().sorted().toList(),
            preferencia==null?"":preferencia.getInteresses(),catalogo,comprasEntregues(clienteId));
        // RNF0044: conserva o registro para treinamento/auditoria, mas não repete como contexto respostas rejeitadas.
        var rejeitadas=new HashSet<Long>();
        for(var feedback:feedbacks.findByMensagem_Cliente_Id(clienteId)) if(!feedback.isUtil()) rejeitadas.add(feedback.getMensagemId());
        var ultimas=new ArrayList<>(mensagens.findTop20ByClienteIdOrderByIdDesc(clienteId).stream()
                .filter(m->!rejeitadas.contains(m.getId())).limit(3).toList());
        Collections.reverse(ultimas);
        return new Preparacao(json.writeValueAsString(contexto),ultimas.stream()
            .map(m->new GeradorRespostaChat.Turno(m.getPergunta(),m.getResposta())).toList());
    }

    @Transactional
    public void salvarPreferencias(Long clienteId,List<String> categorias,String interesses) {
        var cliente=clientes.buscarParaEscrita(clienteId).orElseThrow(()->new IllegalArgumentException("Cliente não encontrado."));
        if(!cliente.isAtivo()) throw new IllegalArgumentException("Selecione um cliente ativo.");
        var selecionadas=new TreeSet<>(categorias==null?List.of():categorias);
        if(!new HashSet<>(categorias()).containsAll(selecionadas)) throw new IllegalArgumentException("Selecione categorias cadastradas no catálogo.");
        String texto=interesses==null?"":interesses.trim();
        if(texto.length()>1000) throw new IllegalArgumentException("Descreva seus interesses em até 1.000 caracteres.");
        var preferencia=preferencias.findById(clienteId).orElseGet(PreferenciaLeitura::new);
        preferencia.setCliente(cliente);preferencia.setCategorias(selecionadas);preferencia.setInteresses(texto);
        preferencias.save(preferencia);
        log(clienteId,"SALVAR_PREFERENCIAS_CHAT",clienteId.toString(),"categorias="+selecionadas+"; caracteresInteresses="+texto.length());
    }

    @Transactional
    public MensagemChat registrar(Long clienteId,String pergunta,String contexto,GeradorRespostaChat.Resposta resposta) {
        var cliente=clienteAtivo(clienteId);
        if(resposta==null || resposta.texto()==null || resposta.texto().isBlank() || resposta.modelo()==null || resposta.modelo().isBlank())
            throw new IllegalStateException("A IA não apresentou uma resposta válida.");
        if(resposta.texto().length()>12000) throw new IllegalStateException("A resposta da IA excedeu o tamanho suportado.");
        var mensagem=new MensagemChat();mensagem.setCliente(cliente);mensagem.setPergunta(pergunta);
        mensagem.setContexto(contexto);mensagem.setResposta(resposta.texto());mensagem.setModelo(resposta.modelo());
        mensagem.setDataHora(LocalDateTime.now(relogio));mensagens.saveAndFlush(mensagem);
        log(clienteId,"REGISTRAR_RESPOSTA_CHAT",mensagem.getId().toString(),"modelo="+resposta.modelo());
        return mensagem;
    }

    @Transactional
    public void avaliar(Long clienteId,Long mensagemId,boolean util,String correcao) {
        // Intervenção: serializa avaliações do cliente, evitando duplicar a primeira avaliação concorrente de uma resposta.
        var cliente=clientes.buscarParaEscrita(clienteId).orElseThrow(()->new IllegalArgumentException("Cliente não encontrado."));
        if(!cliente.isAtivo()) throw new IllegalArgumentException("Selecione um cliente ativo.");
        var mensagem=mensagens.findByIdAndClienteId(mensagemId,clienteId)
            .orElseThrow(()->new IllegalArgumentException("A resposta não pertence ao cliente selecionado."));
        String texto=correcao==null?"":correcao.trim();
        if(texto.length()>2000) throw new IllegalArgumentException("Descreva a correção em até 2.000 caracteres.");
        var feedback=feedbacks.findById(mensagemId).orElseGet(FeedbackChat::new);
        feedback.setMensagem(mensagem);feedback.setUtil(util);feedback.setCorrecao(texto);feedback.setDataHora(LocalDateTime.now(relogio));
        feedbacks.save(feedback);
        log(clienteId,"AVALIAR_RESPOSTA_CHAT",mensagemId.toString(),"util="+util+"; caracteresCorrecao="+texto.length());
    }

    // Intervenção RNF0012: escritas são auditadas na mesma transação, sem copiar perguntas ou respostas pessoais para o log.
    private void log(Long clienteId,String operacao,String referencia,String depois) {
        var log=new LogOperacao();log.setUsuario("cliente-contexto-"+clienteId);log.setOperacao(operacao);
        log.setReferencia(referencia);log.setDataHora(LocalDateTime.now(relogio));log.setAntes("Registro do chatbot");log.setDepois(depois);
        logs.save(log);
    }
}
