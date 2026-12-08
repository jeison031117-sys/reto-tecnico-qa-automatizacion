import { Then, When } from '@cucumber/cucumber';
import { CustomWorld } from '../support/world';

When('inicia el checkout', async function (this: CustomWorld) {
  await this.cartPage.checkout();
  await this.checkoutPage.expectTitle('Checkout: Your Information');
});

When(
  'ingresa sus datos de envío: nombre {string}, apellido {string} y código postal {string}',
  async function (this: CustomWorld, nombre: string, apellido: string, codigoPostal: string) {
    await this.checkoutPage.fillInformation(nombre, apellido, codigoPostal);
  },
);

When('cancela el checkout', async function (this: CustomWorld) {
  await this.checkoutPage.cancel();
});

When('finaliza la compra', async function (this: CustomWorld) {
  await this.checkoutPage.finish();
});

Then('el resumen de la compra muestra los productos seleccionados', async function (this: CustomWorld) {
  await this.checkoutPage.expectOverview(this.productosSeleccionados);
});

Then('el total es la suma de los precios más el impuesto', async function (this: CustomWorld) {
  await this.checkoutPage.expectTotals(this.productosSeleccionados);
});

Then('se muestra la confirmación {string}', async function (this: CustomWorld, mensaje: string) {
  await this.checkoutPage.expectOrderComplete(mensaje);
});

Then('se muestra el mensaje de error del checkout {string}', async function (this: CustomWorld, mensaje: string) {
  await this.checkoutPage.expectError(mensaje);
});

Then('el carrito queda vacío', async function (this: CustomWorld) {
  await this.checkoutPage.expectCartCount(0);
});
