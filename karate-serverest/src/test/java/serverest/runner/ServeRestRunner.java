package serverest.runner;

import static org.junit.jupiter.api.Assertions.assertEquals;

import com.intuit.karate.Results;
import com.intuit.karate.Runner;
import org.junit.jupiter.api.Test;

/**
 * Runner principal: ejecuta toda la suite de Usuarios en paralelo.
 * Filtrar por tags:  mvn test -Dkarate.options="--tags @smoke"
 */
class ServeRestRunner {

    @Test
    void ejecutarSuiteUsuarios() {
        Results results = Runner.path("classpath:serverest/usuarios", "classpath:serverest/e2e")
                .tags("~@ignore")
                .outputCucumberJson(true)
                .outputJunitXml(true)
                .parallel(5);
        assertEquals(0, results.getFailCount(), results.getErrorMessages());
    }
}
