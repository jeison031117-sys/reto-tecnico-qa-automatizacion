# Reto técnico – Automatización QA (NTT DATA)

[![CI - Automatización QA](../../actions/workflows/ci.yml/badge.svg)](../../actions/workflows/ci.yml)

Solución de los dos retos de automatización: **BackEnd** con Karate DSL y **FrontEnd** con Playwright + Cucumber.
Ambos proyectos parten de los frameworks base entregados y se ejecutan en integración continua con **GitHub Actions**.

| Proyecto | Reto | Stack | Escenarios |
|---|---|---|---|
| [`karate-serverest`](karate-serverest) | API de Usuarios de [ServeRest](https://serverest.dev) | Karate 1.4.1 · JUnit 5 · Maven (wrapper incluido) · Java 17+ | **46** (positivos, negativos, reglas de negocio y flujo E2E) |
| [`playwright-saucedemo`](playwright-saucedemo) | Compra en [Sauce Demo](https://www.saucedemo.com) | Playwright · Cucumber (Gherkin en español) · TypeScript · Page Object Model | **20** (login, carrito y checkout) |

📄 **Informe de estrategia y patrones:** [docs/INFORME.md](docs/INFORME.md)

## Ejecución rápida

**API – Karate** (requiere Java 17 o superior; Maven se descarga solo con el wrapper):

```bash
cd karate-serverest
./mvnw test                                   # Windows: mvnw.cmd test
./mvnw test -Dkarate.options="--tags @smoke"  # solo smoke
```

**UI – Playwright** (requiere Node.js 18 o superior):

```bash
cd playwright-saucedemo
npm install
npx playwright install chromium
npm test                # toda la suite (headless)
npm run test:headed     # viendo el navegador
npm run test:smoke      # solo smoke
```

Instrucciones detalladas, tags y reportes en el README de cada proyecto:
- [README Karate](karate-serverest/README.md)
- [README Playwright](playwright-saucedemo/README.md)

## Integración continua

El workflow [`.github/workflows/ci.yml`](.github/workflows/ci.yml) corre en cada *push* o *pull request* a `main` y también manualmente (*Run workflow*).
Ejecuta las dos suites en paralelo y publica sus reportes como artefactos descargables.

## Autor

**Jeison Paul Tarrillo Colchado** – QA Automation Engineer
