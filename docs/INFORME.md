# Informe: estrategia de automatización y patrones utilizados

**Autor:** Jeison Paul Tarrillo Colchado – QA Automation Engineer

## 1. Enfoque general

1. **Partir de la historia de usuario.** Cada criterio de aceptación tiene al menos un escenario positivo, y además hay casos negativos y de borde. Los escenarios usan tags que permiten ejecutar por criterio, por endpoint o por tipo de caso.
2. **Pruebas independientes.** Ningún escenario depende de otro ni de datos existentes en el ambiente. Cada uno prepara sus datos, valida y limpia, así que se pueden ejecutar en paralelo y en cualquier orden.
3. **Validar el resultado de verdad.** No basta con el código HTTP o con que un elemento sea visible. Se verifica que el dato quedó guardado (con un GET posterior a cada POST, PUT o DELETE), que los datos no cambian cuando la operación falla, y que los montos del checkout son correctos.
4. **Automatización mantenible.** Los selectores, datos y mensajes están centralizados, los steps son reutilizables y hay helpers comunes. Cambiar un selector o un mensaje se hace en un solo lugar.
5. **Integración continua.** Las dos suites se ejecutan en GitHub Actions y publican sus reportes como artefactos.

## 2. Reto BackEnd – Karate DSL (ServeRest)

### Estrategia

| Técnica | Aplicación |
|---|---|
| **Un feature por endpoint** | `01_listar` … `05_eliminar`, más un feature E2E que recorre los 5 criterios de aceptación en un solo flujo. |
| **Particiones de equivalencia y valores límite** | ID con menos, exactamente y más de 16 caracteres. Campos vacíos, de otro tipo (número o booleano), con formato inválido o ausentes. |
| **Scenario Outline (data-driven)** | Validaciones de campos, filtros y actualizaciones parciales sin duplicar código. |
| **Reglas de negocio** | Email único, no eliminar un usuario con carrito y que un `PUT` a un ID inexistente registre un usuario. |
| **Validación de esquemas JSON** | Esquemas con *fuzzy matching* de Karate (`#string`, `#regex`, `#number`), con `match each` para cada elemento de la lista y comparaciones exactas del cuerpo de los errores. |
| **Verificación de persistencia** | Después de registrar, actualizar o eliminar, un `GET` confirma el estado real. |
| **Ejecución paralela** | Un runner con 5 hilos, que falla el build si hay escenarios fallidos. |

### Patrones y buenas prácticas

- **Features reutilizables (`call`)**: `crearUsuario`, `eliminarUsuario` y `login` están marcados con `@ignore` y evitan repetir pasos de preparación.
- **Generador de datos (`DataGenerator.java`)**: crea emails únicos con UUID, contraseñas, nombres, productos e IDs inexistentes con formato válido. Así no hay colisiones en una API pública compartida.
- **Limpieza garantizada**: un hook `afterScenario` elimina los usuarios creados aunque el escenario falle.
- **Configuración por ambiente** (`karate-config.js`): `dev` (serverest.dev) o `local`, con timeouts y reintentos.
- **Datos esperados externalizados**: los mensajes de la API están en `mensajes.json` y los esquemas en `schemas/`.

### Observaciones sobre la API (hallazgos)

- `PUT /usuarios/{_id}` con un ID **inexistente** no devuelve error, sino que **registra un usuario nuevo** (201). Pasa incluso si el ID tiene un formato inválido, mientras que `GET` sí valida el formato. Lo automaticé como regla de negocio documentada de ServeRest. En un proyecto real lo reportaría para confirmar si es el comportamiento esperado.
- `DELETE` de un ID inexistente responde **200** con "Nenhum registro excluído", en lugar de 404.
- Cuando no encuentra un registro, la API responde **400** en lugar de **404**.

## 3. Reto FrontEnd – Playwright + Cucumber (Sauce Demo)

### Estrategia

- **BDD en español**: los features usan `# language: es` (Característica, Escenario, Dado, Cuando, Entonces) para que el negocio los pueda leer como documentación viva.
- **Cobertura de los 5 criterios** con los dos tipos de usuario pedidos: `standard_user` para el flujo de compra y `locked_out_user` para el bloqueo. También hay casos negativos de login y de los campos obligatorios del checkout.
- **Validaciones de negocio**: se compara el nombre y el precio de los productos entre el catálogo, el carrito y el resumen. También se verifica que el subtotal sea la suma de los precios, que el total sea subtotal más impuesto, y que el carrito quede vacío después de comprar.
- **Escenarios data-driven** con *Esquema del escenario* y *DataTables* para varios productos, credenciales y datos de envío.

### Patrones de diseño

| Patrón | Implementación |
|---|---|
| **Page Object Model** | Una clase por página (`LoginPage`, `InventoryPage`, `CartPage`, `CheckoutPage`) con sus locators y acciones de negocio. Los steps no contienen selectores. |
| **Herencia (BasePage)** | Los elementos comunes (título, ícono del carrito, menú y logout) están en una clase base. |
| **World de Cucumber (contexto por escenario)** | Reemplaza las variables `global` del framework base. Cada escenario tiene su propio `BrowserContext`, sus Page Objects y su estado (productos seleccionados), lo que permite la ejecución paralela. |
| **Factory de navegador** | `browserManager.ts` abre Chromium, Firefox o WebKit según la variable `BROWSER`. |
| **Selectores estables** | Se usan los atributos `data-test` de la aplicación (`getByTestId`) y roles accesibles, en lugar de XPath absolutos. |

### Evidencias y reportes

- Captura de pantalla de cada escenario, adjunta al reporte.
- Reporte HTML (`multiple-cucumber-html-reporter`) y reportes nativos de Cucumber en HTML y JSON.

## 4. Resultados

| Suite | Escenarios | Resultado local |
|---|---|---|
| Karate – API Usuarios ServeRest | 46 | 46 aprobados |
| Playwright + Cucumber – Sauce Demo | 20 | 20 aprobados |

## 5. Posibles mejoras

- Pruebas de contrato a partir del OpenAPI de ServeRest.
- Pruebas de rendimiento de los endpoints críticos con k6 o JMeter.
- Ejecución en navegadores múltiples (matriz) y con los demás usuarios de Sauce Demo (`problem_user`, `performance_glitch_user`).
- Publicación de resultados en Jira Xray a partir del Cucumber JSON.
