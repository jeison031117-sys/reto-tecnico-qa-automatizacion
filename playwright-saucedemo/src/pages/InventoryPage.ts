import { Locator, Page, expect } from '@playwright/test';
import { BasePage } from './BasePage';

export interface Producto {
  nombre: string;
  precio: number;
}

export class InventoryPage extends BasePage {
  private readonly items: Locator;

  constructor(page: Page) {
    super(page);
    this.items = page.getByTestId('inventory-item');
  }

  private item(nombre: string): Locator {
    return this.items.filter({ has: this.page.getByTestId('inventory-item-name').getByText(nombre, { exact: true }) });
  }

  async expectIsDisplayed(): Promise<void> {
    await this.expectUrlContains('/inventory.html');
    await this.expectTitle('Products');
    await expect(this.items.first()).toBeVisible();
  }

  async productCount(): Promise<number> {
    return this.items.count();
  }

  async getProducto(nombre: string): Promise<Producto> {
    const item = this.item(nombre);
    const precio = await item.getByTestId('inventory-item-price').textContent();
    return { nombre, precio: Number((precio || '').replace('$', '')) };
  }

  async addToCart(nombre: string): Promise<Producto> {
    const producto = await this.getProducto(nombre);
    await this.item(nombre).getByRole('button', { name: 'Add to cart' }).click();
    return producto;
  }

  async removeFromCart(nombre: string): Promise<void> {
    await this.item(nombre).getByRole('button', { name: 'Remove' }).click();
  }

  async expectButtonText(nombre: string, texto: 'Add to cart' | 'Remove'): Promise<void> {
    await expect(this.item(nombre).locator('button')).toHaveText(texto);
  }
}
