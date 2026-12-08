# language: es
@checkout
Característica: Proceso de compra (checkout)
  Como un cliente de Sauce Demo
  Quiero completar la compra de los productos de mi carrito
  Para poder adquirir los productos que necesito

  Antecedentes:
    Dado que el cliente inició sesión con el usuario "standard_user"

  @smoke @positivo @e2e
  Escenario: Completar la compra de un producto hasta la confirmación
    Cuando agrega el producto "Sauce Labs Backpack" al carrito
    Y abre el carrito de compras
    Y inicia el checkout
    Y ingresa sus datos de envío: nombre "Jeison", apellido "Tarrillo" y código postal "15038"
    Entonces el resumen de la compra muestra los productos seleccionados
    Y el total es la suma de los precios más el impuesto
    Cuando finaliza la compra
    Entonces se muestra la confirmación "Thank you for your order!"
    Y el carrito queda vacío

  @positivo @e2e
  Esquema del escenario: Completar la compra de varios productos: <descripcion>
    Cuando agrega los siguientes productos al carrito:
      | producto     |
      | <producto 1> |
      | <producto 2> |
    Y abre el carrito de compras
    Y inicia el checkout
    Y ingresa sus datos de envío: nombre "<nombre>", apellido "<apellido>" y código postal "<cp>"
    Entonces el resumen de la compra muestra los productos seleccionados
    Y el total es la suma de los precios más el impuesto
    Cuando finaliza la compra
    Entonces se muestra la confirmación "Thank you for your order!"

    Ejemplos:
      | descripcion        | producto 1              | producto 2               | nombre | apellido | cp    |
      | mochila y linterna | Sauce Labs Backpack     | Sauce Labs Bike Light    | Ana    | Quispe   | 14001 |
      | polo y casaca      | Sauce Labs Bolt T-Shirt | Sauce Labs Fleece Jacket | Luis   | Rojas    | 04001 |

  @negativo
  Esquema del escenario: No se puede continuar el checkout sin <campo>
    Cuando agrega el producto "Sauce Labs Onesie" al carrito
    Y abre el carrito de compras
    Y inicia el checkout
    Y ingresa sus datos de envío: nombre "<nombre>", apellido "<apellido>" y código postal "<cp>"
    Entonces se muestra el mensaje de error del checkout "<mensaje>"

    Ejemplos:
      | campo             | nombre | apellido | cp    | mensaje                        |
      | el nombre         |        | Tarrillo | 15038 | Error: First Name is required  |
      | el apellido       | Jeison |          | 15038 | Error: Last Name is required   |
      | el código postal  | Jeison | Tarrillo |       | Error: Postal Code is required |

  @positivo
  Escenario: Cancelar el checkout regresa al carrito sin perder los productos
    Cuando agrega el producto "Sauce Labs Backpack" al carrito
    Y abre el carrito de compras
    Y inicia el checkout
    Y cancela el checkout
    Entonces se muestra el carrito de compras
    Y el carrito muestra los productos agregados con su precio
