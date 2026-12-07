import 'package:flutter/material.dart';
import 'api_jogos.dart';
import 'jogo.dart';

void main() => runApp(const LojaGames());

class LojaGames extends StatelessWidget {
  const LojaGames({super.key});

  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'Loja de Games',
    theme: ThemeData(colorSchemeSeed: Colors.indigo, useMaterial3: true),
    home: const TelaJogos(),
  );
}

class TelaJogos extends StatefulWidget {
  const TelaJogos({super.key});
  @override
  State<TelaJogos> createState() => _TelaJogosState();
}

class _TelaJogosState extends State<TelaJogos> {
  final _api = ApiJogos();
  List<Jogo> _jogos = [];
  bool _carregando = true;
  bool _ocupado = false;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _listar();
  }

  @override
  void dispose() {
    _api.fechar();
    super.dispose();
  }

  Future<void> _listar() async {
    if (!mounted) return;
    setState(() { _carregando = true; _erro = null; });
    try {
      final jogos = await _api.listar();
      if (mounted) setState(() => _jogos = jogos);
    } catch (e) {
      if (mounted) setState(() => _erro = 'Não foi possível carregar os jogos. $e');
    } finally {
      if (mounted) setState(() => _carregando = false);
    }
  }

  void _mensagem(String texto) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(texto)));
  }

  Future<void> _abrirFormulario([Jogo? jogo]) async {
    final salvou = await Navigator.of(context).push<bool>(MaterialPageRoute(
      builder: (_) => TelaFormulario(api: _api, jogo: jogo),
    ));
    if (!mounted || salvou != true) return;
    _mensagem(jogo == null ? 'Jogo cadastrado!' : 'Jogo atualizado!');
    await _listar();
  }

  Future<void> _excluir(Jogo jogo) async {
    final confirmar = await showDialog<bool>(context: context, builder: (ctx) => AlertDialog(
      title: const Text('Excluir jogo?'),
      content: Text('Deseja excluir ${jogo.titulo}?'),
      actions: [
        TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
        FilledButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Excluir')),
      ],
    ));
    if (!mounted || confirmar != true) return;
    setState(() => _ocupado = true);
    try {
      await _api.excluir(jogo.id);
      if (!mounted) return;
      _mensagem('Jogo excluído!');
      await _listar();
    } catch (e) {
      _mensagem('Erro ao excluir: $e');
    } finally {
      if (mounted) setState(() => _ocupado = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final bloqueado = _carregando || _ocupado;
    return Scaffold(
      appBar: AppBar(title: const Text('Loja de Games'), actions: [
        IconButton(tooltip: 'Atualizar', onPressed: bloqueado ? null : _listar,
          icon: const Icon(Icons.refresh)),
      ]),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: bloqueado ? null : () => _abrirFormulario(),
        icon: const Icon(Icons.add), label: const Text('Novo jogo'),
      ),
      body: _carregando ? const Center(child: CircularProgressIndicator())
        : _erro != null ? Center(child: Padding(padding: const EdgeInsets.all(24),
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            const Icon(Icons.cloud_off, size: 48),
            const SizedBox(height: 12), Text(_erro!, textAlign: TextAlign.center),
            const SizedBox(height: 12),
            FilledButton(onPressed: bloqueado ? null : _listar, child: const Text('Tentar novamente')),
          ])))
        : RefreshIndicator(onRefresh: _listar, child: ListView.builder(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(12, 8, 12, 90),
          itemCount: _jogos.isEmpty ? 1 : _jogos.length,
          itemBuilder: (context, i) {
            if (_jogos.isEmpty) return const Padding(padding: EdgeInsets.all(32),
              child: Center(child: Text('Nenhum jogo cadastrado.')));
            final jogo = _jogos[i];
            return Card(child: ListTile(
              leading: const Icon(Icons.sports_esports),
              title: Text(jogo.titulo),
              subtitle: Text('${jogo.plataforma}\nR\$ ${jogo.preco.toStringAsFixed(2).replaceAll('.', ',')}'),
              isThreeLine: true,
              trailing: Row(mainAxisSize: MainAxisSize.min, children: [
                IconButton(tooltip: 'Editar', icon: const Icon(Icons.edit),
                  onPressed: bloqueado ? null : () => _abrirFormulario(jogo)),
                IconButton(tooltip: 'Excluir', icon: const Icon(Icons.delete_outline),
                  onPressed: bloqueado ? null : () => _excluir(jogo)),
              ]),
            ));
          },
        )),
    );
  }
}

class TelaFormulario extends StatefulWidget {
  const TelaFormulario({super.key, required this.api, this.jogo});
  final ApiJogos api;
  final Jogo? jogo;
  @override
  State<TelaFormulario> createState() => _TelaFormularioState();
}

class _TelaFormularioState extends State<TelaFormulario> {
  final _form = GlobalKey<FormState>();
  late final TextEditingController _titulo, _plataforma, _preco;
  bool _salvando = false;

  @override
  void initState() {
    super.initState();
    final jogo = widget.jogo;
    _titulo = TextEditingController(text: jogo?.titulo ?? '');
    _plataforma = TextEditingController(text: jogo?.plataforma ?? '');
    _preco = TextEditingController(text: jogo?.preco.toString() ?? '');
  }

  @override
  void dispose() {
    _titulo.dispose(); _plataforma.dispose(); _preco.dispose();
    super.dispose();
  }

  String? _obrigatorio(String? valor) => (valor ?? '').trim().isEmpty ? 'Campo obrigatório' : null;
  double? _lerPreco(String? valor) => double.tryParse((valor ?? '').trim().replaceAll(',', '.'));

  Future<void> _salvar() async {
    if (_salvando || !_form.currentState!.validate()) return;
    setState(() => _salvando = true);
    final titulo = _titulo.text.trim();
    final plataforma = _plataforma.text.trim();
    final preco = _lerPreco(_preco.text)!;
    try {
      if (widget.jogo == null) {
        await widget.api.cadastrar(titulo, plataforma, preco);
      } else {
        await widget.api.editar(widget.jogo!.id, titulo, plataforma, preco);
      }
      if (mounted) Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Erro ao salvar: $e')));
    } finally {
      if (mounted) setState(() => _salvando = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_salvando,
    child: Scaffold(
      appBar: AppBar(title: Text(widget.jogo == null ? 'Cadastrar jogo' : 'Editar jogo')),
      body: Form(key: _form, child: ListView(padding: const EdgeInsets.all(20), children: [
        TextFormField(controller: _titulo, enabled: !_salvando, validator: _obrigatorio,
          decoration: const InputDecoration(labelText: 'Título', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        TextFormField(controller: _plataforma, enabled: !_salvando, validator: _obrigatorio,
          decoration: const InputDecoration(labelText: 'Plataforma', border: OutlineInputBorder())),
        const SizedBox(height: 16),
        TextFormField(controller: _preco, enabled: !_salvando,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          decoration: const InputDecoration(labelText: 'Preço', prefixText: 'R\$ ', border: OutlineInputBorder()),
          validator: (valor) {
            final p = _lerPreco(valor);
            return p == null || !p.isFinite || p < 0 ? 'Informe um preço válido' : null;
          }),
        const SizedBox(height: 24),
        FilledButton.icon(onPressed: _salvando ? null : _salvar,
          icon: _salvando ? const SizedBox(width: 18, height: 18, child: CircularProgressIndicator(strokeWidth: 2))
            : const Icon(Icons.save),
          label: Text(_salvando ? 'Salvando...' : 'Salvar jogo')),
      ])),
    ),
  );
}
