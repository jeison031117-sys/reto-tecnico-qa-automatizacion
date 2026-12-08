# Reto QA FrontEnd – Sauce Demo con Playwright + Cucumber

Suite de pruebas automatizadas end-to-end para [Sauce Demo](https://www.saucedemo.com), escrita en **Gherkin en español** y basada en el patrón **Page Object Model**. Cubre la historia de usuario:

> Como un **cliente de Sauce Demo**, quiero poder **iniciar sesión, agregar productos al carrito y completar una compra**, para poder **adquirir los productos que necesito**.

## Requisitos

- **Node.js 18 o superior** (probado con Node 22 y 24).

## Instalación

```bash
npm install
npx playwright install chromium        # agrega firefox / webkit si los vas a usar
```

## Ejecución

```bash
npm test                 # toda la suite, Chromium headless (2 escenarios en paralelo)
npm run test:headed      # viendo el navegador
npm run test:smoke       # solo @smoke
npm run test:firefox     # en Firefox
npm run test:webkit      # en WebKit (motor de Safari)

# Cualquier tag o combinación de tags
npx cross-env ENV=dev cucumber-js --config=config/cucumber.js --tags "@checkout and @negativo"
```

| Variable | Valores | Por defecto |
|---|---|---|
| `ENV` | `dev`, `uat` (archivos en `src/helper/env`) | `dev` |
| `BROWSER` | `chromium`, `firefox`, `webkit` | `chromium` |
| `HEADLESS` | `true`, `false` | `true` |
| `PARALLEL` | cantidad de workers | `2` |
| `RETRY` | reintentos de escenarios fallidos | `0` |

## Reportes

Después de `npm test` se generan:

- `test-results/reports/html/index.html`: reporte HTML con el detalle por feature y escenario, y una captura de pantalla de cada escenario como evidencia.
- `test-results/reports/cucumber-report.html` y `cucumber-report.json`: reportes nativos de Cucumber.

## Estructura

```
playwright-saucedemo
├── config/cucumber.js              Rutas, formato de reportes, paralelismo y reintentos
├── src
│   ├── features/                   Gherkin en español (# language: es)
│   │   ├── 01_login.feature
│   │   ├── 02_carrito.feature
│   │   └── 03_checkout.feature
│   ├── pages/                      Page Object Model
│   │   ├── BasePage.ts             Elementos comunes (título, carrito, menú, logout)
│   │   ├── LoginPage.ts
│   │   ├── InventoryPage.ts
│   │   ├── CartPage.ts
│   │   └── CheckoutPage.ts         Información, resumen y confirmación
│   ├── step-definitions/           Steps delgados que solo orquestan Page Objects
│   ├── support
│   │   ├── world.ts                World de Cucumber: contexto aislado por escenario
│   │   └── hooks.ts                Navegador, contexto por escenario y evidencias
│   └── helper
│       ├── browserManager.ts       Chromium / Firefox / WebKit
│       ├── env/                    Variables por ambiente (.env.dev, .env.uat)
│       ├── data/usuarios.ts        Credenciales de prueba
│       └── report.mjs              Reporte HTML (multiple-cucumber-html-reporter)
└── tsconfig.json
```

## Cobertura

| Criterio de aceptación | Escenarios |
|---|---|
| 1. Iniciar sesión con credenciales válidas | Login con `standard_user` (muestra los 6 productos) y cierre de sesión |
| 2. No iniciar sesión con credenciales inválidas | `locked_out_user` bloqueado, contraseña incorrecta, usuario inexistente, usuario vacío, contraseña vacía y usuario en mayúsculas |
| 3. Agregar un producto al carrito | El ícono del carrito se actualiza y el botón cambia a *Remove*; quitar desde la página de productos |
| 4. Ver los productos agregados en el carrito | Nombre, precio y cantidad de varios productos; quitar del carrito; el carrito se conserva al seguir comprando |
| 5. Completar la compra hasta la confirmación | Compra de 1 y de 2 productos, validación de subtotal, impuesto y total, campos obligatorios del checkout, cancelar el checkout |

Total: **20 escenarios** (3 features). Tags: `@smoke`, `@positivo`, `@negativo`, `@e2e`, `@login`, `@carrito`, `@checkout`.
