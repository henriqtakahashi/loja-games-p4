class Jogo {
  final String id;
  final String titulo;
  final String plataforma;
  final double preco;

  const Jogo({required this.id, required this.titulo,
    required this.plataforma, required this.preco});

  factory Jogo.fromJson(Map<String, dynamic> json) {
    final id = json['id'];
    if (id == null) throw const FormatException('Jogo sem identificador.');
    return Jogo(
      id: id.toString(),
      titulo: json['titulo'] as String,
      plataforma: json['plataforma'] as String,
      preco: (json['preco'] as num).toDouble(),
    );
  }
}
