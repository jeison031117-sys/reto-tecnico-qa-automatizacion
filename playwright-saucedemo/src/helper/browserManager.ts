import { Browser, LaunchOptions, chromium, firefox, webkit } from '@playwright/test';

/** Abre el navegador indicado en la variable BROWSER (chromium | firefox | webkit). */
export const invokeBrowser = (): Promise<Browser> => {
  const options: LaunchOptions = {
    headless: process.env.HEADLESS !== 'false',
    slowMo: Number(process.env.SLOWMO || 0),
  };
  const browserType = (process.env.BROWSER || 'chromium').toLowerCase();
  switch (browserType) {
    case 'chromium':
    case 'chrome':
      return chromium.launch(options);
    case 'firefox':
      return firefox.launch(options);
    case 'webkit':
      return webkit.launch(options);
    default:
      throw new Error(`Navegador no soportado: ${browserType}`);
  }
};
