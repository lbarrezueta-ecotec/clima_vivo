import 'package:material_ui/material_ui.dart';

/// Campo de busqueda con validacion.
///
/// Cumple el requisito de formulario: usa `Form` y `TextFormField` con tres
/// reglas de validacion (obligatorio, longitud minima y solo caracteres de
/// nombre de lugar). El boton de buscar solo envia la consulta si las tres
/// reglas pasan.
class SearchField extends StatefulWidget {
  const SearchField({
    super.key,
    required this.onSubmit,
    this.controller,
    this.initialValue = '',
    this.isBusy = false,
  });

  /// Se llama con el texto ya validado y sin espacios sobrantes.
  final ValueChanged<String> onSubmit;

  /// Controlador externo, para que las sugerencias puedan llenar el campo.
  final TextEditingController? controller;

  final String initialValue;

  /// Deshabilita el boton mientras hay una busqueda en curso.
  final bool isBusy;

  @override
  State<SearchField> createState() => _SearchFieldState();
}

class _SearchFieldState extends State<SearchField> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _ownController =
      TextEditingController(text: widget.initialValue);

  /// Se usa el controlador externo si la pantalla necesita escribir en el campo.
  TextEditingController get _controller =>
      widget.controller ?? _ownController;

  /// Minimo de caracteres para que valga la pena consultar la API.
  static const int _minLength = 2;

  @override
  void dispose() {
    _ownController.dispose();
    super.dispose();
  }

  void _submit() {
    final bool isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;
    widget.onSubmit(_controller.text.trim());
  }

  /// Reglas de validacion del campo.
  String? _validate(String? raw) {
    final String value = (raw ?? '').trim();

    if (value.isEmpty) {
      return 'Escribe el nombre de una ciudad.';
    }
    if (value.length < _minLength) {
      return 'Usa al menos $_minLength letras.';
    }
    // Se aceptan letras (con tildes y ñ), espacios, guiones y apostrofos.
    // Los numeros y simbolos suelen producir busquedas sin resultados.
    final RegExp allowed = RegExp(r"^[a-zA-ZáéíóúÁÉÍÓÚñÑüÜ\s'\-]+$");
    if (!allowed.hasMatch(value)) {
      return 'Solo se permiten letras, espacios y guiones.';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Form(
      key: _formKey,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Expanded(
            child: TextFormField(
              controller: _controller,
              textInputAction: TextInputAction.search,
              autocorrect: false,
              autovalidateMode: AutovalidateMode.onUserInteraction,
              onFieldSubmitted: (_) => _submit(),
              validator: _validate,
              decoration: const InputDecoration(
                hintText: 'Quito, Madrid, Tokio...',
                prefixIcon: Icon(Icons.search_rounded),
                labelText: 'Buscar ciudad',
              ),
            ),
          ),
          const SizedBox(width: 10),
          SizedBox(
            height: 56,
            child: FilledButton(
              onPressed: widget.isBusy ? null : _submit,
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(horizontal: 20),
              ),
              child: widget.isBusy
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Icon(Icons.arrow_forward_rounded),
            ),
          ),
        ],
      ),
    );
  }
}
