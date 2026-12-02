import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frontend/data/session/session_store.dart';
import 'package:frontend/models/pedido.dart';
import 'package:frontend/models/pedido_admin_item.dart';
import 'package:frontend/views/pages/cadastroCliente_page.dart';
import 'package:frontend/views/widgets/logoutButton.dart';
import 'package:frontend/views/pages/filaAvaliacao_page.dart';
import 'package:frontend/views/pages/filaRetorno_page.dart';
import 'package:frontend/views/widgets/adminActionCard.dart';
import 'package:frontend/views/widgets//adminPedidosSection.dart';
import 'package:frontend/views/widgets/adminBottomNav.dart';
import 'package:frontend/views/pages/pedidoProgress_page.dart';
import 'package:http/http.dart' as http;

class AdminShellPage extends StatefulWidget {
  const AdminShellPage({super.key});

  @override
  State<AdminShellPage> createState() => _AdminShellPageState();
}

class _AdminShellPageState extends State<AdminShellPage> {
  static const String _baseUrl = 'http://localhost:3000/api/v1';

  bool _isLoadingPedidos = false;
  String? _erroPedidos;

  List<PedidoAdminItem> _pedidos = [];

  int _selectedNavIndex = 0;

  @override
  void initState() {
    super.initState();
    _carregarPedidosClientes();
  }

  bool _pareceEmail(String valor) {
    final v = valor.trim();
    return v.contains('@') && v.contains('.');
  }

