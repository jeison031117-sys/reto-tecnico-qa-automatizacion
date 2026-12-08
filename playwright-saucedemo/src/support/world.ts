import { IWorldOptions, World, setWorldConstructor } from '@cucumber/cucumber';
import { BrowserContext, Page } from '@playwright/test';
import { CartPage } from '../pages/CartPage';
import { CheckoutPage } from '../pages/CheckoutPage';
import { InventoryPage, Producto } from '../pages/InventoryPage';
import { LoginPage } from '../pages/LoginPage';

/**
 * World de Cucumber: contexto aislado por escenario.
 * Guarda la página de Playwright, los Page Objects y los datos compartidos entre steps
 * (en lugar de variables globales), lo que permite ejecutar escenarios en paralelo.
 */
export class CustomWorld extends World {
  context!: BrowserContext;
  page!: Page;
  loginPage!: LoginPage;
  inventoryPage!: InventoryPage;
  cartPage!: CartPage;
  checkoutPage!: CheckoutPage;
  productosSeleccionados: Producto[] = [];

  constructor(options: IWorldOptions) {
    super(options);
  }

  initPages(): void {
    this.loginPage = new LoginPage(this.page);
    this.inventoryPage = new InventoryPage(this.page);
    this.cartPage = new CartPage(this.page);
    this.checkoutPage = new CheckoutPage(this.page);
  }
}

setWorldConstructor(CustomWorld);
