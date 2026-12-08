@ignore
Feature: Helper reutilizable - login y obtención del token

  Scenario: Login
    Given url baseUrl
    And path 'login'
    And request { email: '#(email)', password: '#(password)' }
    When method post
    Then status 200
    * def token = response.authorization
