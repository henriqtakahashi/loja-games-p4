import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'jogo.dart';

String get urlPadrao {
  const configurada = String.fromEnvironment('API_URL');
  if (configurada.isNotEmpty) return configurada;
  if (!kIsWeb && defaultTargetPlatform == TargetPlatform.android) {
    return 'http://10.0.2.2:3000/jogos';
  }
  return 'http://localhost:3000/jogos';
}

class ApiJogos {
  ApiJogos({http.Client? client, String? url})
      : _client = client ?? http.Client(),
        _url = (url ?? urlPadrao).replaceFirst(RegExp(r'/+$'), '');

  final http.Client _client;
  final String _url;
  static const _headers = {'Content-Type': 'application/json; charset=UTF-8'};
  static const _timeout = Duration(seconds: 12);

  Uri _uri([String? id]) => Uri.parse(
    id == null ? _url : '$_url/${Uri.encodeComponent(id)}',
  );

  void _verificar(http.Response resposta) {
    if (resposta.statusCode < 200 || resposta.statusCode >= 300) {
      throw Exception('API retornou HTTP ${resposta.statusCode}.');
    }
  }

  String _corpo(String titulo, String plataforma, double preco) => jsonEncode({
    'titulo': titulo, 'plataforma': plataforma, 'preco': preco,
  });

  Future<List<Jogo>> listar() async {
    final resposta = await _client.get(_uri()).timeout(_timeout);
    _verificar(resposta);
    final dados = jsonDecode(utf8.decode(resposta.bodyBytes)) as List;
    return dados.map((item) => Jogo.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> cadastrar(String titulo, String plataforma, double preco) async {
    final resposta = await _client.post(_uri(), headers: _headers,
      body: _corpo(titulo, plataforma, preco)).timeout(_timeout);
    _verificar(resposta);
  }

  Future<void> editar(String id, String titulo, String plataforma, double preco) async {
    final resposta = await _client.put(_uri(id), headers: _headers,
      body: _corpo(titulo, plataforma, preco)).timeout(_timeout);
    _verificar(resposta);
  }

  Future<void> excluir(String id) async {
    final resposta = await _client.delete(_uri(id)).timeout(_timeout);
    _verificar(resposta);
  }

  void fechar() => _client.close();
}
