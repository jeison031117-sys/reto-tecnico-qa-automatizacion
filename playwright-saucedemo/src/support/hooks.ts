import { After, AfterAll, Before, BeforeAll, Status, setDefaultTimeout } from '@cucumber/cucumber';
import { Browser, selectors } from '@playwright/test';
import { invokeBrowser } from '../helper/browserManager';
import { loadEnv } from '../helper/env/env';
import { CustomWorld } from './world';

setDefaultTimeout(60 * 1000);

let browser: Browser;

BeforeAll(async function () {
  loadEnv();
  // Sauce Demo expone atributos data-test: se usan como test id (selectores estables)
  selectors.setTestIdAttribute('data-test');
  browser = await invokeBrowser();
});

Before(async function (this: CustomWorld) {
  this.context = await browser.newContext({ viewport: { width: 1366, height: 768 } });
  this.page = await this.context.newPage();
  this.page.setDefaultTimeout(15 * 1000);
  this.initPages();
});

After(async function (this: CustomWorld, { pickle, result }) {
  // Evidencia: captura de pantalla al final de cada escenario (adjunta al reporte)
  const screenshot = await this.page.screenshot({ fullPage: true });
  this.attach(screenshot, 'image/png');
  if (result?.status === Status.FAILED) {
    this.log(`Escenario fallido: ${pickle.name} | URL: ${this.page.url()}`);
  }
  await this.context.close();
});

AfterAll(async function () {
  await browser?.close();
});
