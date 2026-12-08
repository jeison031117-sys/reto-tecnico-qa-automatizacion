import { Locator, Page, expect } from '@playwright/test';

/** Clase base del patrón Page Object: elementos y acciones comunes a todas las páginas. */
export abstract class BasePage {
  protected readonly title: Locator;
  protected readonly cartBadge: Locator;
  protected readonly cartLink: Locator;
  protected readonly menuButton: Locator;
  protected readonly logoutLink: Locator;

  constructor(protected readonly page: Page) {
    this.title = page.getByTestId('title');
    this.cartBadge = page.getByTestId('shopping-cart-badge');
    this.cartLink = page.getByTestId('shopping-cart-link');
    this.menuButton = page.getByRole('button', { name: 'Open Menu' });
    this.logoutLink = page.getByTestId('logout-sidebar-link');
  }

  async expectTitle(text: string): Promise<void> {
    await expect(this.title).toHaveText(text);
  }

  async expectUrlContains(fragment: string): Promise<void> {
    await expect(this.page).toHaveURL(new RegExp(fragment));
  }

  async cartCount(): Promise<number> {
    return (await this.cartBadge.isVisible()) ? Number(await this.cartBadge.textContent()) : 0;
  }

  async expectCartCount(count: number): Promise<void> {
    if (count === 0) {
      await expect(this.cartBadge).toBeHidden();
    } else {
      await expect(this.cartBadge).toHaveText(String(count));
    }
  }

  async openCart(): Promise<void> {
    await this.cartLink.click();
  }

  async logout(): Promise<void> {
    await this.menuButton.click();
    await this.logoutLink.click();
  }
}
