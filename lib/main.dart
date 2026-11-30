import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:flutter_tts/flutter_tts.dart';

import 'comandos.dart';

void main() {
  runApp(const MiAplicacion());
}

class MiAplicacion extends StatelessWidget {
  const MiAplicacion({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Lista por voz',

      theme: ThemeData(colorSchemeSeed: Colors.blue, useMaterial3: true),

      home: const PantallaPrincipal(),
    );
  }
}

class PantallaPrincipal extends StatefulWidget {
  const PantallaPrincipal({super.key});

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  final SpeechToText _reconocedorVoz = SpeechToText();
  final FlutterTts _sintetizadorVoz = FlutterTts();

  List<String> listaElementos = [];

  bool _microfonoDisponible = false;

  bool _escuchando = false;

  bool _sintesisDisponible = false;

  String _textoReconocido = '';

  String _ultimaOrden = 'Ninguna';

  String _mensajeMicrofono = 'Inicializando...';

  @override
  void initState() {
    super.initState();
    _inicializarVoz();
  }

  // Dejo listos el micrófono y la voz que leerá las respuestas.
  Future<void> _inicializarVoz() async {
    var disponible = false;
    Object? errorMicrofono;

    try {
      disponible = await _reconocedorVoz.initialize(
        onStatus: (estado) {
          if (!mounted) return;

          setState(() {
            _escuchando = estado == 'listening';
          });
        },
        onError: (error) {
          if (!mounted) return;

          final mensajeError = error.errorMsg.toLowerCase();

          setState(() {
            _escuchando = false;

            if (mensajeError.contains('permission')) {
              _microfonoDisponible = false;
              _mensajeMicrofono =
                  'No tienes permiso para utilizar el micrófono';
            } else {
              _mensajeMicrofono = 'Error en el reconocimiento de voz';
            }
          });
        },
      );
    } catch (error) {
      errorMicrofono = error;
      debugPrint('No se pudo iniciar el reconocimiento de voz: $error');
    }

    bool sintesisCorrecta = false;
    Object? errorSintesis;

    try {
      await _sintetizadorVoz.setLanguage('es-ES');
      await _sintetizadorVoz.awaitSpeakCompletion(true);
      sintesisCorrecta = true;
    } catch (error) {
      errorSintesis = error;
      debugPrint('No se pudo preparar la respuesta por voz: $error');
    }

    if (!mounted) return;

    setState(() {
      _microfonoDisponible = disponible;
      _sintesisDisponible = sintesisCorrecta;

      if (!disponible && errorMicrofono != null) {
        _mensajeMicrofono = 'No se pudo iniciar el reconocimiento de voz';
      } else if (disponible && errorSintesis != null) {
        _mensajeMicrofono =
            'Micrófono listo, pero la respuesta por voz no está disponible';
      } else if (disponible) {
        _mensajeMicrofono = 'Pulsa el micrófono para hablar';
      } else {
        _mensajeMicrofono =
            'No hay servicio de reconocimiento de voz disponible';
      }
    });
  }

