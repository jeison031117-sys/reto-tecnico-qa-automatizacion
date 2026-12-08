import { Locator, Page, expect } from '@playwright/test';
import { BasePage } from './BasePage';
import { Producto } from './InventoryPage';

export class CartPage extends BasePage {
  private readonly items: Locator;
  private readonly checkoutButton: Locator;
  private readonly continueShoppingButton: Locator;

  constructor(page: Page) {
    super(page);
    this.items = page.getByTestId('inventory-item');
    this.checkoutButton = page.getByTestId('checkout');
    this.continueShoppingButton = page.getByTestId('continue-shopping');
  }

  async expectIsDisplayed(): Promise<void> {
    await this.expectUrlContains('/cart.html');
    await this.expectTitle('Your Cart');
  }

  async getProductos(): Promise<Producto[]> {
    const productos: Producto[] = [];
    for (const item of await this.items.all()) {
      const nombre = (await item.getByTestId('inventory-item-name').textContent()) || '';
      const precio = (await item.getByTestId('inventory-item-price').textContent()) || '';
      productos.push({ nombre, precio: Number(precio.replace('$', '')) });
    }
    return productos;
  }

  async expectProductos(esperados: Producto[]): Promise<void> {
    await expect(this.items).toHaveCount(esperados.length);
    const actuales = await this.getProductos();
    expect(actuales).toEqual(expect.arrayContaining(esperados));
  }

  async expectCantidad(nombre: string, cantidad: number): Promise<void> {
    const item = this.items.filter({ hasText: nombre });
    await expect(item.getByTestId('item-quantity')).toHaveText(String(cantidad));
  }

  async remove(nombre: string): Promise<void> {
    await this.items.filter({ hasText: nombre }).getByRole('button', { name: 'Remove' }).click();
  }

  async expectEmpty(): Promise<void> {
    await expect(this.items).toHaveCount(0);
  }

  async checkout(): Promise<void> {
    await this.checkoutButton.click();
  }

  async continueShopping(): Promise<void> {
    await this.continueShoppingButton.click();
  }
}
