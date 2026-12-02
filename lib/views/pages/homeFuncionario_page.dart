import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frontend/data/session/session_store.dart';
import 'package:frontend/models/pedido.dart';
import 'package:frontend/views/widgets/slideButton.dart';
import 'package:frontend/views/pages/preparacaoPedido_page.dart';
import 'package:frontend/views/widgets/logoutButton.dart';
import 'package:http/http.dart' as http;

class HomeFuncionarioPage extends StatefulWidget {
  const HomeFuncionarioPage({super.key});

  @override
  State<HomeFuncionarioPage> createState() => _HomeFuncionarioPageState();
}

class _HomeFuncionarioPageState extends State<HomeFuncionarioPage> {
  static const String _baseUrl = 'http://localhost:3000/api/v1';

  List<Pedido> _pedidos = [];
  bool _carregando = true;
  String? _erro;

  @override
  void initState() {
    super.initState();
    _buscarPedidos();
  }

  Future<void> _buscarPedidos() async {
    setState(() {
      _carregando = true;
      _erro = null;
    });

    try {
      final token = SessionStore.current?.token.trim() ?? '';

      final response = await http.get(
        Uri.parse('$_baseUrl/departure'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 400 || response.statusCode == 404) {
        if (mounted) {
          setState(() {
            _pedidos = [];
            _carregando = false;
          });
        }
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Erro ao carregar pedidos (${response.statusCode})');
      }

      if (response.body.trim().isEmpty) {
        _pedidos = [];
      } else {
        final decoded = jsonDecode(response.body);

        final List<dynamic> listaBruta;

        if (decoded is List) {
          listaBruta = decoded;
        } else if (decoded is Map) {
          final candidato =
              decoded['data'] ??
              decoded['departures'] ??
              decoded['pedidos'] ??
              decoded['items'];

          listaBruta = candidato is List ? candidato : [];
        } else {
          listaBruta = [];
        }

        _pedidos = listaBruta
            .whereType<Map>()
            .map((item) => Pedido.fromJson(Map<String, dynamic>.from(item)))
            .where((pedido) {
              final status = pedido.status.trim().toLowerCase();

              return status == 'aprovado' || status == 'approved';
            })
            .toList();
      }
    } catch (e) {
      _erro = e.toString().replaceFirst('Exception: ', '');
    }

    if (mounted) {
      setState(() {
        _carregando = false;
      });
    }
  }

  Future<void> _abrirPreparacao(Pedido pedido) async {
    try {
      final token = SessionStore.current?.token.trim() ?? '';
      final id = pedido.id?.trim() ?? '';

      if (id.isEmpty) {
        throw Exception('ID do pedido não encontrado.');
      }

      final response = await http.put(
        Uri.parse('$_baseUrl/departure/$id'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': 'em preparo'}),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Erro ao iniciar preparação.');
      }

      if (!mounted) return;

      final resultado = await Navigator.push<bool>(
        context,
        MaterialPageRoute(
          builder: (context) => PreparacaoPedidoPage(pedido: pedido),
        ),
      );

      if (resultado == true && mounted) {
        await _buscarPedidos();
      }
    } catch (e) {
      if (!mounted) return;

      _mostrarMensagem(
        e.toString().replaceFirst('Exception: ', ''),
        erro: true,
      );
    }
  }

  void _mostrarMensagem(String mensagem, {bool erro = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensagem),
        backgroundColor: erro ? Colors.red : Colors.green,
      ),
    );
  }

  Widget _buildPedidoCard(Pedido pedido) {
    return Container(
      width: double.infinity,
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Expanded(
                child: Text(
                  pedido.dono,
                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: const Color(0xFFD7F5E2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: const Text(
                  'Aprovado',
                  style: TextStyle(
                    color: Color(0xFF20A455),
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 18),

          _linha('Embarcação', pedido.embarcacao),
          const SizedBox(height: 10),

          _linha('Responsável', pedido.responsavel),
          const SizedBox(height: 10),

          _linha('Quantidade de itens', '${pedido.qtdItens}'),
          const SizedBox(height: 10),

          _linha('Valor', pedido.preco),
          const SizedBox(height: 10),

          _linha('Horário', pedido.horarioPedido),

          const SizedBox(height: 20),

          SlideButton(
            text: 'Deslize para iniciar preparação',
            color: const Color(0xFF1E8E4E),
            backgroundColor: const Color(0xFFD7F5E2),
            icon: Icons.restaurant,
            onSubmit: () => _abrirPreparacao(pedido),
          ),
        ],
      ),
    );
  }

  Widget _linha(String titulo, String valor) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 145,
          child: Text(
            titulo,
            style: TextStyle(color: Colors.grey.shade600, fontSize: 13),
          ),
        ),
        Expanded(
          child: Text(
            valor,
            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 13),
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        foregroundColor: Colors.black87,
        title: const Text('Painel do Funcionário'),
        actions: [
          IconButton(
            onPressed: _buscarPedidos,
            icon: const Icon(Icons.refresh),
          ),
          const LogoutButton(),
        ],
      ),
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: _buscarPedidos,
          child: _carregando
              ? const Center(child: CircularProgressIndicator())
              : _erro != null
              ? ListView(
                  children: [
                    const SizedBox(height: 100),
                    Center(child: Text(_erro!)),
                    TextButton(
                      onPressed: _buscarPedidos,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                )
              : _pedidos.isEmpty
              ? ListView(
                  children: const [
                    SizedBox(height: 120),
                    Center(
                      child: Icon(
                        Icons.receipt_long,
                        size: 55,
                        color: Colors.grey,
                      ),
                    ),
                    SizedBox(height: 16),
                    Center(
                      child: Text(
                        'Nenhum pedido aguardando preparação.',
                        style: TextStyle(color: Colors.grey, fontSize: 15),
                      ),
                    ),
                  ],
                )
              : ListView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.all(16),
                  children: [
                    const Text(
                      'Pedidos aprovados',
                      style: TextStyle(
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${_pedidos.length} pedidos aguardando preparação',
                      style: TextStyle(
                        color: Colors.grey.shade600,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 20),

                    ..._pedidos.map(_buildPedidoCard),
                  ],
                ),
        ),
      ),
    );
  }
}
