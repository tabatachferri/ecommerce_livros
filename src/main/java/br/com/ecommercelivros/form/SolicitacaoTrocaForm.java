package br.com.ecommercelivros.form;

import java.util.LinkedHashMap;
import java.util.Map;

/** Intervenção RF0041/RN0041: recebe quantidades; preço, cliente e estado são conferidos no servidor. */
public class SolicitacaoTrocaForm {
    private Map<Long,Integer> quantidades = new LinkedHashMap<>();
    // Intervenção: identifica o envio do formulário para evitar duplicar solicitações em duplo clique ou reenvio.
    private String chaveSolicitacao;
    public Map<Long,Integer> getQuantidades() { return quantidades; }
    public void setQuantidades(Map<Long,Integer> valor) { quantidades = valor; }
    public String getChaveSolicitacao() { return chaveSolicitacao; }
    public void setChaveSolicitacao(String valor) { chaveSolicitacao = valor; }
}
