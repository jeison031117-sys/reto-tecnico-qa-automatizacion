@usuarios @actualizar
Feature: PUT /usuarios/{_id} - Actualizar usuario
  Como administrador del sistema
  Quiero actualizar la información de un usuario existente
  Para mantener la base de datos al día

  Background:
    * url baseUrl
    * def usuarioSchema = read(schemas + 'usuario.json')
    * def registroSchema = read(schemas + 'registroExitoso.json')
    * def msg = read('classpath:serverest/data/mensajes.json')
    * def idsCreados = []
    * configure afterScenario = read(common + 'limpiarUsuarios.js')
    * def creado = call read(common + 'crearUsuario.feature')
    * karate.appendTo('idsCreados', creado.id)

  @smoke @positivo
  Scenario: Actualizar todos los datos de un usuario existente
    * def nuevosDatos = DataGenerator.usuario(true)
    Given path 'usuarios', creado.id
    And request nuevosDatos
    When method put
    Then status 200
    And match response == { message: '#(msg.actualizacionExitosa)' }

    # Verificación: el GET devuelve los datos actualizados
    Given path 'usuarios', creado.id
    When method get
    Then status 200
    And match response == usuarioSchema
    And match response == karate.merge(nuevosDatos, { _id: creado.id })

  @positivo
  Scenario Outline: Actualizar solo el campo <campo> manteniendo los demás
    * copy datos = creado.usuario
    * set datos.<campo> = <nuevoValor>
    Given path 'usuarios', creado.id
    And request datos
    When method put
    Then status 200
    And match response.message == msg.actualizacionExitosa

    Given path 'usuarios', creado.id
    When method get
    Then status 200
    And match response.<campo> == datos.<campo>

    Examples:
      | campo         | nuevoValor               |
      | nome          | DataGenerator.nombre()   |
      | email         | DataGenerator.email()    |
      | password      | DataGenerator.password() |
      | administrador | 'true'                   |

  @negativo
  Scenario: No se puede actualizar con el email de otro usuario
    * def otro = call read(common + 'crearUsuario.feature')
    * karate.appendTo('idsCreados', otro.id)
    * copy datos = creado.usuario
    * set datos.email = otro.usuario.email
    Given path 'usuarios', creado.id
    And request datos
    When method put
    Then status 400
    And match response == { message: '#(msg.emailEnUso)' }

  @negativo
  Scenario Outline: No se puede actualizar con <descripcion>
    * copy datos = creado.usuario
    * set datos.<campo> = <valor>
    Given path 'usuarios', creado.id
    And request datos
    When method put
    Then status 400
    And match response == { <campo>: "<mensaje>" }

    # Los datos originales no deben cambiar
    Given path 'usuarios', creado.id
    When method get
    Then status 200
    And match response == karate.merge(creado.usuario, { _id: creado.id })

    Examples:
      | campo         | valor             | descripcion             | mensaje                                  |
      | email         | 'correo-invalido' | un email inválido       | email deve ser um email válido           |
      | nome          | ''                | el nombre vacío         | nome não pode ficar em branco            |
      | administrador | 'admin'           | un perfil inválido      | administrador deve ser 'true' ou 'false' |

  @positivo @regla-negocio
  Scenario: Actualizar un ID inexistente registra un usuario nuevo (regla de ServeRest)
    * def datos = DataGenerator.usuario()
    Given path 'usuarios', DataGenerator.idInexistente()
    And request datos
    When method put
    Then status 201
    And match response == registroSchema
    * karate.appendTo('idsCreados', response._id)
