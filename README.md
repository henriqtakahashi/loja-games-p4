# Loja de Games — Prova P4

**Disciplina:** CMP2304 — Tecnologia de Construção de Software I

Aplicativo Flutter de gerenciamento de jogos integrado à API REST. O servidor e o banco de dados são fornecidos pelo professor.

## Funcionalidades

- Listagem de jogos com título, plataforma e preço.
- Cadastro e edição com formulário validado.
- Exclusão com confirmação.
- Atualização da lista após cada operação.
- Indicadores de carregamento e mensagens de erro.

## Como executar

Requisitos: Flutter SDK (Dart 3.3 ou superior), Android SDK e emulador ou dispositivo; para iOS, macOS e Xcode. A API fornecida precisa estar em execução.

No terminal, dentro desta pasta, gere os arquivos nativos padrão do Flutter (não é necessário criar um servidor):

```sh
flutter create --platforms=android,ios,web --project-name loja_games .
flutter pub get
flutter run
```

O comando `flutter create` sem `--overwrite` deve preservar os arquivos existentes. O manifesto Android incluído contém permissão de internet e permite HTTP local. Caso o manifesto seja substituído, confirme em `android/app/src/main/AndroidManifest.xml` que há `<uses-permission android:name="android.permission.INTERNET" />` antes de `<application>` e `android:usesCleartextTraffic="true"` no elemento `<application>`.

Se o Flutter criar `test/widget_test.dart` com o teste de contador do projeto padrão, remova apenas esse arquivo de exemplo, pois o teste deste projeto está em `test/api_jogos_test.dart`.

## Endereço da API

| Ambiente | URL |
|---|---|
| Emulador Android | `http://10.0.2.2:3000/jogos` |
| Simulador iOS | `http://localhost:3000/jogos` |
| Web no computador da API | `http://localhost:3000/jogos` |

Em um celular físico, use o endereço IP do computador onde está a API (exemplo, substitua pelo IP real):

```sh
flutter run --dart-define=API_URL=http://192.168.1.100:3000/jogos
```

O celular e o computador devem estar na mesma rede, com a porta 3000 acessível. A API deve aceitar conexões externas quando utilizada em dispositivo físico.

Para iOS, após gerar a plataforma, adicione ao dicionário principal de `ios/Runner/Info.plist`, caso o HTTP local esteja bloqueado pela segurança do iOS:

```xml
<key>NSAppTransportSecurity</key>
<dict>
    <key>NSAllowsArbitraryLoads</key>
    <true/>
</dict>
<key>NSLocalNetworkUsageDescription</key>
<string>Conectar à API de jogos na rede local.</string>
```

A liberação de HTTP é destinada a este ambiente local de avaliação, não a produção. Para web, a API precisa permitir as requisições do navegador (CORS).

## Contrato REST

| Método | Rota | Operação |
|---|---|---|
| GET | `/jogos` | Listar |
| POST | `/jogos` | Cadastrar |
| PUT | `/jogos/:id` | Editar |
| DELETE | `/jogos/:id` | Excluir |

Corpo de POST e PUT:

```json
{"titulo":"Tekken 8","plataforma":"PS5","preco":199.90}
```

O ID é gerado pela API e utilizado na edição e exclusão. Os preços são enviados como números, não como texto.

## Organização

- `lib/main.dart`: interface, formulários, validação e atualização da listagem.
- `lib/jogo.dart`: modelo do jogo e leitura do JSON.
- `lib/api_jogos.dart`: comunicação HTTP com a API.
- `pubspec.yaml`: dependências do Flutter.
- `test/api_jogos_test.dart`: testes do contrato HTTP com cliente simulado.

## Verificação

```sh
flutter analyze
flutter test test/api_jogos_test.dart
```

Para testar a integração real, execute o aplicativo com a API do professor, cadastre um jogo, confira a lista, altere os dados e exclua o registro após confirmação.
