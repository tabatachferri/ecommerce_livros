package br.com.ecommercelivros.service;

import br.com.ecommercelivros.form.*;
import br.com.ecommercelivros.model.*;
import br.com.ecommercelivros.repository.*;
import org.springframework.stereotype.Service;
import org.springframework.transaction.annotation.Transactional;
import org.springframework.validation.BindingResult;
import org.springframework.web.server.ResponseStatusException;
import org.springframework.http.HttpStatus;
import jakarta.persistence.criteria.Predicate;
import java.time.LocalDateTime;
import java.util.*;

/** Intervenção: regras do CRUD separadas das rotas e telas; escritas e auditoria são atômicas. */
@Service
@Transactional
public class ClienteService {
    private final ClienteRepository clientes;
    private final EnderecoClienteRepository enderecos;
    private final CartaoClienteRepository cartoes;
    private final LogClienteRepository logs;
    private final TransacaoClienteRepository transacoes;
    private final ProtecaoDados protecao;
    private final BandeiraCartaoRepository bandeiras;
    // Cadastro: validação condicional dos endereços adicionais também ocorre no servidor.
    private final jakarta.validation.Validator validador;
    public static final List<String> PESSOA = List.of("nome", "cpf", "email", "genero", "dataNascimento", "tipoTelefone", "ddd", "telefone");
    public static final List<String> ENDERECO = List.of("apelido", "tipoResidencia", "tipoLogradouro", "logradouro", "numero", "bairro", "cep", "cidade", "estado", "pais", "observacoes");

    public ClienteService(ClienteRepository clientes, EnderecoClienteRepository enderecos, CartaoClienteRepository cartoes,
                          LogClienteRepository logs, TransacaoClienteRepository transacoes, ProtecaoDados protecao,
                          BandeiraCartaoRepository bandeiras, jakarta.validation.Validator validador) {
        this.clientes = clientes; this.enderecos = enderecos; this.cartoes = cartoes;
        this.logs = logs; this.transacoes = transacoes; this.protecao = protecao;
        this.bandeiras = bandeiras; this.validador=validador;
    }

