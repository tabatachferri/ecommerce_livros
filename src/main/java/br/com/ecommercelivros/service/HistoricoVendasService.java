package br.com.ecommercelivros.service;
import br.com.ecommercelivros.repository.HistoricoVendasRepository;
import org.springframework.stereotype.Service;
import java.time.*;
import java.util.*;
import java.math.BigDecimal;

/** Intervenção RF0055/RNF0043: valida filtros e completa meses sem vendas com zero, sem inventar vendas. */
@Service
// Intervenção RNF0011: esta leitura usa somente JDBC; dispensa a abertura de EntityManager/transação JPA.
// Cada consulta continua lendo os dados atuais, sem cache de vendas ou aquecimento de consultas oculto.
public class HistoricoVendasService {
    private final HistoricoVendasRepository repo;
    public HistoricoVendasService(HistoricoVendasRepository repo) { this.repo=repo; }
    public record Serie(String categoria,List<BigDecimal> valores) { }
    public record Resultado(List<String> meses,List<Serie> series) { }
    public List<String> categorias() { return repo.categorias(); }
    public Resultado consultar(LocalDate inicio,LocalDate fim,List<String> selecionadas) {
        // Intervenção: datas e categorias são obrigatórias no servidor, inclusive quando o HTML é contornado.
        if(inicio==null || fim==null) throw new IllegalArgumentException("Informe a data de início e a data de fim.");
        if(inicio.isAfter(fim)) throw new IllegalArgumentException("A data de início deve ser anterior ou igual à data de fim.");
        if(inicio.getYear()<1 || fim.getYear()>9999) throw new IllegalArgumentException("Use datas entre os anos 0001 e 9999.");
        if(selecionadas==null || selecionadas.isEmpty()) throw new IllegalArgumentException("Selecione ao menos uma categoria.");
        // Intervenção RNF0011: coleções simples evitam construir vários pipelines e lambdas na primeira consulta.
        // TreeSet mantém a ordenação e a remoção de duplicatas exigidas pela comparação existente.
        var categorias=new ArrayList<>(new TreeSet<>(selecionadas));
        if(!new HashSet<>(repo.categorias()).containsAll(categorias)) throw new IllegalArgumentException("Categoria não cadastrada.");
        var meses=new ArrayList<YearMonth>();
        for(var mes=YearMonth.from(inicio);!mes.isAfter(YearMonth.from(fim));mes=mes.plusMonths(1)) meses.add(mes);
        var valores=new HashMap<String,Map<YearMonth,BigDecimal>>();
        for(var linha:repo.consultar(inicio.atStartOfDay(),fim.plusDays(1).atStartOfDay(),categorias)) {
            var porMes=valores.get(linha.categoria());
            if(porMes==null){porMes=new HashMap<>();valores.put(linha.categoria(),porMes);}
            porMes.put(YearMonth.of(linha.ano(),linha.mes()),linha.valor());
        }
        var series=new ArrayList<Serie>();
        for(String categoria:categorias) {
            var totais=new ArrayList<BigDecimal>();
            var porMes=valores.getOrDefault(categoria,Map.of());
            for(var mes:meses) totais.add(porMes.getOrDefault(mes,new BigDecimal("0.00")));
            series.add(new Serie(categoria,totais.stream().toList()));
        }
        // Intervenção RNF0011: mês/ano é um identificador numérico, independente de localização.
        // Evita carregar os recursos de formatação regional na primeira consulta e repetir a criação de formatadores.
        var rotulos=new ArrayList<String>();
        for(var mes:meses) rotulos.add(mesAno(mes));
        return new Resultado(rotulos.stream().toList(),series.stream().toList());
    }
    private static String mesAno(YearMonth mes) {
        String ano=Integer.toString(mes.getYear());
        return (mes.getMonthValue()<10?"0":"")+mes.getMonthValue()+"/"+"0".repeat(4-ano.length())+ano;
    }
}
