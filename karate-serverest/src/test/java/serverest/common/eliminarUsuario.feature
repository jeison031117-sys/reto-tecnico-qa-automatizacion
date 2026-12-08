@ignore
Feature: Helper reutilizable - elimina un usuario (limpieza de datos)

  Scenario: Eliminar usuario por _id
    Given url baseUrl
    And path 'usuarios', id
    When method delete
    Then status 200
