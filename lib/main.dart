// ============================================================================
// Práctica RA2_1_Ac1 - Formularios y navegación en Flutter
//
// Qué hace esta app:
//   1. Pantalla 1 (FormularioPage): formulario con Nombre, Correo,
//      Checkbox de términos y DropdownButton de ciudad.
//   2. Al pulsar "Enviar" se valida el formulario y se navega a la
//      Pantalla 2 (ResumenPage), pasándole los datos.
//   3. La Pantalla 2 devuelve un texto a la Pantalla 1 al cerrarse
//      (Navigator.pop con un valor), y la Pantalla 1 lo muestra.
// ============================================================================

import 'package:flutter/material.dart';

/// Punto de entrada de la aplicación: arranca el widget raíz.
void main() {
  runApp(const MyApp());
}

/// Widget raíz. Configura el tema y cuál es la primera pantalla.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Formularis i Navegació',
      debugShowCheckedModeBanner: false, // quita la etiqueta "DEBUG"
      theme: ThemeData(
        colorSchemeSeed: Colors.indigo, // genera toda la paleta a partir de un color
        useMaterial3: true,
      ),
      home: const FormularioPage(), // pantalla inicial
    );
  }
}

// ============================================================================
// PANTALLA 1: Formulario
// ============================================================================

/// Es un StatefulWidget porque sus datos cambian (checkbox, desplegable,
/// resultado devuelto) y la pantalla tiene que redibujarse.
class FormularioPage extends StatefulWidget {
  const FormularioPage({super.key});

  @override
  State<FormularioPage> createState() => _FormularioPageState();
}

class _FormularioPageState extends State<FormularioPage> {
  /// Clave que identifica el Form. Sirve para llamar a validate()
  /// y comprobar todos los campos de golpe.
  final _formKey = GlobalKey<FormState>();

  /// Controladores: guardan el texto escrito en cada campo.
  final _nomController = TextEditingController();
  final _correuController = TextEditingController();

  /// Estado del Checkbox (empieza desmarcado).
  bool _acceptaTermes = false;

  /// Opción elegida en el desplegable. Es nullable (String?) porque
  /// al principio no hay ninguna seleccionada.
  String? _ciutatSeleccionada;

  /// Lista predefinida de opciones del DropdownButton.
  final List<String> _ciutats = const [
    'Barcelona',
    'Girona',
    'Lleida',
    'Tarragona',
    'Sabadell',
  ];

  /// Texto devuelto por la Pantalla 2. Null = todavía no ha devuelto nada.
  String? _resultatRetornat;

  /// Al destruir la pantalla liberamos los controladores para no
  /// dejar memoria ocupada.
  @override
  void dispose() {
    _nomController.dispose();
    _correuController.dispose();
    super.dispose();
  }

  /// Comprueba que el texto tiene forma de correo (algo@algo.algo).
  bool _esCorreuValid(String correu) {
    return RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(correu);
  }

