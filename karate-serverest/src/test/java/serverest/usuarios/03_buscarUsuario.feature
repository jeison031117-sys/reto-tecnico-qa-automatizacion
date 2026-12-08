@usuarios @buscar
Feature: GET /usuarios/{_id} - Buscar usuario por ID
  Como administrador del sistema
  Quiero buscar un usuario específico por su ID
  Para consultar su información

  Background:
    * url baseUrl
    * def usuarioSchema = read(schemas + 'usuario.json')
    * def msg = read('classpath:serverest/data/mensajes.json')
    * def idsCreados = []
    * configure afterScenario = read(common + 'limpiarUsuarios.js')

  @smoke @positivo
  Scenario: Buscar un usuario existente por su ID
    * def creado = call read(common + 'crearUsuario.feature')
    * karate.appendTo('idsCreados', creado.id)
    Given path 'usuarios', creado.id
    When method get
    Then status 200
    And match response == usuarioSchema
    And match response == karate.merge(creado.usuario, { _id: creado.id })

  @negativo
  Scenario: Buscar un ID con formato válido que no existe
    Given path 'usuarios', DataGenerator.idInexistente()
    When method get
    Then status 400
    And match response == { message: '#(msg.usuarioNoEncontrado)' }

  @negativo
  Scenario Outline: Buscar con un ID de formato inválido (<descripcion>)
    Given path 'usuarios', '<id>'
    When method get
    Then status 400
    And match response == { id: '#(msg.idInvalido)' }

    Examples:
      | id                 | descripcion             |
      | abc123             | menos de 16 caracteres  |
      | abcdefghij12345678 | más de 16 caracteres    |
      | abcdefgh-123456_   | caracteres especiales   |
