@ignore
Feature: Helper reutilizable - crea un usuario y devuelve su _id

  # Uso: * def creado = call read(common + 'crearUsuario.feature')
  #      * def creado = call read(common + 'crearUsuario.feature') { datosUsuario: '#(miUsuario)' }
  Scenario: Crear usuario
    * def usuario = karate.get('datosUsuario') || DataGenerator.usuario(karate.get('administrador') == true)
    Given url baseUrl
    And path 'usuarios'
    And request usuario
    When method post
    Then status 201
    * def id = response._id
