import 'package:material_ui/material_ui.dart';

import '../models/quadra.dart';
import '../services/api_exception.dart';
import '../services/quadra_service.dart';

class CourtFormDialog extends StatefulWidget {
  const CourtFormDialog({
    required this.service,
    required this.token,
    this.quadra,
    super.key,
  });

  final QuadraService service;
  final String token;
  final Quadra? quadra;

  @override
  State<CourtFormDialog> createState() => _CourtFormDialogState();
}

class _CourtFormDialogState extends State<CourtFormDialog> {
  final _formKey = GlobalKey<FormState>();

  late final TextEditingController _nomeController;
  late final TextEditingController _pisoController;
  late final TextEditingController _valorController;

  late bool _ativa;

  bool _saving = false;
  String? _error;

  bool get _editing => widget.quadra != null;

  @override
  void initState() {
    super.initState();

    final quadra = widget.quadra;

    _nomeController = TextEditingController(text: quadra?.nome ?? '');

    _pisoController = TextEditingController(text: quadra?.tipoPiso ?? '');

    _valorController = TextEditingController(
      text: quadra?.valorHora.toStringAsFixed(2).replaceAll('.', ',') ?? '',
    );

    _ativa = quadra?.ativa ?? true;
  }

  @override
  void dispose() {
    _nomeController.dispose();
    _pisoController.dispose();
    _valorController.dispose();

    super.dispose();
  }

  double? _parseValor(String value) {
    return double.tryParse(value.trim().replaceAll(',', '.'));
  }

  Future<void> _save() async {
    if (_saving) return;

    if (!_formKey.currentState!.validate()) return;

    setState(() {
      _saving = true;
      _error = null;
    });

    try {
      final nome = _nomeController.text.trim();
      final piso = _pisoController.text.trim();
      final valor = _parseValor(_valorController.text)!;

      final Quadra quadra;

      if (_editing) {
        quadra = await widget.service.atualizarQuadra(
          token: widget.token,
          id: widget.quadra!.id,
          nome: nome,
          tipoPiso: piso,
          valorHora: valor,
          ativa: _ativa,
        );
      } else {
        quadra = await widget.service.criarQuadra(
          token: widget.token,
          nome: nome,
          tipoPiso: piso,
          valorHora: valor,
          ativa: _ativa,
        );
      }

      if (!mounted) return;

      Navigator.of(context).pop(quadra);
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = error is ApiException
            ? error.statusCode == 401
                  ? 'Sessão inválida. Entre novamente.'
                  : error.message
            : 'Não foi possível salvar a quadra. Tente novamente.';
      });
    } finally {
      if (mounted) {
        setState(() {
          _saving = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_saving,
      child: AlertDialog(
        backgroundColor: const Color(0xFFF8F5ED),
        title: Text(_editing ? 'Editar quadra' : 'Cadastrar quadra'),
        content: SizedBox(
          width: 440,
          child: SingleChildScrollView(
            child: Form(
              key: _formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TextFormField(
                    controller: _nomeController,
                    enabled: !_saving,
                    maxLength: 100,
                    decoration: const InputDecoration(
                      labelText: 'Nome da quadra',
                      hintText: 'Ex.: Quadra Central',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Informe o nome da quadra.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _pisoController,
                    enabled: !_saving,
                    maxLength: 50,
                    decoration: const InputDecoration(
                      labelText: 'Tipo de piso',
                      hintText: 'Ex.: Saibro',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      if ((value ?? '').trim().isEmpty) {
                        return 'Informe o tipo de piso.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: _valorController,
                    enabled: !_saving,
                    keyboardType: const TextInputType.numberWithOptions(
                      decimal: true,
                    ),
                    decoration: const InputDecoration(
                      labelText: 'Valor por hora',
                      prefixText: 'R\$ ',
                      hintText: '100,00',
                      border: OutlineInputBorder(),
                    ),
                    validator: (value) {
                      final texto = (value ?? '').trim();

                      final formatoValido = RegExp(r'^\d{1,6}([,.]\d{1,2})?$')
                          .hasMatch(texto);

                      final valor = _parseValor(texto);

                      if (!formatoValido ||
                          valor == null ||
                          !valor.isFinite ||
                          valor <= 0 ||
                          valor > 999999.99) {
                        return 'Informe um valor positivo válido.';
                      }

                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  SwitchListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text('Quadra ativa'),
                    subtitle: const Text('Disponível para novos agendamentos'),
                    value: _ativa,
                    onChanged: _saving
                        ? null
                        : (value) {
                            setState(() {
                              _ativa = value;
                            });
                          },
                  ),
                  if (_error != null) ...[
                    const SizedBox(height: 12),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(12),
                      color: const Color(0xFFFCE8E6),
                      child: Text(
                        _error!,
                        style: const TextStyle(color: Color(0xFFB3261E)),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: _saving ? null : () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          FilledButton(
            onPressed: _saving ? null : _save,
            style: FilledButton.styleFrom(
              backgroundColor: const Color(0xFF153F35),
              foregroundColor: Colors.white,
            ),
            child: _saving
                ? const SizedBox(
                    width: 20,
                    height: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                : Text(_editing ? 'Salvar alterações' : 'Cadastrar'),
          ),
        ],
      ),
    );
  }
}