  // Al empezar una escucha nueva, limpio el texto anterior.
  Future<void> _iniciarEscucha() async {
    if (!_microfonoDisponible) return;

    setState(() {
      _textoReconocido = '';

      _escuchando = true;

      _mensajeMicrofono = 'Escuchando...';
    });

    try {
      await _reconocedorVoz.listen(
        listenOptions: SpeechListenOptions(
          localeId: 'es_ES',
          listenFor: const Duration(seconds: 5),
        ),
        onResult: (resultado) {
          if (!mounted) return;

          setState(() {
            _textoReconocido = resultado.recognizedWords;
          });

          if (resultado.finalResult) {
            _procesarOrden(resultado.recognizedWords);
          }
        },
      );
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _escuchando = false;

        _mensajeMicrofono = 'No se ha podido iniciar el reconocimiento';
      });
    }
  }

  // El botón vuelve a servir para parar el micrófono cuando está escuchando.
  Future<void> _detenerEscucha() async {
    try {
      await _reconocedorVoz.stop();
    } catch (error) {
      debugPrint('No se pudo detener el reconocimiento de voz: $error');

      if (!mounted) return;

      setState(() {
        _escuchando = false;
        _mensajeMicrofono = 'No se pudo detener el reconocimiento';
      });

      return;
    }

    if (!mounted) return;

    setState(() {
      _escuchando = false;

      _mensajeMicrofono = 'Pulsa el micrófono para hablar';
    });
  }

  // Si falla al leer una respuesta, muestro un aviso para que no pase desapercibido.
  Future<void> _hablar(String mensaje) async {
    if (!_sintesisDisponible) return;

    try {
      await _sintetizadorVoz.speak(mensaje);
    } catch (error) {
      debugPrint('No se pudo reproducir la respuesta por voz: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No se pudo reproducir la respuesta.')),
      );
    }
  }

  // Convierto lo que se ha dicho en una orden que la aplicación entiende.
  Future<void> _procesarOrden(String texto) async {
    final comando = interpretarComando(texto);

    if (!mounted) return;

    setState(() {
      _ultimaOrden = comando.name;
    });

    switch (comando) {
      case Comando.anadir:
        await _anadirElemento();

        break;

      case Comando.borrar:
        await _borrarElemento();

        break;

      case Comando.leer:
        await _leerLista();

        break;

      case Comando.ayuda:
        await _mostrarAyuda();

        break;

      case Comando.desconocido:
        _mostrarError(texto);

        break;
    }
  }

  Future<void> _anadirElemento() async {
    final numeroElemento = listaElementos.length + 1;

    setState(() {
      listaElementos.add('Elemento $numeroElemento');
    });

    await _hablar('Añadido el elemento $numeroElemento');
  }

  Future<void> _borrarElemento() async {
    if (listaElementos.isEmpty) {
      await _hablar('La lista está vacía');

      return;
    }

    final numeroElemento = listaElementos.length;

    setState(() {
      listaElementos.removeLast();
    });

    await _hablar('Borrado el elemento $numeroElemento');
  }

  Future<void> _leerLista() async {
    final cantidad = listaElementos.length;

    await _hablar('Hay $cantidad elementos');
  }

  Future<void> _mostrarAyuda() async {
    await _hablar(
      'Puedes utilizar las siguientes órdenes. '
      'Para añadir un elemento, di añadir, nuevo o crear. '
      'Para borrar un elemento, di borrar, eliminar o quitar. '
      'Para consultar la lista, di leer, lista o cuántos. '
      'Para escuchar estas instrucciones, di ayuda.',
    );
  }

  void _mostrarError(String texto) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'No he entendido "$texto". '
          'Di "ayuda" para oír las órdenes.',
        ),
      ),
    );
  }

  // Los botones hacen lo mismo que las órdenes de voz.
  void _ejecutarOrdenTactil(String texto) {
    _procesarOrden(texto);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Lista controlada por voz'),

        centerTitle: true,

        actions: [
          Tooltip(
            message: _escuchando
                ? 'El micrófono está escuchando'
                : 'El micrófono está inactivo',

            child: Padding(
              padding: const EdgeInsets.all(16),

              child: Icon(
                _escuchando ? Icons.mic : Icons.mic_off,

                color: _escuchando ? Colors.red : Colors.grey,
              ),
            ),
          ),
        ],
      ),

      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),

          child: Column(
            children: [
              Text(
                _mensajeMicrofono,

                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 15),

              Tooltip(
                message: 'Pulsar para hablar',

                child: IconButton(
                  onPressed: !_microfonoDisponible
                      ? null
                      : () {
                          if (_escuchando) {
                            _detenerEscucha();
                          } else {
                            _iniciarEscucha();
                          }
                        },

                  icon: Icon(_escuchando ? Icons.mic : Icons.mic_none),

                  iconSize: 55,

                  color: _escuchando ? Colors.red : Colors.blue,
                ),
              ),

              const SizedBox(height: 15),

              const Text(
                'Texto reconocido:',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),

              Text(
                _textoReconocido.isEmpty
                    ? 'Todavía no has hablado'
                    : _textoReconocido,

                textAlign: TextAlign.center,
              ),

              const SizedBox(height: 15),

              Text(
                'Última orden: $_ultimaOrden',

                style: const TextStyle(fontWeight: FontWeight.bold),
              ),

              const Divider(height: 30),

              const Text(
                'Mi lista de elementos',

                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 10),

              Expanded(
                child: listaElementos.isEmpty
                    ? const Center(child: Text('No hay elementos en la lista'))
                    : ListView.builder(
                        itemCount: listaElementos.length,

                        itemBuilder: (context, indice) {
                          return ListTile(
                            leading: CircleAvatar(child: Text('${indice + 1}')),

                            title: Text(listaElementos[indice]),
                          );
                        },
                      ),
              ),

              const Divider(),

              Wrap(
                alignment: WrapAlignment.spaceEvenly,
                spacing: 8,
                runSpacing: 8,
                children: [
                  Tooltip(
                    message: 'Añadir un elemento',

                    child: ElevatedButton.icon(
                      onPressed: () {
                        _ejecutarOrdenTactil('Añadir');
                      },

                      icon: const Icon(Icons.add),

                      label: const Text('Añadir'),
                    ),
                  ),

                  Tooltip(
                    message: 'Borrar el último elemento',

                    child: ElevatedButton.icon(
                      onPressed: () {
                        _ejecutarOrdenTactil('Borrar');
                      },

                      icon: const Icon(Icons.delete),

                      label: const Text('Borrar'),
                    ),
                  ),

                  Tooltip(
                    message: 'Leer la cantidad de elementos',

                    child: ElevatedButton.icon(
                      onPressed: () {
                        _ejecutarOrdenTactil('Leer');
                      },

                      icon: const Icon(Icons.volume_up),

                      label: const Text('Leer'),
                    ),
                  ),
                  Tooltip(
                    message: 'Escuchar las instrucciones',
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _ejecutarOrdenTactil('Ayuda');
                      },
                      icon: const Icon(Icons.help_outline),
                      label: const Text('Ayuda'),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  // Cierro los dos servicios cuando se sale de esta pantalla.
  @override
  void dispose() {
    unawaited(_reconocedorVoz.cancel());
    unawaited(_sintetizadorVoz.stop());

    super.dispose();
  }
}
