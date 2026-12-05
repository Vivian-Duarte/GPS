import 'package:material_ui/material_ui.dart';

class BookingFormDialog extends StatefulWidget {
  const BookingFormDialog({
    required this.courtName,
    required this.dateLabel,
    required this.selectedTime,
    super.key,
  });

  final String courtName;
  final String dateLabel;
  final String selectedTime;

  @override
  State<BookingFormDialog> createState() => _BookingFormDialogState();
}

class _BookingFormDialogState extends State<BookingFormDialog> {
  final _formKey = GlobalKey<FormState>();

  final _nomeController = TextEditingController();
  final _telefoneController = TextEditingController();

  @override
  void dispose() {
    _nomeController.dispose();
    _telefoneController.dispose();
    super.dispose();
  }

  void _enviarFormulario() {
    if (!_formKey.currentState!.validate()) return;

    Navigator.of(context).pop({
      'nome': _nomeController.text.trim().replaceAll(RegExp(r'\s+'), ' '),
      'telefone': _telefoneController.text.replaceAll(RegExp(r'\D'), ''),
    });
  }

  @override
  Widget build(BuildContext context) {
    final maxHeight = MediaQuery.sizeOf(context).height * 0.55;

    return AlertDialog(
      title: const Text('Dados para reserva'),
      content: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: 380, maxHeight: maxHeight),
        child: SingleChildScrollView(
          child: Form(
            key: _formKey,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  '${widget.courtName} • '
                  '${widget.dateLabel} • '
                  '${widget.selectedTime}',
                  softWrap: true,
                ),

                const SizedBox(height: 20),

                TextFormField(
                  controller: _nomeController,
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  decoration: const InputDecoration(
                    labelText: 'Nome completo',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final nome = (value ?? '').trim();

                    if (nome.isEmpty) {
                      return 'Informe seu nome completo.';
                    }

                    final partes = nome.split(RegExp(r'\s+'));

                    if (partes.length < 2) {
                      return 'Informe seu nome e sobrenome.';
                    }

                    if (RegExp(r'\d').hasMatch(nome)) {
                      return 'O nome não deve conter números.';
                    }

                    return null;
                  },
                ),

                const SizedBox(height: 16),

                TextFormField(
                  controller: _telefoneController,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  decoration: const InputDecoration(
                    labelText: 'Telefone com DDD',
                    hintText: '31999999999',
                    border: OutlineInputBorder(),
                  ),
                  validator: (value) {
                    final telefone = (value ?? '').replaceAll(
                      RegExp(r'\D'),
                      '',
                    );

                    if (telefone.length < 10 || telefone.length > 11) {
                      return 'Informe um telefone válido com DDD.';
                    }

                    return null;
                  },
                  onFieldSubmitted: (_) => _enviarFormulario(),
                ),
              ],
            ),
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancelar'),
        ),
        FilledButton(
          onPressed: _enviarFormulario,
          child: const Text('Enviar reserva'),
        ),
      ],
    );
  }
}
