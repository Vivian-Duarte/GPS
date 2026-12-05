import 'package:material_ui/material_ui.dart';

import '../models/quadra.dart';
import '../services/api_exception.dart';
import '../services/quadra_service.dart';
import '../widgets/court_form_dialog.dart';

const _green = Color(0xFF153F35);
const _cream = Color(0xFFF4F0E6);

class OwnerDashboard extends StatefulWidget {
  const OwnerDashboard({
    required this.token,
    required this.quadraService,
    required this.onLogout,
    super.key,
  });

  final String token;
  final QuadraService quadraService;
  final VoidCallback onLogout;

  @override
  State<OwnerDashboard> createState() => _OwnerDashboardState();
}

class _OwnerDashboardState extends State<OwnerDashboard> {
  List<Quadra> _quadras = [];

  bool _loading = true;
  bool _changing = false;
  String? _error;

  bool get _busy => _loading || _changing;

  @override
  void initState() {
    super.initState();
    _loadCourts();
  }

  String _errorMessage(Object error) {
    if (error is ApiException) {
      if (error.statusCode == 401) {
        return 'Sessão inválida. Saia e entre novamente.';
      }

      if (error.statusCode == 403) {
        return 'Você não possui permissão para esta operação.';
      }

      return error.message;
    }

    return 'Não foi possível conectar ao servidor. Tente novamente.';
  }

