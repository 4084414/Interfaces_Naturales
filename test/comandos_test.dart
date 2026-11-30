import 'package:flutter_test/flutter_test.dart';
import 'package:interfacesnaturales/comandos.dart';

void main() {
  group('Pruebas del intérprete de comandos', () {
    test('Reconoce la orden añadir', () {
      expect(interpretarComando('Añadir'), Comando.anadir);
    });

    test('No distingue mayúsculas', () {
      expect(interpretarComando('AÑADIR'), Comando.anadir);
    });

    test('No distingue tildes', () {
      expect(interpretarComando('anade'), Comando.anadir);
    });

    test('Reconoce la eñe en las órdenes de añadir', () {
      expect(interpretarComando('Añade'), Comando.anadir);
      expect(interpretarComando('añadir'), Comando.anadir);
    });

    test('Reconoce una orden dentro de una frase', () {
      expect(interpretarComando('Por favor añade uno'), Comando.anadir);
    });

    test('Reconoce la orden borrar', () {
      expect(interpretarComando('Eliminar'), Comando.borrar);
    });

    test('Reconoce la orden quitar', () {
      expect(interpretarComando('Quitar'), Comando.borrar);
    });

    test('Reconoce la orden leer', () {
      expect(interpretarComando('Leer'), Comando.leer);
    });

    test('Reconoce la palabra cuántos', () {
      expect(interpretarComando('Cuántos'), Comando.leer);
    });

    test('Reconoce la orden ayuda', () {
      expect(interpretarComando('Ayuda'), Comando.ayuda);
    });

    test('Texto vacío o desconocido', () {
      expect(interpretarComando(''), Comando.desconocido);

      expect(interpretarComando('Hola'), Comando.desconocido);
    });
  });
}
