import { DataTable, Then, When } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { CustomWorld } from '../support/world';

When('agrega el producto {string} al carrito', async function (this: CustomWorld, nombre: string) {
  this.productosSeleccionados.push(await this.inventoryPage.addToCart(nombre));
});

When('agrega los siguientes productos al carrito:', async function (this: CustomWorld, tabla: DataTable) {
  for (const { producto } of tabla.hashes()) {
    this.productosSeleccionados.push(await this.inventoryPage.addToCart(producto));
  }
});

When('quita el producto {string} desde la página de productos', async function (this: CustomWorld, nombre: string) {
  await this.inventoryPage.removeFromCart(nombre);
  this.productosSeleccionados = this.productosSeleccionados.filter((p) => p.nombre !== nombre);
});

When('abre el carrito de compras', async function (this: CustomWorld) {
  await this.inventoryPage.openCart();
  await this.cartPage.expectIsDisplayed();
});

When('quita el producto {string} del carrito', async function (this: CustomWorld, nombre: string) {
  await this.cartPage.remove(nombre);
  this.productosSeleccionados = this.productosSeleccionados.filter((p) => p.nombre !== nombre);
});

When('vuelve a la página de productos', async function (this: CustomWorld) {
  await this.cartPage.continueShopping();
  await this.inventoryPage.expectIsDisplayed();
});

Then(/^el ícono del carrito muestra (\d+) productos?$/, async function (this: CustomWorld, cantidad: string) {
  await this.inventoryPage.expectCartCount(Number(cantidad));
});

Then('el ícono del carrito no muestra productos', async function (this: CustomWorld) {
  await this.inventoryPage.expectCartCount(0);
});

Then('el botón del producto {string} cambia a {string}', async function (this: CustomWorld, nombre: string, texto: string) {
  await this.inventoryPage.expectButtonText(nombre, texto as 'Add to cart' | 'Remove');
});

Then('se muestra el carrito de compras', async function (this: CustomWorld) {
  await this.cartPage.expectIsDisplayed();
});

Then('el carrito muestra los productos agregados con su precio', async function (this: CustomWorld) {
  await this.cartPage.expectProductos(this.productosSeleccionados);
});

Then('cada producto del carrito tiene cantidad {int}', async function (this: CustomWorld, cantidad: number) {
  for (const producto of this.productosSeleccionados) {
    await this.cartPage.expectCantidad(producto.nombre, cantidad);
  }
});

Then('el carrito muestra solo el producto {string}', async function (this: CustomWorld, nombre: string) {
  const productos = await this.cartPage.getProductos();
  expect(productos.map((p) => p.nombre)).toEqual([nombre]);
});