  Future<void> _loadCourts() async {
    if (!mounted) return;

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final quadras = await widget.quadraService.listarQuadras(
        apenasAtivas: false,
        token: widget.token,
      );

      if (!mounted) return;

      setState(() {
        _quadras = quadras;
      });
    } catch (error) {
      if (!mounted) return;

      setState(() {
        _error = _errorMessage(error);
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _openCourtForm({Quadra? quadra}) async {
    if (_busy) return;

    var cadastrarOutra = true;

    while (cadastrarOutra) {
      if (!mounted) return;

      final result = await showDialog<Quadra>(
        context: context,
        barrierDismissible: false,
        builder: (context) {
          return CourtFormDialog(
            service: widget.quadraService,
            token: widget.token,
            quadra: quadra,
          );
        },
      );

      if (!mounted || result == null) return;

      await _loadCourts();

      if (!mounted) return;

      if (quadra != null) {
        _showMessage('Quadra atualizada com sucesso!');
        return;
      }

      cadastrarOutra =
          await showDialog<bool>(
            context: context,
            builder: (context) {
              return AlertDialog(
                title: const Text('Quadra cadastrada com sucesso!'),
                content: Text(
                  '${result.nome} foi cadastrada.\n\n'
                  'Deseja cadastrar outra quadra?',
                ),
                actions: [
                  TextButton(
                    onPressed: () {
                      Navigator.of(context).pop(false);
                    },
                    child: const Text('Não'),
                  ),
                  FilledButton(
                    onPressed: () {
                      Navigator.of(context).pop(true);
                    },
                    child: const Text('Sim'),
                  ),
                ],
              );
            },
          ) ??
          false;
    }
  }

  Future<void> _toggleCourt(Quadra quadra) async {
    if (_busy) return;

    final novaSituacao = !quadra.ativa;
    final acao = novaSituacao ? 'Ativar' : 'Desativar';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('$acao quadra'),
          content: Text(
            novaSituacao
                ? 'Deseja disponibilizar ${quadra.nome} '
                      'para novos agendamentos?'
                : 'Deseja indisponibilizar ${quadra.nome} '
                      'para novos agendamentos?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.of(context).pop(false);
              },
              child: const Text('Cancelar'),
            ),
            FilledButton(
              onPressed: () {
                Navigator.of(context).pop(true);
              },
              child: Text(acao),
            ),
          ],
        );
      },
    );

    if (!mounted || confirmed != true) return;

    setState(() {
      _changing = true;
    });

    try {
      await widget.quadraService.alterarDisponibilidade(
        token: widget.token,
        id: quadra.id,
        ativa: novaSituacao,
      );

      if (!mounted) return;

      await _loadCourts();

      if (!mounted) return;

      _showMessage(
        novaSituacao
            ? 'Quadra ativada com sucesso!'
            : 'Quadra desativada com sucesso!',
      );
    } catch (error) {
      if (!mounted) return;

      _showMessage(_errorMessage(error));
    } finally {
      if (mounted) {
        setState(() {
          _changing = false;
        });
      }
    }
  }

  Widget _summaryCard({
    required String label,
    required int value,
    required IconData icon,
  }) {
    return Card(
      color: Colors.white,
      child: SizedBox(
        width: 155,
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, color: _green),
              const SizedBox(height: 8),
              Text(label),
              const SizedBox(height: 4),
              Text(
                '$value',
                style: const TextStyle(
                  color: _green,
                  fontSize: 28,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _courtCard(Quadra quadra) {
    final valor = quadra.valorHora.toStringAsFixed(2).replaceAll('.', ',');

    return Card(
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    quadra.nome,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 19,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                Chip(
                  label: Text(quadra.ativa ? 'Ativa' : 'Inativa'),
                  backgroundColor: quadra.ativa
                      ? const Color(0xFFE0EDDF)
                      : const Color(0xFFFCE8E6),
                  labelStyle: TextStyle(
                    color: quadra.ativa ? _green : const Color(0xFFB3261E),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 8),
            Text('Tipo de piso: ${quadra.tipoPiso}'),
            const SizedBox(height: 6),
            Text('R\$ $valor por hora'),
            const SizedBox(height: 12),
            const Divider(),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy
                      ? null
                      : () => _openCourtForm(quadra: quadra),
                  icon: const Icon(Icons.edit_outlined),
                  label: const Text('Editar'),
                ),
                OutlinedButton.icon(
                  onPressed: _busy ? null : () => _toggleCourt(quadra),
                  icon: Icon(
                    quadra.ativa ? Icons.block : Icons.check_circle_outline,
                  ),
                  label: Text(quadra.ativa ? 'Desativar' : 'Ativar'),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCourts() {
    if (_loading) {
      return const Center(child: CircularProgressIndicator());
    }

    if (_error != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                size: 44,
                color: Color(0xFFB3261E),
              ),
              const SizedBox(height: 12),
              Text(_error!, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _changing ? null : _loadCourts,
                child: const Text('Tentar novamente'),
              ),
            ],
          ),
        ),
      );
    }

    final ativas = _quadras.where((q) => q.ativa).length;
    final inativas = _quadras.length - ativas;

    return Center(
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1100),
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            const Text(
              'Gerenciamento de quadras',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.bold,
                color: _green,
              ),
            ),
            const SizedBox(height: 8),
            const Text('Cadastre, edite e gerencie a disponibilidade.'),
            const SizedBox(height: 24),
            Wrap(
              spacing: 12,
              runSpacing: 12,
              children: [
                _summaryCard(
                  label: 'Total de quadras',
                  value: _quadras.length,
                  icon: Icons.sports_tennis,
                ),
                _summaryCard(
                  label: 'Quadras ativas',
                  value: ativas,
                  icon: Icons.check_circle_outline,
                ),
                _summaryCard(
                  label: 'Quadras inativas',
                  value: inativas,
                  icon: Icons.block,
                ),
              ],
            ),
            const SizedBox(height: 24),
            Wrap(
              alignment: WrapAlignment.end,
              spacing: 12,
              runSpacing: 8,
              children: [
                OutlinedButton.icon(
                  onPressed: _busy ? null : _loadCourts,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Atualizar'),
                ),
                FilledButton.icon(
                  onPressed: _busy ? null : () => _openCourtForm(),
                  style: FilledButton.styleFrom(
                    backgroundColor: _green,
                    foregroundColor: Colors.white,
                  ),
                  icon: const Icon(Icons.add),
                  label: const Text('Nova quadra'),
                ),
              ],
            ),
            const SizedBox(height: 16),
            if (_changing) const LinearProgressIndicator(),
            if (_quadras.isEmpty)
              const Card(
                color: Colors.white,
                child: Padding(
                  padding: EdgeInsets.all(32),
                  child: Text(
                    'Nenhuma quadra cadastrada.',
                    textAlign: TextAlign.center,
                  ),
                ),
              )
            else
              ..._quadras.map(_courtCard),
          ],
        ),
      ),
    );
  }

  Widget _placeholder({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 56, color: _green),
            const SizedBox(height: 16),
            Text(
              title,
              style: const TextStyle(
                color: _green,
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 8),
            Text(message, textAlign: TextAlign.center),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        backgroundColor: _cream,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          backgroundColor: _green,
          foregroundColor: Colors.white,
          title: const Text('Painel do proprietário'),
          actions: [
            TextButton.icon(
              onPressed: widget.onLogout,
              icon: const Icon(Icons.logout, color: Colors.white),
              label: const Text('Sair', style: TextStyle(color: Colors.white)),
            ),
            const SizedBox(width: 12),
          ],
          bottom: const TabBar(
            labelColor: Colors.white,
            unselectedLabelColor: Colors.white70,
            indicatorColor: Color(0xFFD8F04A),
            tabs: [
              Tab(icon: Icon(Icons.sports_tennis), text: 'Quadras'),
              Tab(icon: Icon(Icons.calendar_month), text: 'Agendamentos'),
              Tab(icon: Icon(Icons.bar_chart), text: 'Relatórios'),
            ],
          ),
        ),
        body: TabBarView(
          children: [
            _buildCourts(),
            _placeholder(
              icon: Icons.calendar_month,
              title: 'Agendamentos',
              message: 'Consulta de agendamentos em desenvolvimento.',
            ),
            _placeholder(
              icon: Icons.bar_chart,
              title: 'Relatórios',
              message: 'Relatórios de locações em desenvolvimento.',
            ),
          ],
        ),
      ),
    );
  }
}
