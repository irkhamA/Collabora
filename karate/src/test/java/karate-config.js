function fn() {

    var env = karate.env;
    if (!env) {
        env = 'qa';
    }
    karate.log('karate.env selected:', env);

    var token = karate.properties['gorest.token'];
    if (!token) {
        token = java.lang.System.getenv('GOREST_TOKEN');
    }
    if (!token) {
        token = '9dba9a80507730142436c3b59254b2f03cf5d9d79d1b5184a0883b65abf7d257';
    }

    var config = {
        env: env,
        baseUrl: 'https://gorest.co.in/public/v2',
        token: token,
        unique: '' + java.lang.System.currentTimeMillis() + Math.floor(Math.random() * 1000),
        schemas: karate.read('classpath:api/schemas/user-schemas.json')
    };

    karate.configure('connectTimeout', 20000);
    karate.configure('readTimeout', 20000);

    karate.configure('headers', {
        Authorization: 'Bearer ' + token,
        Accept: 'application/json',
        'Content-Type': 'application/json'
    });

    return config;
}
