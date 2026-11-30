enum Comando { anadir, borrar, leer, ayuda, desconocido }

String normalizarTexto(String texto) {
  // Así da igual si el móvil reconoce mayúsculas o escribe las tildes.
  String resultado = texto.toLowerCase().trim().replaceAll('ñ', 'n');

  resultado = resultado
      .replaceAll('á', 'a')
      .replaceAll('é', 'e')
      .replaceAll('í', 'i')
      .replaceAll('ó', 'o')
      .replaceAll('ú', 'u')
      .replaceAll('ü', 'u');

  return resultado;
}

Comando interpretarComando(String texto) {
  final textoNormalizado = normalizarTexto(texto);

  if (textoNormalizado.isEmpty) {
    return Comando.desconocido;
  }

  // Busco primero la ayuda para que tenga prioridad sobre cualquier otra orden.
  if (RegExp(r'\b(ayuda|comandos)\b').hasMatch(textoNormalizado)) {
    return Comando.ayuda;
  }

  if (RegExp(r'\b(anadir|anade|nuevo|crear)\b').hasMatch(textoNormalizado)) {
    return Comando.anadir;
  }

  if (RegExp(r'\b(borrar|borra|eliminar|quitar)\b')
      .hasMatch(textoNormalizado)) {
    return Comando.borrar;
  }

  if (RegExp(r'\b(leer|lee|cuantos|lista)\b').hasMatch(textoNormalizado)) {
    return Comando.leer;
  }

  return Comando.desconocido;
}