    @Transactional(readOnly = true)
    public Cliente buscar(Long id) {
        return clientes.findById(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Cliente não encontrado."));
    }

    // Intervenção: bloqueio mantido até o commit da operação de escrita e de sua auditoria.
    private Cliente paraEscrita(Long id) {
        return clientes.buscarParaEscrita(id).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND, "Cliente não encontrado."));
    }

    @Transactional(readOnly = true)
    public List<String> bandeiras() { return bandeiras.findAll(org.springframework.data.domain.Sort.by("nome")).stream().map(BandeiraCartao::getNome).toList(); }

    /** RF0024: filtros isolados/combinados executados no banco, com caracteres especiais escapados. */
    @Transactional(readOnly = true)
    public List<Cliente> consultar(Map<String, String> filtros) {
        return clientes.findAll((root, query, cb) -> {
            List<Predicate> predicates = new ArrayList<>();
            for (String campo : PESSOA) {
                String valor = filtros.getOrDefault(campo, "").trim();
                if (!valor.isEmpty()) {
                    if (campo.equals("dataNascimento")) {
                        try { predicates.add(cb.equal(root.get(campo), java.time.LocalDate.parse(valor))); }
                        catch (java.time.format.DateTimeParseException ex) { predicates.add(cb.disjunction()); }
                    } else predicates.add(cb.like(cb.lower(root.get(campo)), "%" + escapar(campo.equals("cpf") ? digitos(valor) : valor.toLowerCase(Locale.ROOT)) + "%", '\\'));
                }
            }
            String codigo = filtros.getOrDefault("id", "").trim();
            if (!codigo.isEmpty()) {
                try { predicates.add(cb.equal(root.get("id"), Long.valueOf(codigo))); }
                catch (NumberFormatException ex) { predicates.add(cb.disjunction()); }
            }
            if (List.of("true", "false").contains(filtros.getOrDefault("ativo", ""))) predicates.add(cb.equal(root.get("ativo"), Boolean.valueOf(filtros.get("ativo"))));
            // Intervenção: filtros combinados de endereço correspondem ao mesmo endereço.
            if (ENDERECO.stream().anyMatch(c -> !filtros.getOrDefault(c, "").isBlank())) {
                var join = root.join("enderecos");
                for (String campo : ENDERECO) {
                    String valor = filtros.getOrDefault(campo, "").trim();
                    if (!valor.isEmpty()) predicates.add(cb.like(cb.lower(join.get(campo)), "%" + escapar(valor.toLowerCase(Locale.ROOT)) + "%", '\\'));
                }
                query.distinct(true);
            }
            query.orderBy(cb.asc(root.get("nome")), cb.asc(root.get("id")));
            return cb.and(predicates.toArray(Predicate[]::new));
        });
    }

    private String escapar(String v) { return v.replace("\\", "\\\\").replace("%", "\\%").replace("_", "\\_"); }
    private String digitos(String v) { return v == null ? "" : v.replaceAll("\\D", ""); }

    /** RN0026/RNF0031–0032: valida no servidor e normaliza CPF/e-mail antes da persistência. */
    public void validar(ClienteForm f, Long id, BindingResult errors) {
        f.setCpf(digitos(f.getCpf())); f.setEmail(f.getEmail() == null ? "" : f.getEmail().trim().toLowerCase(Locale.ROOT));
        if (!cpfValido(f.getCpf())) errors.rejectValue("cpf", "cpf", "CPF inválido: confira os dígitos verificadores.");
        Long referencia = id == null ? -1L : id;
        if (clientes.existsByCpfAndIdNot(f.getCpf(), referencia)) errors.rejectValue("cpf", "duplicado", "CPF já cadastrado.");
        if (clientes.existsByEmailAndIdNot(f.getEmail(), referencia)) errors.rejectValue("email", "duplicado", "E-mail já cadastrado.");
        if (id == null) {
            validarSenha(f.getSenha(), f.getConfirmacaoSenha(), errors);
            if (f.getEndereco() == null) { errors.reject("endereco", "Cadastre o endereço obrigatório."); return; }
            // Endereço inicial atende às finalidades não substituídas; adicionais vazios e desmarcados são ignorados.
            validarAdicional(f.isUsarOutraCobranca(),f.getEnderecoCobranca(),"enderecoCobranca",errors);
            validarAdicional(f.isUsarOutraEntrega(),f.getEnderecoEntrega(),"enderecoEntrega",errors);
            if (!f.getEndereco().isResidencial()) errors.rejectValue("endereco.residencial", "obrigatorio", "Cadastre endereço residencial (RN0026).");
            if (!f.isUsarOutraCobranca() && !f.getEndereco().isCobranca()) errors.rejectValue("endereco.cobranca", "obrigatorio", "Cadastre ao menos um endereço de cobrança (RN0021).");
            if (!f.isUsarOutraEntrega() && !f.getEndereco().isEntrega()) errors.rejectValue("endereco.entrega", "obrigatorio", "Cadastre ao menos um endereço de entrega (RN0022).");
        }
    }

    private void validarAdicional(boolean selecionado, EnderecoForm endereco, String campo, BindingResult errors) {
        if(!selecionado)return;
        if(endereco==null){errors.rejectValue(campo,"obrigatorio","Preencha o endereço adicional selecionado.");return;}
        for(var erro:validador.validate(endereco))
            errors.rejectValue(campo+"."+erro.getPropertyPath(),"endereco",erro.getMessage());
    }

    public void validarSenha(String senha, String confirmacao, BindingResult errors) {
        if (senha == null || senha.length() < 8 || senha.length() > 128 || !senha.codePoints().anyMatch(Character::isUpperCase) ||
            !senha.codePoints().anyMatch(Character::isLowerCase) || !senha.codePoints().anyMatch(c -> !Character.isLetterOrDigit(c) && !Character.isWhitespace(c))) {
            errors.rejectValue("senha", "forte", "Senha deve ter 8 a 128 caracteres, maiúscula, minúscula e caractere especial (RNF0031).");
        }
        if (senha == null || !senha.equals(confirmacao)) errors.rejectValue("confirmacaoSenha", "confirmacao", "As senhas devem ser iguais (RNF0032).");
    }

    // Intervenção: valida formato e dígitos verificadores do CPF, além dos campos obrigatórios.
    private boolean cpfValido(String cpf) {
        if (!cpf.matches("[0-9]{11}") || cpf.chars().distinct().count() == 1) return false;
        for (int pos = 9; pos <= 10; pos++) {
            int soma = 0; for (int i = 0; i < pos; i++) soma += (cpf.charAt(i) - '0') * (pos + 1 - i);
            int resto = (soma * 10) % 11;
            if ((resto == 10 ? 0 : resto) != cpf.charAt(pos) - '0') return false;
        }
        return true;
    }

    /** RF0021/RNF0035: ID gerado no banco e endereço inicial com todas as finalidades. */
    public Cliente cadastrar(ClienteForm f, String usuario) {
        Cliente c = new Cliente(); copiarPessoa(f, c); c.setSenha(protecao.hash(f.getSenha())); clientes.saveAndFlush(c);
        EnderecoCliente e = new EnderecoCliente(); e.setCliente(c); copiarEndereco(f.getEndereco(), e); if("Endereço".equals(e.getApelido()))e.setApelido("Residencial"); enderecos.save(e); c.getEnderecos().add(e);
        // RN0021/RN0022: sem adicionais, um endereço serve a todas as finalidades; gravação é atômica.
        e.setCobranca(!f.isUsarOutraCobranca()); e.setEntrega(!f.isUsarOutraEntrega());
        if(f.isUsarOutraCobranca()) cadastrarAdicional(c,f.getEnderecoCobranca(),true,usuario);
        if(f.isUsarOutraEntrega()) cadastrarAdicional(c,f.getEnderecoEntrega(),false,usuario);
        registrar(c, usuario, "CADASTRAR", "", resumo(c));
        registrar(c, usuario, "ADICIONAR_ENDERECO", "", resumoEndereco(e));
        return c;
    }

    // Cadastro: a finalidade do adicional é definida no servidor, não pelos campos ocultos do navegador.
    private void cadastrarAdicional(Cliente cliente, EnderecoForm form, boolean cobranca, String usuario){
        EnderecoCliente endereco=new EnderecoCliente(); copiarEndereco(form,endereco); endereco.setCliente(cliente);
        // Cadastro: nomes por finalidade identificam as opções do checkout sem um campo adicional.
        if("Endereço".equals(endereco.getApelido()))endereco.setApelido(cobranca?"Cobrança":"Entrega");
        endereco.setResidencial(false);endereco.setCobranca(cobranca);endereco.setEntrega(!cobranca);
        enderecos.save(endereco);cliente.getEnderecos().add(endereco);
        registrar(cliente,usuario,"ADICIONAR_ENDERECO","",resumoEndereco(endereco));
    }

    /** RF0022: altera entidade existente; preserva senha, status, endereços e cartões. */
    public void alterar(Long id, ClienteForm f, String usuario) {
        Cliente c = paraEscrita(id); String antes = resumo(c); copiarPessoa(f, c); registrar(c, usuario, "ALTERAR", antes, resumo(c));
    }
    private void copiarPessoa(ClienteForm f, Cliente c) {
        c.setNome(f.getNome().trim()); c.setGenero(f.getGenero().trim()); c.setCpf(f.getCpf()); c.setEmail(f.getEmail());
        c.setDataNascimento(f.getDataNascimento()); c.setTipoTelefone(f.getTipoTelefone()==null?"":f.getTipoTelefone().trim()); c.setDdd(f.getDdd()); c.setTelefone(f.getTelefone());
    }
    @Transactional(readOnly = true)
    public ClienteForm formulario(Long id) {
        Cliente c = buscar(id); ClienteForm f = new ClienteForm();
        f.setNome(c.getNome()); f.setGenero(c.getGenero()); f.setCpf(c.getCpf()); f.setEmail(c.getEmail()); f.setDataNascimento(c.getDataNascimento());
        f.setTipoTelefone(c.getTipoTelefone()); f.setDdd(c.getDdd()); f.setTelefone(c.getTelefone()); f.setEndereco(null);
        return f;
    }

    /** RF0023: inativação lógica preserva dados e histórico; não há exclusão física. */
    public void status(Long id, boolean ativo, String usuario) {
        Cliente c = paraEscrita(id); if (c.isAtivo() == ativo) return;
        String antes = resumo(c); c.setAtivo(ativo); registrar(c, usuario, ativo ? "ATIVAR" : "INATIVAR", antes, resumo(c));
    }

    /** RF0028: exige senha atual e altera apenas o hash da senha. */
    public void senha(Long id, SenhaForm f, BindingResult errors, String usuario) {
        Cliente c = paraEscrita(id); validarSenha(f.getSenha(), f.getConfirmacaoSenha(), errors);
        if (!protecao.confere(f.getSenhaAtual(), c.getSenha())) errors.rejectValue("senhaAtual", "atual", "Senha atual incorreta.");
        if (errors.hasErrors()) return;
        c.setSenha(protecao.hash(f.getSenha())); registrar(c, usuario, "ALTERAR_SENHA", "Senha protegida", "Senha protegida atualizada");
    }

    @Transactional(readOnly = true)
    public List<EnderecoCliente> enderecos(Long id) { buscar(id); return enderecos.findByClienteIdOrderByIdAsc(id); }
    @Transactional(readOnly = true)
    public EnderecoForm enderecoForm(Long id, Long enderecoId) {
        EnderecoForm f = new EnderecoForm(); org.springframework.beans.BeanUtils.copyProperties(enderecoPertencente(id, enderecoId), f); return f;
    }
    private EnderecoCliente enderecoPertencente(Long id, Long enderecoId) {
        EnderecoCliente e = enderecos.findById(enderecoId).orElseThrow(() -> new ResponseStatusException(HttpStatus.NOT_FOUND));
        if (!e.getCliente().getId().equals(id)) throw new ResponseStatusException(HttpStatus.NOT_FOUND); return e;
    }

    /** RF0026/RNF0034: endereços independentes, sem retirar o último de cada finalidade obrigatória. */
    public void endereco(Long id, Long enderecoId, EnderecoForm f, BindingResult errors, String usuario) {
        Cliente c = paraEscrita(id); EnderecoCliente e = enderecoId == null ? new EnderecoCliente() : enderecoPertencente(id, enderecoId);
        if (!f.isResidencial() && !f.isCobranca() && !f.isEntrega()) errors.reject("finalidade", "Selecione ao menos uma finalidade do endereço.");
        List<EnderecoCliente> outros = enderecos.findByClienteIdOrderByIdAsc(id).stream().filter(x -> !x.getId().equals(enderecoId)).toList();
        if (!f.isResidencial() && outros.stream().noneMatch(EnderecoCliente::isResidencial)) errors.reject("residencial", "Mantenha ao menos um endereço residencial (RN0026).");
        if (!f.isCobranca() && outros.stream().noneMatch(EnderecoCliente::isCobranca)) errors.reject("cobranca", "Mantenha ao menos um endereço de cobrança (RN0021).");
        if (!f.isEntrega() && outros.stream().noneMatch(EnderecoCliente::isEntrega)) errors.reject("entrega", "Mantenha ao menos um endereço de entrega (RN0022).");
        if (errors.hasErrors()) return;
        String antes = enderecoId == null ? "" : resumoEndereco(e); e.setCliente(c); copiarEndereco(f, e); enderecos.save(e);
        registrar(c, usuario, enderecoId == null ? "ADICIONAR_ENDERECO" : "ALTERAR_ENDERECO", antes, resumoEndereco(e));
    }
    private void copiarEndereco(EnderecoForm f, EnderecoCliente e) {
        org.springframework.beans.BeanUtils.copyProperties(f, e); e.setApelido(f.getApelido().trim()); e.setCep(digitos(f.getCep()));
    }

    @Transactional(readOnly = true)
    public List<CartaoCliente> cartoes(Long id) { buscar(id); return cartoes.findByClienteIdOrderByIdAsc(id); }

    /** RF0027/RN0024–0025: primeiro cartão preferencial; CVV validado, nunca persistido. */
    public void cartao(Long id, CartaoForm f, BindingResult errors, String usuario) {
        Cliente c = paraEscrita(id);
        if (f.getBandeira() == null || !bandeiras.existsById(f.getBandeira())) errors.rejectValue("bandeira", "dominio", "Bandeira não cadastrada no sistema (RN0025).");
        if (errors.hasErrors()) return;
        List<CartaoCliente> existentes = cartoes.findByClienteIdOrderByIdAsc(id);
        CartaoCliente novo = new CartaoCliente(); novo.setCliente(c); novo.setNomeImpresso(f.getNomeImpresso().trim()); novo.setBandeira(f.getBandeira());
        novo.setNumeroProtegido(protecao.protegerCartao(f.getNumero())); novo.setUltimosDigitos(f.getNumero().substring(f.getNumero().length() - 4));
        novo.setPreferencial(existentes.isEmpty() || f.isPreferencial());
        if (novo.isPreferencial()) for (CartaoCliente anterior : existentes) {
            if (anterior.isPreferencial()) { String antes = resumoCartao(anterior); anterior.setPreferencial(false); registrar(c, usuario, "CARTAO_PREFERENCIAL", antes, resumoCartao(anterior)); }
        }
        cartoes.save(novo); registrar(c, usuario, "ADICIONAR_CARTAO", "", resumoCartao(novo));
    }

    public void preferencial(Long id, Long cartaoId, String usuario) {
        Cliente c = paraEscrita(id); List<CartaoCliente> lista = cartoes.findByClienteIdOrderByIdAsc(id);
        if (lista.stream().noneMatch(x -> x.getId().equals(cartaoId))) throw new ResponseStatusException(HttpStatus.NOT_FOUND);
        for (CartaoCliente cartao : lista) {
            boolean novo = cartao.getId().equals(cartaoId);
            if (cartao.isPreferencial() != novo) { String antes = resumoCartao(cartao); cartao.setPreferencial(novo); registrar(c, usuario, "CARTAO_PREFERENCIAL", antes, resumoCartao(cartao)); }
        }
    }

    @Transactional(readOnly = true)
    public List<TransacaoCliente> transacoes(Long id) { buscar(id); return transacoes.findByClienteIdOrderByDataHoraDesc(id); }
    @Transactional(readOnly = true)
    public List<LogCliente> logs(Long id) { buscar(id); return logs.findByClienteIdOrderByIdDesc(id); }

    /** RN0027: critério local explícito: número de compras efetivadas, calculado das transações reais. */
    @Transactional(readOnly = true)
    // Intervenção RN0027: conserva o critério de compras efetivadas quando a mesma venda avança para troca, sem outra transação.
    public long ranking(Long id) { return transacoes(id).stream().filter(t -> List.of("APROVADA", "EM TRANSPORTE", "ENTREGUE", "EM TROCA", "TROCA AUTORIZADA", "TROCADO").contains(t.getStatus())).count(); }

    private void registrar(Cliente c, String usuario, String operacao, String antes, String depois) {
        LogCliente log = new LogCliente(); log.setClienteId(c.getId()); log.setDataHora(LocalDateTime.now()); log.setUsuario(usuario);
        log.setOperacao(operacao); log.setAntes(antes); log.setDepois(depois); logs.save(log);
    }

    // RNF0012: valores anteriores/posteriores, sem senha, número completo de cartão ou CVV.
    private String resumo(Cliente c) {
        return "id=" + c.getId() + "; nome=" + c.getNome() + "; genero=" + c.getGenero() + "; nascimento=" + c.getDataNascimento() +
            "; cpf=" + c.getCpf() + "; email=" + c.getEmail() + "; tipoTelefone=" + c.getTipoTelefone() + "; ddd=" + c.getDdd() + "; telefone=" + c.getTelefone() + "; ativo=" + c.isAtivo();
    }
    private String resumoEndereco(EnderecoCliente e) {
        return "id=" + e.getId() + "; apelido=" + e.getApelido() + "; residencia=" + e.getTipoResidencia() + "; tipoLogradouro=" + e.getTipoLogradouro() +
            "; logradouro=" + e.getLogradouro() + "; numero=" + e.getNumero() + "; bairro=" + e.getBairro() + "; cep=" + e.getCep() + "; cidade=" + e.getCidade() +
            "; estado=" + e.getEstado() + "; pais=" + e.getPais() + "; observacoes=" + e.getObservacoes() + "; residencial=" + e.isResidencial() + "; cobranca=" + e.isCobranca() + "; entrega=" + e.isEntrega();
    }
    private String resumoCartao(CartaoCliente c) { return "id=" + c.getId() + "; nome=" + c.getNomeImpresso() + "; bandeira=" + c.getBandeira() + "; final=" + c.getUltimosDigitos() + "; preferencial=" + c.isPreferencial(); }
}
