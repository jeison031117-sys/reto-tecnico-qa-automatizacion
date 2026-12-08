import { Given, Then, When } from '@cucumber/cucumber';
import { expect } from '@playwright/test';
import { USUARIOS } from '../helper/data/usuarios';
import { CustomWorld } from '../support/world';

Given('que el cliente está en la página de inicio de sesión', async function (this: CustomWorld) {
  await this.loginPage.open();
});

Given('que el cliente inició sesión con el usuario {string}', async function (this: CustomWorld, usuario: string) {
  const credenciales = USUARIOS[usuario];
  await this.loginPage.open();
  await this.loginPage.login(credenciales.username, credenciales.password);
  await this.inventoryPage.expectIsDisplayed();
});

When('inicia sesión con el usuario {string}', async function (this: CustomWorld, usuario: string) {
  const credenciales = USUARIOS[usuario];
  await this.loginPage.login(credenciales.username, credenciales.password);
});

When('ingresa el usuario {string} y la contraseña {string}', async function (this: CustomWorld, usuario: string, password: string) {
  await this.loginPage.login(usuario, password);
});

When('cierra sesión', async function (this: CustomWorld) {
  await this.inventoryPage.logout();
});

Then('se muestra la página de productos', async function (this: CustomWorld) {
  await this.inventoryPage.expectIsDisplayed();
});

Then('el catálogo muestra {int} productos', async function (this: CustomWorld, cantidad: number) {
  expect(await this.inventoryPage.productCount()).toBe(cantidad);
});

Then('se muestra el mensaje de error {string}', async function (this: CustomWorld, mensaje: string) {
  await this.loginPage.expectError(mensaje);
});

Then('permanece en la página de inicio de sesión', async function (this: CustomWorld) {
  await this.loginPage.expectIsDisplayed();
});
