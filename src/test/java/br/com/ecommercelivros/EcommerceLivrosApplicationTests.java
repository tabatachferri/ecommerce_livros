package br.com.ecommercelivros;

import org.junit.jupiter.api.Test;
import org.springframework.boot.test.context.SpringBootTest;
import org.springframework.test.context.ActiveProfiles;

@SpringBootTest
// Intervenção: testes nunca abrem o banco persistente utilizado na demonstração.
@ActiveProfiles("e2e")
class EcommerceLivrosApplicationTests {

    @Test
    void contextLoads() {
    }

}
