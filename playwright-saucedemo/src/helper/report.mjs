// Genera un reporte HTML amigable (multiple-cucumber-html-reporter) a partir del JSON de Cucumber.
import fs from 'node:fs';
import { generate } from 'multiple-cucumber-html-reporter';

const jsonDir = 'test-results/reports';
if (!fs.existsSync(`${jsonDir}/cucumber-report.json`)) {
  console.log('No hay resultados para generar el reporte.');
  process.exit(0);
}

generate({
  jsonDir,
  reportPath: 'test-results/reports/html',
  reportName: 'Reto QA FrontEnd - Sauce Demo',
  pageTitle: 'Reporte de pruebas Sauce Demo',
  displayDuration: true,
  metadata: {
    browser: { name: process.env.BROWSER || 'chromium', version: 'latest' },
    device: 'Ejecución local / CI',
    platform: { name: process.platform },
  },
  customData: {
    title: 'Información de la ejecución',
    data: [
      { label: 'Proyecto', value: 'Sauce Demo - Compra de productos' },
      { label: 'Framework', value: 'Playwright + Cucumber + Page Object Model' },
      { label: 'Fecha', value: new Date().toLocaleString('es-PE') },
    ],
  },
});
console.log('Reporte HTML: test-results/reports/html/index.html');
