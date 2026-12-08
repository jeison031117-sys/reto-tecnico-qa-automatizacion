# language: es
@carrito
Característica: Carrito de compras
  Como un cliente de Sauce Demo
  Quiero agregar productos al carrito
  Para revisar lo que voy a comprar

  Antecedentes:
    Dado que el cliente inició sesión con el usuario "standard_user"

  @smoke @positivo
  Escenario: Agregar un producto al carrito desde la página de productos
    Cuando agrega el producto "Sauce Labs Backpack" al carrito
    Entonces el ícono del carrito muestra 1 producto
    Y el botón del producto "Sauce Labs Backpack" cambia a "Remove"

  @positivo
  Escenario: Ver en el carrito los productos agregados con su nombre, precio y cantidad
    Cuando agrega los siguientes productos al carrito:
      | producto                 |
      | Sauce Labs Backpack      |
      | Sauce Labs Bike Light    |
      | Sauce Labs Fleece Jacket |
    Y abre el carrito de compras
    Entonces el carrito muestra los productos agregados con su precio
    Y cada producto del carrito tiene cantidad 1
    Y el ícono del carrito muestra 3 productos

  @positivo
  Escenario: Quitar un producto desde el carrito
    Cuando agrega los siguientes productos al carrito:
      | producto              |
      | Sauce Labs Backpack   |
      | Sauce Labs Onesie     |
    Y abre el carrito de compras
    Y quita el producto "Sauce Labs Onesie" del carrito
    Entonces el carrito muestra solo el producto "Sauce Labs Backpack"
    Y el ícono del carrito muestra 1 producto

  @positivo
  Escenario: Quitar un producto desde la página de productos
    Cuando agrega el producto "Sauce Labs Bolt T-Shirt" al carrito
    Y quita el producto "Sauce Labs Bolt T-Shirt" desde la página de productos
    Entonces el ícono del carrito no muestra productos
    Y el botón del producto "Sauce Labs Bolt T-Shirt" cambia a "Add to cart"

  @positivo
  Escenario: El carrito conserva los productos al seguir comprando
    Cuando agrega el producto "Sauce Labs Backpack" al carrito
    Y abre el carrito de compras
    Y vuelve a la página de productos
    Y agrega el producto "Sauce Labs Bike Light" al carrito
    Y abre el carrito de compras
    Entonces el carrito muestra los productos agregados con su precio
