package serverest.helpers;

import java.util.LinkedHashMap;
import java.util.Map;
import java.util.UUID;
import java.util.concurrent.ThreadLocalRandom;

/**
 * Generador de datos de prueba para la API de Usuarios de ServeRest.
 * Produce datos únicos en cada ejecución para que las pruebas sean
 * independientes entre sí y puedan correr en paralelo sin colisiones.
 */
public final class DataGenerator {

    private static final String[] NOMBRES = {
        "Ana", "Luis", "Carla", "Jorge", "Rosa", "Miguel", "Lucia", "Pedro", "Valeria", "Diego"
    };
    private static final String[] APELLIDOS = {
        "Quispe", "Flores", "Rojas", "Huaman", "Torres", "Vargas", "Mendoza", "Castillo", "Chavez", "Ramos"
    };

    private DataGenerator() {
    }

    private static String sufijoUnico() {
        return UUID.randomUUID().toString().replace("-", "").substring(0, 12);
    }

    private static String elegir(String[] valores) {
        return valores[ThreadLocalRandom.current().nextInt(valores.length)];
    }

    /** Nombre completo aleatorio. */
    public static String nombre() {
        return elegir(NOMBRES) + " " + elegir(APELLIDOS);
    }

    /** Email único con dominio de pruebas. */
    public static String email() {
        return "qa.nttdata." + sufijoUnico() + "@test.com";
    }

    /** Contraseña aleatoria que cumple un formato fuerte. */
    public static String password() {
        return "Qa#" + sufijoUnico().substring(0, 8) + ThreadLocalRandom.current().nextInt(10, 99);
    }

    /** Usuario completo y válido listo para enviar al POST/PUT /usuarios. */
    public static Map<String, Object> usuario(boolean administrador) {
        Map<String, Object> usuario = new LinkedHashMap<>();
        usuario.put("nome", nombre());
        usuario.put("email", email());
        usuario.put("password", password());
        usuario.put("administrador", String.valueOf(administrador));
        return usuario;
    }

    /** Usuario válido no administrador. */
    public static Map<String, Object> usuario() {
        return usuario(false);
    }

    /** _id con formato válido (16 alfanuméricos) que no existe en la base. */
    public static String idInexistente() {
        return "NoExiste" + sufijoUnico().substring(0, 8);
    }

    /** Producto válido para el POST /produtos (usado en el escenario de usuario con carrito). */
    public static Map<String, Object> producto() {
        Map<String, Object> producto = new LinkedHashMap<>();
        producto.put("nome", "Producto QA " + sufijoUnico());
        producto.put("preco", ThreadLocalRandom.current().nextInt(10, 500));
        producto.put("descricao", "Producto generado por la suite de Karate");
        producto.put("quantidade", 10);
        return producto;
    }
}
