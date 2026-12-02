function fn() {
  var config = {
    baseUrl: karate.properties['baseUrl'] || 'http://127.0.0.1:8080',
    admin: { username: 'admin', password: 'admin123' },
    test: {
      id: Date.now().toString(36),
      password: 'Sinhvien123@'
    }
  };
  config.admin.password = java.lang.System.getenv('KARATE_ADMIN_PASSWORD') || config.admin.password;
  karate.configure('connectTimeout', 10000);
  karate.configure('readTimeout', 10000);
  config.fixture = karate.callSingle('classpath:com/example/uniactivity/karate/helpers/setup.feature', config).fixture;
  return config;
}