  /// Muestra un mensaje breve en la parte de abajo de la pantalla.
  void _mostrarMissatge(String text) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  /// Se ejecuta al pulsar "Enviar".
  /// Es async porque tiene que ESPERAR (await) a que la Pantalla 2 se cierre
  /// para recoger el valor que devuelve.
  Future<void> _enviarFormulari() async {
    // 1) Valida los TextFormField (ejecuta cada "validator").
    //    Si alguno devuelve un texto de error, validate() da false.
    if (!_formKey.currentState!.validate()) return;

    // 2) El desplegable y el checkbox los validamos a mano.
    if (_ciutatSeleccionada == null) {
      _mostrarMissatge('Selecciona una ciutat');
      return;
    }
    if (!_acceptaTermes) {
      _mostrarMissatge('Has d\'acceptar els termes i condicions');
      return;
    }

    // 3) Navegamos a la Pantalla 2 pasándole los datos por el constructor.
    //    Navigator.push devuelve un Future que se completa cuando la
    //    Pantalla 2 hace Navigator.pop(context, valor).
    final String? resultat = await Navigator.push<String>(
      context,
      MaterialPageRoute(
        builder: (context) => ResumenPage(
          nom: _nomController.text.trim(),
          correu: _correuController.text.trim(),
          ciutat: _ciutatSeleccionada!,
        ),
      ),
    );

    // 4) Tras el await, comprobamos que la pantalla sigue existiendo
    //    antes de usar setState o context.
    if (!mounted) return;

    // 5) Guardamos el valor devuelto y redibujamos la pantalla.
    //    Si el usuario volvió con la flecha del sistema, resultat es null.
    setState(() {
      _resultatRetornat = resultat ?? 'Has tornat sense confirmar ni cancel·lar';
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Formulari d\'inscripció')),
      // SingleChildScrollView: permite hacer scroll si el teclado tapa campos.
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey, // conecta el Form con la clave para validarlo
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // ---------- Campo: Nombre ----------
              TextFormField(
                key: const Key('campNom'),
                controller: _nomController,
                decoration: const InputDecoration(
                  labelText: 'Nom',
                  prefixIcon: Icon(Icons.person),
                  border: OutlineInputBorder(),
                ),
                textInputAction: TextInputAction.next, // botón "siguiente" del teclado
                // validator: devuelve un texto de error, o null si es correcto.
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Escriu el teu nom';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ---------- Campo: Correo ----------
              TextFormField(
                key: const Key('campCorreu'),
                controller: _correuController,
                decoration: const InputDecoration(
                  labelText: 'Correu electrònic',
                  prefixIcon: Icon(Icons.email),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress, // teclado con @
                validator: (valor) {
                  if (valor == null || valor.trim().isEmpty) {
                    return 'Escriu el teu correu';
                  }
                  if (!_esCorreuValid(valor.trim())) {
                    return 'El correu no és vàlid';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),

              // ---------- DropdownButton: Ciudad ----------
              // InputDecorator solo da el marco y la etiqueta, igual que los
              // campos de texto; el control de selección es el DropdownButton.
              InputDecorator(
                decoration: const InputDecoration(
                  labelText: 'Ciutat',
                  prefixIcon: Icon(Icons.location_city),
                  border: OutlineInputBorder(),
                ),
                child: DropdownButtonHideUnderline(
                  child: DropdownButton<String>(
                    key: const Key('dropdownCiutat'),
                    value: _ciutatSeleccionada, // opción mostrada ahora
                    hint: const Text('Selecciona una ciutat'),
                    isExpanded: true, // ocupa todo el ancho
                    isDense: true,
                    // Convertimos cada String de la lista en una opción del menú.
                    items: _ciutats
                        .map((ciutat) => DropdownMenuItem<String>(
                              value: ciutat,
                              child: Text(ciutat),
                            ))
                        .toList(),
                    // Al elegir una opción, guardamos el valor y redibujamos.
                    onChanged: (nova) {
                      setState(() => _ciutatSeleccionada = nova);
                    },
                  ),
                ),
              ),
              const SizedBox(height: 8),

              // ---------- Checkbox: Términos ----------
              // CheckboxListTile = Checkbox + texto, y se puede pulsar toda la fila.
              CheckboxListTile(
                key: const Key('checkTermes'),
                value: _acceptaTermes,
                title: const Text('Accepto els termes i condicions'),
                controlAffinity: ListTileControlAffinity.leading, // casilla a la izquierda
                contentPadding: EdgeInsets.zero,
                // onChanged recibe bool? (puede ser null), por eso "?? false".
                onChanged: (valor) {
                  setState(() => _acceptaTermes = valor ?? false);
                },
              ),
              const SizedBox(height: 16),

              // ---------- Botón Enviar ----------
              FilledButton.icon(
                key: const Key('botoEnviar'),
                onPressed: _enviarFormulari,
                icon: const Icon(Icons.send),
                label: const Text('Enviar'),
              ),
              const SizedBox(height: 24),

              // ---------- Resultado devuelto por la Pantalla 2 ----------
              // Solo se dibuja si ya hay un valor devuelto (if dentro de la lista).
              if (_resultatRetornat != null)
                Card(
                  child: ListTile(
                    leading: const Icon(Icons.reply),
                    title: const Text('Valor retornat per la segona pantalla'),
                    subtitle: Text(
                      _resultatRetornat!,
                      key: const Key('textResultat'),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// PANTALLA 2: Resumen
// ============================================================================

/// Recibe los datos por el constructor (paso de datos hacia delante).
/// Es StatelessWidget porque no cambia nada dentro de ella.
class ResumenPage extends StatelessWidget {
  const ResumenPage({
    super.key,
    required this.nom,
    required this.correu,
    required this.ciutat,
  });

  final String nom;
  final String correu;
  final String ciutat;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Resum de les dades')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // Mostramos los datos recibidos de la Pantalla 1.
            Card(
              child: Column(
                children: [
                  ListTile(leading: const Icon(Icons.person), title: const Text('Nom'), subtitle: Text(nom)),
                  ListTile(leading: const Icon(Icons.email), title: const Text('Correu'), subtitle: Text(correu)),
                  ListTile(leading: const Icon(Icons.location_city), title: const Text('Ciutat'), subtitle: Text(ciutat)),
                ],
              ),
            ),
            const SizedBox(height: 24),

            // Navigator.pop(context, valor) cierra esta pantalla y DEVUELVE
            // "valor" a quien hizo el Navigator.push (la Pantalla 1).
            FilledButton.icon(
              key: const Key('botoConfirmar'),
              onPressed: () => Navigator.pop(context, 'Inscripció confirmada per a $nom ($ciutat)'),
              icon: const Icon(Icons.check),
              label: const Text('Confirmar'),
            ),
            const SizedBox(height: 12),
            OutlinedButton.icon(
              key: const Key('botoCancellar'),
              onPressed: () => Navigator.pop(context, 'Inscripció cancel·lada'),
              icon: const Icon(Icons.close),
              label: const Text('Cancel·lar'),
            ),
          ],
        ),
      ),
    );
  }
}
