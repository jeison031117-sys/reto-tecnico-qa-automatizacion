@usuarios @eliminar
Feature: DELETE /usuarios/{_id} - Eliminar usuario
  Como administrador del sistema
  Quiero eliminar usuarios
  Para mantener la base de datos depurada

  Background:
    * url baseUrl
    * def msg = read('classpath:serverest/data/mensajes.json')
    * def idsCreados = []
    * configure afterScenario = read(common + 'limpiarUsuarios.js')

  @smoke @positivo
  Scenario: Eliminar un usuario existente y verificar que ya no existe
    * def creado = call read(common + 'crearUsuario.feature')
    Given path 'usuarios', creado.id
    When method delete
    Then status 200
    And match response == { message: '#(msg.eliminacionExitosa)' }

    Given path 'usuarios', creado.id
    When method get
    Then status 400
    And match response == { message: '#(msg.usuarioNoEncontrado)' }

  @negativo
  Scenario: Eliminar un ID que no existe no elimina ningún registro
    Given path 'usuarios', DataGenerator.idInexistente()
    When method delete
    Then status 200
    And match response == { message: '#(msg.ningunoEliminado)' }

  @negativo
  Scenario: Eliminar dos veces el mismo usuario
    * def creado = call read(common + 'crearUsuario.feature')
    Given path 'usuarios', creado.id
    When method delete
    Then status 200
    And match response.message == msg.eliminacionExitosa

    Given path 'usuarios', creado.id
    When method delete
    Then status 200
    And match response.message == msg.ningunoEliminado

  @negativo @regla-negocio
  Scenario: No se puede eliminar un usuario que tiene un carrito registrado
    # Preparación: usuario administrador con sesión, un producto y un carrito
    * def creado = call read(common + 'crearUsuario.feature') { administrador: true }
    * karate.appendTo('idsCreados', creado.id)
    * def sesion = call read(common + 'login.feature') { email: '#(creado.usuario.email)', password: '#(creado.usuario.password)' }
    * def auth = { Authorization: '#(sesion.token)' }

    Given path 'produtos'
    And headers auth
    And request DataGenerator.producto()
    When method post
    Then status 201
    * def idProducto = response._id

    Given path 'carrinhos'
    And headers auth
    And request { produtos: [ { idProduto: '#(idProducto)', quantidade: 1 } ] }
    When method post
    Then status 201

    # Prueba
    Given path 'usuarios', creado.id
    When method delete
    Then status 400
    And match response == { message: '#(msg.usuarioConCarrito)', idCarrinho: '#regex ^[A-Za-z0-9]{16}$' }

    # Limpieza: cancelar la compra (devuelve el stock) y eliminar el producto
    Given path 'carrinhos', 'cancelar-compra'
    And headers auth
    When method delete
    Then status 200

    Given path 'produtos', idProducto
    And headers auth
    When method delete
    Then status 200
