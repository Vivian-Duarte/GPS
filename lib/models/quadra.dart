class Quadra {
  const Quadra({
    required this.id,
    required this.nome,
    required this.tipoPiso,
    required this.valorHora,
    required this.ativa,
  });

  final int id;
  final String nome;
  final String tipoPiso;
  final double valorHora;
  final bool ativa;

  factory Quadra.fromJson(Map<String, dynamic> json) {
    final valor = double.tryParse(json['valor_hora'].toString());

    if (valor == null) {
      throw const FormatException('Valor da hora inválido.');
    }

    return Quadra(
      id: json['id'] as int,
      nome: json['nome'] as String,
      tipoPiso: json['tipo_piso'] as String,
      valorHora: valor,
      ativa: json['ativa'] as bool,
    );
  }
}
