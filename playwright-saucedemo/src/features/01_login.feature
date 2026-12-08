# language: es
@login
Característica: Inicio de sesión en Sauce Demo
  Como un cliente de Sauce Demo
  Quiero iniciar sesión con mis credenciales
  Para poder comprar productos

  Antecedentes:
    Dado que el cliente está en la página de inicio de sesión

  @smoke @positivo
  Escenario: Inicio de sesión exitoso con el usuario estándar
    Cuando inicia sesión con el usuario "standard_user"
    Entonces se muestra la página de productos
    Y el catálogo muestra 6 productos

  @negativo
  Escenario: El usuario bloqueado no puede iniciar sesión
    Cuando inicia sesión con el usuario "locked_out_user"
    Entonces se muestra el mensaje de error "Epic sadface: Sorry, this user has been locked out."
    Y permanece en la página de inicio de sesión

  @negativo
  Esquema del escenario: No se puede iniciar sesión con credenciales inválidas: <caso>
    Cuando ingresa el usuario "<usuario>" y la contraseña "<password>"
    Entonces se muestra el mensaje de error "<mensaje>"
    Y permanece en la página de inicio de sesión

    Ejemplos:
      | caso                    | usuario       | password       | mensaje                                                                   |
      | contraseña incorrecta   | standard_user | clave_erronea  | Epic sadface: Username and password do not match any user in this service |
      | usuario inexistente     | usuario_falso | secret_sauce   | Epic sadface: Username and password do not match any user in this service |
      | usuario vacío           |               | secret_sauce   | Epic sadface: Username is required                                        |
      | contraseña vacía        | standard_user |                | Epic sadface: Password is required                                        |
      | mayúsculas en usuario   | STANDARD_USER | secret_sauce   | Epic sadface: Username and password do not match any user in this service |

  @positivo
  Escenario: El usuario estándar puede cerrar sesión
    Dado que el cliente inició sesión con el usuario "standard_user"
    Cuando cierra sesión
    Entonces permanece en la página de inicio de sesión
