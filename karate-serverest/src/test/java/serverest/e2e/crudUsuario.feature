@usuarios @e2e
Feature: Flujo completo (CRUD) de la gestión de un usuario
  Valida de punta a punta los 5 criterios de aceptación de la historia de usuario

  Background:
    * url baseUrl
    * def usuarioSchema = read(schemas + 'usuario.json')
    * def msg = read('classpath:serverest/data/mensajes.json')

  @smoke
  Scenario: Registrar, listar, buscar, actualizar y eliminar un usuario
    # CA2 - Registrar
    * def usuario = DataGenerator.usuario()
    Given path 'usuarios'
    And request usuario
    When method post
    Then status 201
    * def id = response._id

    # CA1 - Listar (el nuevo usuario aparece en la lista)
    Given path 'usuarios'
    When method get
    Then status 200
    And match response.usuarios[*]._id contains id

    # CA3 - Buscar por ID
    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == usuarioSchema
    And match response.email == usuario.email

    # CA4 - Actualizar
    * def actualizado = DataGenerator.usuario(true)
    Given path 'usuarios', id
    And request actualizado
    When method put
    Then status 200
    And match response.message == msg.actualizacionExitosa

    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == karate.merge(actualizado, { _id: id })

    # CA5 - Eliminar
    Given path 'usuarios', id
    When method delete
    Then status 200
    And match response.message == msg.eliminacionExitosa

    Given path 'usuarios', id
    When method get
    Then status 400
    And match response.message == msg.usuarioNoEncontrado
