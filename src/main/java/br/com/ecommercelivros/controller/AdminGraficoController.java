package br.com.ecommercelivros.controller;

import br.com.ecommercelivros.service.HistoricoVendasService;
import jakarta.servlet.http.HttpServletRequest;
import jakarta.servlet.http.HttpServletResponse;
import org.springframework.beans.factory.annotation.Qualifier;
import org.springframework.http.MediaType;
import org.springframework.stereotype.Controller;
import org.springframework.ui.Model;
import org.springframework.web.bind.annotation.GetMapping;
import tools.jackson.databind.ObjectWriter;
import tools.jackson.databind.json.JsonMapper;
import java.io.IOException;
import java.time.LocalDate;
import java.util.Arrays;
import java.util.List;
import java.util.Map;

/** Intervenção RF0055/RNF0011: filtros e SQL continuam validados; a resposta JSON evita conversão genérica tardia. */
@Controller
public class AdminGraficoController {
    private final HistoricoVendasService historico;
    private final ObjectWriter historicoJson;
    private final ObjectWriter erroJson;

    public AdminGraficoController(HistoricoVendasService historico,
            @Qualifier("historicoVendasJsonWriter") ObjectWriter historicoJson, JsonMapper mapper) {
        this.historico=historico; this.historicoJson=historicoJson; this.erroJson=mapper.writerFor(Map.class);
    }

    @GetMapping("/admin/grafico")
    public String grafico(Model model) {
        model.addAttribute("categorias",historico.categorias()); return "admin-grafico";
    }

    @GetMapping(value="/admin/grafico/dados",produces=MediaType.APPLICATION_JSON_VALUE)
    public void dados(HttpServletRequest request,HttpServletResponse response) throws IOException {
        long entrada=System.nanoTime();
        // Intervenção: o interceptor administrativo continua protegendo este caminho antes da leitura dos parâmetros.
        // Usa o contrato ISO e parâmetros repetidos do formulário, sem descoberta de conversores regionais.
        response.setCharacterEncoding("UTF-8"); response.setContentType(MediaType.APPLICATION_JSON_VALUE);
        response.setHeader("Cache-Control","no-store");
        String corpo;
        try {
            LocalDate inicio=dataIso(request.getParameter("inicio")),fim=dataIso(request.getParameter("fim"));
            String[] valores=request.getParameterValues("categorias");
            List<String> categorias=valores==null?null:Arrays.stream(valores).flatMap(v->Arrays.stream(v.split(","))).toList();
            long filtros=System.nanoTime();
            var resultado=historico.consultar(inicio,fim,categorias);
            long consulta=System.nanoTime();
            corpo=historicoJson.writeValueAsString(resultado);
            long json=System.nanoTime();
            // Intervenção RNF0011: mantém evidência de todas as etapas e do total, sem reduzir o tempo medido no navegador.
            response.setHeader("Server-Timing","filtros;dur="+ms(filtros-entrada)
                    +", banco_series;dur="+ms(consulta-filtros)+", json;dur="+ms(json-consulta)
                    +", consulta;dur="+ms(json-entrada));
        } catch(IllegalArgumentException ex) {
            response.setStatus(HttpServletResponse.SC_BAD_REQUEST);
            corpo=erroJson.writeValueAsString(Map.of("erro",ex.getMessage()));
        }
        // Intervenção: corpo já serializado é escrito em UTF-8, dispensando seleção genérica de HttpMessageConverter na primeira resposta.
        response.getWriter().write(corpo);
    }

    private static double ms(long nanos) { return nanos/1_000_000.0; }

    private static LocalDate dataIso(String valor) {
        if(valor==null || valor.isBlank()) return null;
        // Intervenção RNF0011: o campo HTML envia exatamente AAAA-MM-DD; valida o contrato sem iniciar um parser regional.
        // LocalDate.of conserva a validação de dias, meses e anos bissextos no servidor.
        try {
            if(valor.length()!=10 || valor.charAt(4)!='-' || valor.charAt(7)!='-') throw new IllegalArgumentException();
            for(int i=0;i<10;i++) if(i!=4 && i!=7 && (valor.charAt(i)<'0' || valor.charAt(i)>'9')) throw new IllegalArgumentException();
            return LocalDate.of(Integer.parseInt(valor,0,4,10),Integer.parseInt(valor,5,7,10),Integer.parseInt(valor,8,10,10));
        } catch(java.time.DateTimeException | IllegalArgumentException ex) {
            throw new IllegalArgumentException("Informe uma data válida no formato AAAA-MM-DD.");
        }
    }
}
