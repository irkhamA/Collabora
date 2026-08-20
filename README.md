# GoRest API tests

Tests for `https://gorest.co.in/public/v2/users`, written twice: a Postman
collection and a Karate project.

## Scenarios

1. `POST /users` creates an employee and the returned `id` is numerical.
2. `GET /users` returns a list and the first entry's status is `active` or `inactive`.

Plus: all four gender/status combinations on create, six validation errors
(malformed email, blank email, blank name, bad gender, blank status, duplicate
email), 401 for a missing and for a bad token, reading a user back by id, 404 for
an unknown id, and cleanup of everything a run creates.

Postman: 76 assertions, 20 requests. Karate: 12 scenarios.

## Layout

```
postman/
  GoRest-API-Tests.postman_collection.json
  GoRest.postman_environment.json
karate/
  pom.xml
  src/test/java/
    karate-config.js
    api/
      UsersRunnerTest.java
      data/new-user.json          request payload
      schemas/user-schemas.json   response schemas
      users/users.feature
```

## Token

Both projects ship with the assessment token and run as-is. To use your own:
edit `token` in the Postman environment, or pass `-Dgorest.token=<token>` /
set `GOREST_TOKEN` for Karate.

## Run - Postman

Import both files from `postman/`, select the GoRest environment, run the
collection. Folders run in order; folder 5 deletes what folder 1 creates.
Running one folder alone works too - requests needing earlier data skip
themselves.

```bash
npm install -g newman
newman run postman/GoRest-API-Tests.postman_collection.json \
  -e postman/GoRest.postman_environment.json
```

Add `--folder "2. Validation errors"` for a single folder, or
`-r cli,htmlextra --reporter-htmlextra-export newman/report.html` for a report
(needs `newman-reporter-htmlextra`).

Postman v10.12+ is required, the cleanup loop uses `pm.execution.skipRequest()`.

## Run - Karate

JDK 23 and Maven 3.8+.

```bash
cd karate
mvn clean test
mvn test -Dkarate.options="--tags @scenario1"
```

Report: `karate/target/karate-reports/karate-summary.html`.


