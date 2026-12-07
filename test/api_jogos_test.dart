import 'dart:convert';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:loja_games/api_jogos.dart';

void main() {
  test('GET converte registros e mantém o ID', () async {
    final api = ApiJogos(url: 'http://localhost:3000/jogos', client: MockClient((req) async {
      expect(req.method, 'GET');
      return http.Response(jsonEncode([{'id': 7, 'titulo': 'Tekken 8', 'plataforma': 'PS5', 'preco': 199}]), 200);
    }));
    final jogos = await api.listar();
    expect(jogos.single.id, '7');
    expect(jogos.single.preco, 199.0);
    api.fechar();
  });
  test('POST, PUT e DELETE seguem o contrato REST', () async {
    final metodos = <String>[];
    final api = ApiJogos(url: 'http://localhost:3000/jogos', client: MockClient((req) async {
      metodos.add(req.method);
      expect(req.url.path, req.method == 'POST' ? '/jogos' : '/jogos/7');
      if (req.method != 'DELETE') {
        expect(jsonDecode(req.body), {'titulo': 'Tekken 8', 'plataforma': 'PS5', 'preco': 199.9});
      }
      return http.Response('', req.method == 'POST' ? 201 : 204);
    }));
    await api.cadastrar('Tekken 8', 'PS5', 199.9);
    await api.editar('7', 'Tekken 8', 'PS5', 199.9);
    await api.excluir('7');
    expect(metodos, ['POST', 'PUT', 'DELETE']);
    api.fechar();
  });
  test('Erros HTTP são informados', () async {
    final api = ApiJogos(url: 'http://localhost:3000/jogos', client: MockClient((_) async => http.Response('erro', 500)));
    await expectLater(api.listar(), throwsA(isA<Exception>()));
    api.fechar();
  });
}