  Future<void> _abrirProgresso(Pedido pedido) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PedidoProgressPage(pedido: pedido)),
    );

    if (mounted) {
      await _carregarPedidosClientes();
    }
  }

  String _extrairNomeProprietario(Map<String, dynamic> rawJson, Pedido pedido) {
    final clientMap = rawJson['client'] is Map
        ? Map<String, dynamic>.from(rawJson['client'] as Map)
        : rawJson['cliente'] is Map
        ? Map<String, dynamic>.from(rawJson['cliente'] as Map)
        : <String, dynamic>{};

    final ownerMap = rawJson['owner'] is Map
        ? Map<String, dynamic>.from(rawJson['owner'] as Map)
        : rawJson['proprietario'] is Map
        ? Map<String, dynamic>.from(rawJson['proprietario'] as Map)
        : <String, dynamic>{};

    final userMap = rawJson['user'] is Map
        ? Map<String, dynamic>.from(rawJson['user'] as Map)
        : <String, dynamic>{};

    final candidatos = [
      clientMap['name'],
      clientMap['nome'],
      ownerMap['name'],
      ownerMap['nome'],
      userMap['name'],
      userMap['nome'],
      rawJson['clienteNome'],
      rawJson['nomeCliente'],
      rawJson['nomeProprietario'],
      rawJson['responsavel'],
      pedido.responsavel,
    ];

    for (final c in candidatos) {
      if (c != null) {
        final texto = c.toString().trim();

        if (texto.isNotEmpty && !_pareceEmail(texto)) {
          return texto;
        }
      }
    }

    for (final c in candidatos) {
      if (c != null) {
        final texto = c.toString().trim();

        if (texto.isNotEmpty) {
          return texto;
        }
      }
    }

    return 'Proprietário';
  }

  String _extrairNomeEmbarcacao(Map<String, dynamic> rawJson, Pedido pedido) {
    final boatMap = rawJson['boat'] is Map
        ? Map<String, dynamic>.from(rawJson['boat'] as Map)
        : rawJson['embarcacao'] is Map
        ? Map<String, dynamic>.from(rawJson['embarcacao'] as Map)
        : <String, dynamic>{};

    final candidatos = [
      boatMap['name'],
      boatMap['nome'],
      rawJson['boatName'],
      rawJson['nomeEmbarcacao'],
      pedido.embarcacao,
    ];

    for (final c in candidatos) {
      if (c != null && c.toString().trim().isNotEmpty) {
        return c.toString().trim();
      }
    }

    return 'Embarcação';
  }

  Future<void> _carregarPedidosClientes() async {
    final token = SessionStore.current?.token.trim() ?? '';

    if (mounted) {
      setState(() {
        _isLoadingPedidos = true;
        _erroPedidos = null;
      });
    }

    try {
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
          });
        }
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Erro ao carregar pedidos (${response.statusCode})');
      }

      final List<dynamic> listaBruta;

      if (response.body.trim().isEmpty) {
        listaBruta = [];
      } else {
        final decoded = jsonDecode(response.body);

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
      }

      final pedidosOrdenados = listaBruta.whereType<Map>().toList();

      pedidosOrdenados.sort((a, b) {
        final dataA = DateTime.tryParse(
          (a['createdAt'] ?? a['date'] ?? '').toString(),
        );

        final dataB = DateTime.tryParse(
          (b['createdAt'] ?? b['date'] ?? '').toString(),
        );

        if (dataA == null && dataB == null) return 0;
        if (dataA == null) return 1;
        if (dataB == null) return -1;

        return dataB.compareTo(dataA);
      });

      final pedidosCarregados = pedidosOrdenados.take(10).map((item) {
        final rawMap = Map<String, dynamic>.from(item);

        final pedido = Pedido.fromJson(rawMap);

        return PedidoAdminItem(
          pedido: pedido,
          nomeCliente: _extrairNomeProprietario(rawMap, pedido),
          nomeEmbarcacao: _extrairNomeEmbarcacao(rawMap, pedido),
        );
      }).toList();

      if (mounted) {
        setState(() {
          _pedidos = pedidosCarregados;
        });
      }
    } catch (e) {
      if (mounted) {
        setState(() {
          _erroPedidos = e.toString().replaceFirst('Exception: ', '');
        });
      }
    } finally {
      if (mounted) {
        setState(() {
          _isLoadingPedidos = false;
        });
      }
    }
  }

  Future<void> _abrirFilaAvaliacao() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const FilaavaliacaoPage()),
    );

    if (mounted) {
      _carregarPedidosClientes();
    }
  }

  Future<void> _onNavSelected(int index) async {
    if (index == 0) {
      setState(() => _selectedNavIndex = 0);
      await _carregarPedidosClientes();
      return;
    }

    if (index == 1) {
      setState(() => _selectedNavIndex = 1);

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CadastroclientePage()),
      );
    } else if (index == 2) {
      setState(() => _selectedNavIndex = 2);

      await Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const FilaretornoPage()),
      );
    }

    if (mounted) {
      setState(() => _selectedNavIndex = 0);
      await _carregarPedidosClientes();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Painel Administrador'),
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        actions: const [LogoutButton()],
      ),

      bottomNavigationBar: AdminBottomNav(
        selectedIndex: _selectedNavIndex,
        onDestinationSelected: _onNavSelected,
      ),

      body: RefreshIndicator(
        onRefresh: _carregarPedidosClientes,
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Container(
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border.all(color: Colors.grey.shade300, width: 0.5),
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.03),
                        blurRadius: 10,
                        offset: const Offset(0, 4),
                      ),
                    ],
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'O que deseja fazer?',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          color: Colors.black87,
                        ),
                      ),

                      const SizedBox(height: 16),

                      Row(
                        children: [
                          Expanded(
                            child: AdminActionCard(
                              icon: Icons.receipt_long,
                              color: Colors.green,
                              title: 'Avaliar\nPedidos',
                              onTap: _abrirFilaAvaliacao,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: AdminActionCard(
                              icon: Icons.arrow_back,
                              color: Colors.blue,
                              title: 'Lista de\nRetorno',
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (_) => const FilaretornoPage(),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 32),

              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: AdminPedidosSection(
                      pedidos: _pedidos,
                      isLoading: _isLoadingPedidos,
                      erro: _erroPedidos,
                      onRefresh: _carregarPedidosClientes,
                      onTapPedido: _abrirProgresso,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}
