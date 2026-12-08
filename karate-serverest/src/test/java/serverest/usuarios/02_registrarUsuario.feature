@usuarios @registrar
Feature: POST /usuarios - Registrar usuario
  Como administrador del sistema
  Quiero registrar nuevos usuarios con datos válidos
  Para administrar la base de datos de usuarios

  Background:
    * url baseUrl
    * def usuarioSchema = read(schemas + 'usuario.json')
    * def registroSchema = read(schemas + 'registroExitoso.json')
    * def msg = read('classpath:serverest/data/mensajes.json')
    * def idsCreados = []
    * configure afterScenario = read(common + 'limpiarUsuarios.js')

  @smoke @positivo
  Scenario Outline: Registrar un usuario <tipo> con datos válidos y verificar que se guardó
    * def usuario = DataGenerator.usuario(<administrador>)
    Given path 'usuarios'
    And request usuario
    When method post
    Then status 201
    And match response == registroSchema
    * def id = response._id
    * karate.appendTo('idsCreados', id)

    # Verificación de persistencia: el usuario se puede consultar con los mismos datos
    Given path 'usuarios', id
    When method get
    Then status 200
    And match response == usuarioSchema
    And match response == karate.merge(usuario, { _id: id })

    Examples:
      | tipo              | administrador |
      | administrador     | true          |
      | no administrador  | false         |

  @negativo
  Scenario: No se puede registrar un usuario con un email ya registrado
    * def creado = call read(common + 'crearUsuario.feature')
    * karate.appendTo('idsCreados', creado.id)
    * def otroUsuario = DataGenerator.usuario()
    * set otroUsuario.email = creado.usuario.email
    Given path 'usuarios'
    And request otroUsuario
    When method post
    Then status 400
    And match response == { message: '#(msg.emailEnUso)' }

  @negativo
  Scenario Outline: Validación del campo <campo> con valor <descripcion>
    * def usuario = DataGenerator.usuario()
    * set usuario.<campo> = <valor>
    Given path 'usuarios'
    And request usuario
    When method post
    Then status 400
    And match response == { <campo>: "<mensaje>" }

    Examples:
      | campo         | valor             | descripcion       | mensaje                                   |
      | nome          | ''                | vacío             | nome não pode ficar em branco             |
      | nome          | 12345             | numérico          | nome deve ser uma string                  |
      | email         | ''                | vacío             | email não pode ficar em branco            |
      | email         | 'correo-invalido' | sin formato email | email deve ser um email válido            |
      | email         | 'qa@dominio'      | sin dominio       | email deve ser um email válido            |
      | password      | ''                | vacío             | password não pode ficar em branco         |
      | administrador | 'si'              | distinto de true/false | administrador deve ser 'true' ou 'false' |
      | administrador | true              | booleano          | administrador deve ser 'true' ou 'false'  |

  @negativo
  Scenario Outline: El campo obligatorio <campo> no se envía
    * def usuario = DataGenerator.usuario()
    * remove usuario.<campo>
    Given path 'usuarios'
    And request usuario
    When method post
    Then status 400
    And match response == { <campo>: '<campo> é obrigatório' }

    Examples:
      | campo         |
      | nome          |
      | email         |
      | password      |
      | administrador |

  @negativo
  Scenario: Registrar con el cuerpo vacío informa todos los campos obligatorios
    Given path 'usuarios'
    And request {}
    When method post
    Then status 400
    And match response ==
      """
      {
        nome: 'nome é obrigatório',
        email: 'email é obrigatório',
        password: 'password é obrigatório',
        administrador: 'administrador é obrigatório'
      }
      """

  @negativo
  Scenario: Registrar con un campo no permitido
    * def usuario = DataGenerator.usuario()
    * set usuario.rol = 'supervisor'
    Given path 'usuarios'
    And request usuario
    When method post
    Then status 400
    And match response == { rol: 'rol não é permitido' }
