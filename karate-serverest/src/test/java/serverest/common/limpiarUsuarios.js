function fn() {
  // Hook afterScenario: elimina los usuarios creados por el escenario,
  // aunque el escenario haya fallado, para no dejar datos basura en ServeRest.
  var ids = karate.get('idsCreados') || [];
  var common = karate.get('common');
  for (var i = 0; i < ids.length; i++) {
    karate.call(common + 'eliminarUsuario.feature', { id: ids[i] });
  }
}
