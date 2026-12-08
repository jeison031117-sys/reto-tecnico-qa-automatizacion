function fn() {
  // Ambiente: -Dkarate.env=dev | local  (por defecto: dev = https://serverest.dev)
  var env = karate.env || 'dev';
  karate.log('karate.env =', env);

  var config = {
    env: env,
    baseUrl: 'https://serverest.dev',
    // Generador de datos de prueba (Java) disponible en todos los features
    DataGenerator: Java.type('serverest.helpers.DataGenerator'),
    // Rutas reutilizables
    schemas: 'classpath:serverest/schemas/',
    common: 'classpath:serverest/common/'
  };

  if (env == 'local') {
    // ServeRest levantado localmente: npx serverest@latest
    config.baseUrl = 'http://localhost:3000';
  }

  karate.configure('connectTimeout', 15000);
  karate.configure('readTimeout', 30000);
  karate.configure('retry', { count: 3, interval: 2000 });
  karate.configure('headers', { Accept: 'application/json' });
  return config;
}
