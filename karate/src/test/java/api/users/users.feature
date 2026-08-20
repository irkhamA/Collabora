Feature: GoRest - Users API

  Background:
    * url baseUrl
    * def newUser = read('classpath:api/data/new-user.json')

  @scenario1 @positive
  Scenario Outline: create a <gender>/<status> employee and verify the id is numerical

    * def payload = karate.merge(newUser, { gender: '<gender>', status: '<status>' })

    Given path 'users'
    And request payload
    When method POST
    Then status 201

    And match response.id == '#number'
    And assert response.id > 0
    And assert Number.isInteger(response.id)

    And match response.name == payload.name
    And match response.email == payload.email
    And match response.gender == payload.gender
    And match response.status == payload.status

    And match response == schemas.user

    * def createdUserId = response.id
    * print 'Created user id:', createdUserId

    Given path 'users', createdUserId
    When method DELETE
    Then status 204

    Examples:
      | gender | status   |
      | male   | active   |
      | male   | inactive |
      | female | active   |
      | female | inactive |

  @scenario1 @negative
  Scenario Outline: create employee is rejected with 422 when <case>

    * def payload = karate.merge(newUser, <overrides>)

    Given path 'users'
    And request payload
    When method POST
    Then status 422

    And match each response == schemas.validationError
    And match response contains { field: "<field>", message: "<message>" }

    Examples:
      | case               | overrides                 | field  | message                               |
      | email is malformed | { email: 'not-an-email' } | email  | is invalid                            |
      | email is blank     | { email: '' }             | email  | can't be blank                        |
      | name is blank      | { name: '' }              | name   | can't be blank                        |
      | gender is invalid  | { gender: 'alien' }       | gender | can't be blank, can be male of female |
      | status is blank    | { status: '' }            | status | can't be blank                        |

  @scenario1 @negative
  Scenario: create employee is rejected when the email already exists

    Given path 'users'
    And request newUser
    When method POST
    Then status 201
    * def existingUserId = response.id

    Given path 'users'
    And request newUser
    When method POST
    Then status 422
    And match response contains { field: 'email', message: 'has already been taken' }

    Given path 'users', existingUserId
    When method DELETE
    Then status 204

  @auth @negative
  Scenario: create employee is rejected with 401 when the token is missing

    * configure headers = { Accept: 'application/json', 'Content-Type': 'application/json' }

    Given path 'users'
    And request newUser
    When method POST
    Then status 401
    And match response == schemas.authError
    And match response.message == 'Authentication failed'

  @scenario2
  Scenario: status of the first entry is only active or inactive

    Given path 'users'
    When method GET
    Then status 200

    And match response == '#[_ > 0]'

    * def firstEntry = response[0]
    * print 'First entry:', firstEntry

    And match firstEntry.status == '#string'
    And match firstEntry.status == '#regex ^(active|inactive)$'
    And assert ['active', 'inactive'].includes(firstEntry.status)

    And match firstEntry contains schemas.user
    And match each response contains schemas.user
