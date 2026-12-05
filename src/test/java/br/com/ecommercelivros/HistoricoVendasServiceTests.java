package br.com.ecommercelivros;
import br.com.ecommercelivros.repository.HistoricoVendasRepository;
import br.com.ecommercelivros.service.HistoricoVendasService;
import org.junit.jupiter.api.*;
import static org.junit.jupiter.api.Assertions.*;
import static org.mockito.Mockito.*;
import java.time.*;
import java.math.BigDecimal;
import java.util.*;

/** Intervenção RF0055: limites dos filtros e montagem das séries, complementando a interface PostgreSQL. */
class HistoricoVendasServiceTests {
    HistoricoVendasRepository repo;HistoricoVendasService service;
    @BeforeEach void preparar(){repo=mock(HistoricoVendasRepository.class);service=new HistoricoVendasService(repo);}
    @Test void exigeDatas(){assertThrows(IllegalArgumentException.class,()->service.consultar(null,LocalDate.now(),List.of("Literatura")));verifyNoInteractions(repo);}
    @Test void rejeitaPeriodoInvertido(){assertThrows(IllegalArgumentException.class,()->service.consultar(LocalDate.of(2026,2,1),LocalDate.of(2026,1,1),List.of("Literatura")));verifyNoInteractions(repo);}
    @Test void exigeCategoria(){assertThrows(IllegalArgumentException.class,()->service.consultar(LocalDate.now(),LocalDate.now(),List.of()));}
    @Test void rejeitaCategoriaInexistente(){when(repo.categorias()).thenReturn(List.of("Literatura"));assertThrows(IllegalArgumentException.class,()->service.consultar(LocalDate.now(),LocalDate.now(),List.of("X")));}
    @Test void mesesSemVendasEOrdemNaViradaDoAno(){
        when(repo.categorias()).thenReturn(List.of("Literatura","Tecnologia"));
        when(repo.consultar(any(),any(),any())).thenReturn(List.of(new HistoricoVendasRepository.Linha(2026,1,"Literatura",new BigDecimal("36.00"))));
        var r=service.consultar(LocalDate.of(2025,12,31),LocalDate.of(2026,2,1),List.of("Literatura","Literatura","Tecnologia"));
        assertEquals(List.of("12/2025","01/2026","02/2026"),r.meses());assertEquals(2,r.series().size());
        assertEquals(List.of(new BigDecimal("0.00"),new BigDecimal("36.00"),new BigDecimal("0.00")),r.series().getFirst().valores());
        verify(repo).consultar(LocalDate.of(2025,12,31).atStartOfDay(),LocalDate.of(2026,2,2).atStartOfDay(),List.of("Literatura","Tecnologia"));
    }
    @Test void mesmoDiaUsaFimExclusivoNoDiaSeguinte(){when(repo.categorias()).thenReturn(List.of("Literatura"));when(repo.consultar(any(),any(),any())).thenReturn(List.of());
        var dia=LocalDate.of(2026,1,31);assertEquals(1,service.consultar(dia,dia,List.of("Literatura")).meses().size());
        verify(repo).consultar(dia.atStartOfDay(),dia.plusDays(1).atStartOfDay(),List.of("Literatura"));}
    // Intervenção RNF0011/RNF0043: a otimização conserva MM/aaaa, inclusive anos com zeros à esquerda.
    @Test void rotulosNumericosIndependemDaLocalizacaoEConservamQuatroDigitos(){
        when(repo.categorias()).thenReturn(List.of("Literatura"));when(repo.consultar(any(),any(),any())).thenReturn(List.of());
        var inicio=LocalDate.of(99,9,1);var fim=LocalDate.of(99,11,30);
        assertEquals(List.of("09/0099","10/0099","11/0099"),service.consultar(inicio,fim,List.of("Literatura")).meses());
    }
}
