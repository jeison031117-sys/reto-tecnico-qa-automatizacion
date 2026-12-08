@usuarios @listar
Feature: GET /usuarios - Listar usuarios
  Como administrador del sistema
  Quiero obtener la lista de usuarios
  Para administrar la base de datos de usuarios

  Background:
    * url baseUrl
    * def usuarioSchema = read(schemas + 'usuario.json')
    * def listaSchema = read(schemas + 'listaUsuarios.json')
    * def idsCreados = []
    * configure afterScenario = read(common + 'limpiarUsuarios.js')

  @smoke @positivo
  Scenario: Listar todos los usuarios registrados
    Given path 'usuarios'
    When method get
    Then status 200
    And match response == listaSchema
    And match response.quantidade == karate.sizeOf(response.usuarios)
    And match each response.usuarios == usuarioSchema

  @positivo
  Scenario Outline: Filtrar la lista de usuarios por <campo>
    * def creado = call read(common + 'crearUsuario.feature')
    * karate.appendTo('idsCreados', creado.id)
    * def usuarioCreado = karate.merge(creado.usuario, { _id: creado.id })
    * def filtro = {}
    * set filtro.<campo> = usuarioCreado.<campo>
    Given path 'usuarios'
    And params filtro
    When method get
    Then status 200
    And match response.quantidade == 1
    And match response.usuarios[0] == usuarioCreado

    Examples:
      | campo |
      | _id   |
      | email |

  @positivo
  Scenario: Filtrar por varios campos a la vez (nome, email y password)
    * def creado = call read(common + 'crearUsuario.feature')
    * karate.appendTo('idsCreados', creado.id)
    Given path 'usuarios'
    And params { nome: '#(creado.usuario.nome)', email: '#(creado.usuario.email)', password: '#(creado.usuario.password)' }
    When method get
    Then status 200
    And match response.quantidade == 1
    And match response.usuarios[0]._id == creado.id

  @positivo
  Scenario Outline: Filtrar usuarios por perfil administrador = <administrador>
    * def creado = call read(common + 'crearUsuario.feature') { administrador: <administrador> }
    * karate.appendTo('idsCreados', creado.id)
    Given path 'usuarios'
    And param administrador = '<administrador>'
    When method get
    Then status 200
    And match response.quantidade == karate.sizeOf(response.usuarios)
    And match each response.usuarios contains { administrador: '<administrador>' }
    And match response.usuarios[*]._id contains creado.id

    Examples:
      | administrador |
      | true          |
      | false         |

  @positivo
  Scenario: Filtro sin coincidencias devuelve una lista vacía
    Given path 'usuarios'
    And param email = DataGenerator.email()
    When method get
    Then status 200
    And match response == { quantidade: 0, usuarios: [] }

  @negativo
  Scenario: Filtro con valor de administrador inválido
    Given path 'usuarios'
    And param administrador = 'si'
    When method get
    Then status 400
    And match response == { administrador: "administrador deve ser 'true' ou 'false'" }

  @negativo
  Scenario: Filtro con un parámetro no permitido
    Given path 'usuarios'
    And param rol = 'admin'
    When method get
    Then status 400
    And match response == { rol: 'rol não é permitido' }
