# Reto QA BackEnd – API de Usuarios de ServeRest con Karate DSL

Suite de pruebas automatizadas para la API de **Usuarios** de [ServeRest](https://serverest.dev), que cubre la historia de usuario:

> Como **administrador del sistema**, quiero poder **gestionar los usuarios a través de la API**, para **administrar la base de datos de usuarios**.

## Requisitos

- **Java 17 o superior** (probado con Java 17 y 21).
- Maven **no** es obligatorio: el proyecto incluye el *Maven Wrapper* (`mvnw` / `mvnw.cmd`), que descarga Maven 3.9.9 la primera vez.
- Conexión a internet (las pruebas corren contra `https://serverest.dev`).

## Ejecución

```bash
# Toda la suite (46 escenarios, en paralelo con 5 hilos)
./mvnw test                     # Linux / macOS / Git Bash
mvnw.cmd test                   # Windows (CMD / PowerShell)

# Por tags
./mvnw test -Dkarate.options="--tags @smoke"
./mvnw test -Dkarate.options="--tags @registrar"
./mvnw test -Dkarate.options="--tags @negativo"

# Contra un ServeRest local (npx serverest@latest  ->  http://localhost:3000)
./mvnw test -Dkarate.env=local
```

Si ya tienes Maven instalado, puedes usar `mvn test` en lugar de `./mvnw test`.

## Reportes

Al terminar, abre `target/karate-reports/karate-summary.html`. Es el reporte HTML de Karate, con el detalle de cada request y response.
También se generan los resultados en formato Cucumber JSON y JUnit XML (en `target/karate-reports`) para integrarlos con herramientas de CI o de gestión de pruebas como Jira Xray.

## Estructura

```
karate-serverest
├── pom.xml                         Karate 1.4.1 + JUnit 5
├── mvnw / mvnw.cmd / .mvn          Maven Wrapper
└── src/test/java
    ├── karate-config.js            URL base por ambiente, timeouts y utilidades globales
    ├── logback-test.xml
    └── serverest
        ├── runner/ServeRestRunner.java   Runner paralelo (falla el build si hay escenarios fallidos)
        ├── helpers/DataGenerator.java    Generador de datos de prueba únicos
        ├── common/                       Features reutilizables (@ignore): crear, eliminar, login, limpieza
        ├── schemas/                      Esquemas JSON (fuzzy matching de Karate)
        ├── data/mensajes.json            Mensajes esperados de la API
        ├── usuarios/                     Un feature por endpoint
        │   ├── 01_listarUsuarios.feature      GET    /usuarios
        │   ├── 02_registrarUsuario.feature    POST   /usuarios
        │   ├── 03_buscarUsuario.feature       GET    /usuarios/{_id}
        │   ├── 04_actualizarUsuario.feature   PUT    /usuarios/{_id}
        │   └── 05_eliminarUsuario.feature     DELETE /usuarios/{_id}
        └── e2e/crudUsuario.feature       Flujo completo de los 5 criterios de aceptación
```

## Cobertura

| Endpoint | Escenarios | Casos positivos | Casos negativos / reglas |
|---|---|---|---|
| `GET /usuarios` | 9 | Listar todos (esquema de cada usuario), filtrar por `_id`, `email`, varios campos y perfil | Sin coincidencias, `administrador` inválido, parámetro no permitido |
| `POST /usuarios` | 17 | Registrar administrador y no administrador, y verificar que se guardó | Email duplicado, 8 validaciones de formato, 4 campos obligatorios, body vacío, campo no permitido |
| `GET /usuarios/{_id}` | 5 | Buscar un usuario existente | ID inexistente y 3 formatos de ID inválidos |
| `PUT /usuarios/{_id}` | 10 | Actualizar todo y cada campo por separado (con verificación posterior) | Email de otro usuario, 3 datos inválidos (sin cambios en BD), ID inexistente → crea usuario |
| `DELETE /usuarios/{_id}` | 4 | Eliminar y verificar que ya no existe | ID inexistente, eliminar dos veces, usuario con carrito |
| Flujo E2E | 1 | Registrar → listar → buscar → actualizar → eliminar | — |

### Tags

| Tag | Uso |
|---|---|
| `@smoke` | Camino feliz de cada endpoint y el flujo E2E (7 escenarios) |
| `@positivo` / `@negativo` | Tipo de caso |
| `@listar` `@registrar` `@buscar` `@actualizar` `@eliminar` | Por endpoint |
| `@regla-negocio` | Reglas propias de ServeRest (PUT que crea, usuario con carrito) |
| `@e2e` | Flujo completo |

## Manejo de datos de prueba

- `DataGenerator` crea nombres, emails únicos (UUID), contraseñas, IDs inexistentes con formato válido y productos. Así **cada escenario es independiente** y la suite corre en paralelo sin colisiones en una API pública compartida.
- Cada escenario registra los IDs que crea y un hook `afterScenario` (`common/limpiarUsuarios.js`) los elimina **aunque el escenario falle**, para no dejar datos basura.
- Los mensajes esperados de la API están centralizados en `data/mensajes.json`.
