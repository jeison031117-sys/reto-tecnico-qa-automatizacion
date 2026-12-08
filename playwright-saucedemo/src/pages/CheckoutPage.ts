import { Locator, Page, expect } from '@playwright/test';
import { BasePage } from './BasePage';
import { Producto } from './InventoryPage';

/** Agrupa los 3 pasos del checkout: información, resumen y confirmación. */
export class CheckoutPage extends BasePage {
  private readonly firstName: Locator;
  private readonly lastName: Locator;
  private readonly postalCode: Locator;
  private readonly continueButton: Locator;
  private readonly cancelButton: Locator;
  private readonly finishButton: Locator;
  private readonly errorMessage: Locator;
  private readonly overviewItems: Locator;
  private readonly subtotalLabel: Locator;
  private readonly taxLabel: Locator;
  private readonly totalLabel: Locator;
  private readonly completeHeader: Locator;
  private readonly backHomeButton: Locator;

  constructor(page: Page) {
    super(page);
    this.firstName = page.getByTestId('firstName');
    this.lastName = page.getByTestId('lastName');
    this.postalCode = page.getByTestId('postalCode');
    this.continueButton = page.getByTestId('continue');
    this.cancelButton = page.getByTestId('cancel');
    this.finishButton = page.getByTestId('finish');
    this.errorMessage = page.getByTestId('error');
    this.overviewItems = page.getByTestId('inventory-item');
    this.subtotalLabel = page.getByTestId('subtotal-label');
    this.taxLabel = page.getByTestId('tax-label');
    this.totalLabel = page.getByTestId('total-label');
    this.completeHeader = page.getByTestId('complete-header');
    this.backHomeButton = page.getByTestId('back-to-products');
  }

  async fillInformation(nombre: string, apellido: string, codigoPostal: string): Promise<void> {
    await this.firstName.fill(nombre);
    await this.lastName.fill(apellido);
    await this.postalCode.fill(codigoPostal);
    await this.continueButton.click();
  }

  async cancel(): Promise<void> {
    await this.cancelButton.click();
  }

  async expectError(message: string): Promise<void> {
    await expect(this.errorMessage).toHaveText(message);
  }

  async expectOverview(productos: Producto[]): Promise<void> {
    await this.expectUrlContains('/checkout-step-two.html');
    await this.expectTitle('Checkout: Overview');
    await expect(this.overviewItems).toHaveCount(productos.length);
  }

  private async amount(label: Locator): Promise<number> {
    const text = (await label.textContent()) || '';
    return Number(text.replace(/[^0-9.]/g, ''));
  }

  /** Valida que el subtotal sea la suma de los precios y que total = subtotal + impuesto. */
  async expectTotals(productos: Producto[]): Promise<void> {
    const esperado = Number(productos.reduce((s, p) => s + p.precio, 0).toFixed(2));
    const subtotal = await this.amount(this.subtotalLabel);
    const impuesto = await this.amount(this.taxLabel);
    const total = await this.amount(this.totalLabel);
    expect(subtotal).toBeCloseTo(esperado, 2);
    expect(total).toBeCloseTo(subtotal + impuesto, 2);
  }

  async finish(): Promise<void> {
    await this.finishButton.click();
  }

  async expectOrderComplete(message: string): Promise<void> {
    await this.expectUrlContains('/checkout-complete.html');
    await expect(this.completeHeader).toHaveText(message);
  }

  async backHome(): Promise<void> {
    await this.backHomeButton.click();
  }
}
