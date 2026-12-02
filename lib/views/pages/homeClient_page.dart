import 'package:flutter/material.dart';
import 'package:frontend/data/session/session_store.dart';
import 'package:frontend/models/auth_session.dart';
import 'package:frontend/models/pedido.dart';
import 'package:frontend/viewmodels/home_cliente_viewmodel.dart';
import 'package:frontend/views/pages/agendamento_page.dart';
import 'package:frontend/views/pages/cadastroCliente_page.dart';
import 'package:frontend/views/pages/cadastroEmbarcacao_page.dart';
import 'package:frontend/views/pages/pedidoProgress_page.dart';
import 'package:frontend/views/widgets/action_card.dart';
import 'package:frontend/views/widgets/headerCard.dart';
import 'package:frontend/views/widgets/historico_pedidos.dart';
import 'package:frontend/views/widgets/logoutButton.dart';
import 'package:frontend/views/widgets/navbarCard.dart';

class HomeClientePage extends StatefulWidget {
  const HomeClientePage({super.key});

  @override
  State<HomeClientePage> createState() => _HomeClientePageState();
}

class _HomeClientePageState extends State<HomeClientePage> {
  final HomeClienteViewModel _viewModel = HomeClienteViewModel();

  @override
  void initState() {
    super.initState();
    _viewModel.init();
  }

  @override
  void dispose() {
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _abrirAgendamento() async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => const AgendamentoPage()),
    );
    if (mounted) {
      await _viewModel.carregarHistorico(forcar: true);
    }
  }

  Future<void> _abrirProgresso(Pedido pedido) async {
    await Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => PedidoProgressPage(pedido: pedido)),
    );
    if (mounted) {
      await _viewModel.carregarHistorico(forcar: true);
    }
  }

  String _tituloHeader(AuthSession? session) {
    final user = session?.user;
    if (user == null) return 'Início';

    final email = user.email.trim();
    if (email.contains('@')) {
      final parteLocal = email.split('@').first.trim();
      if (parteLocal.isNotEmpty) {
        final formatado = parteLocal
            .replaceAll(RegExp(r'[._-]+'), ' ')
            .trim()
            .split(RegExp(r'\s+'))
            .where((p) => p.isNotEmpty)
            .map((p) => p[0].toUpperCase() + p.substring(1).toLowerCase())
            .join(' ');
        if (formatado.isNotEmpty) {
          return 'Olá, $formatado';
        }
      }
    }

    return 'Início';
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          ValueListenableBuilder<AuthSession?>(
            valueListenable: SessionStore.notifier,
            builder: (context, session, _) {
              return CustomHeader(
                title: _tituloHeader(session),
                showBackButton: false,
                action: const LogoutButton(),
              );
            },
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: () => _viewModel.carregarHistorico(forcar: true),
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 24,
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _buildAcoesCard(),
                    const SizedBox(height: 32),
                    SizedBox(
                      width: double.infinity,
                      child: ValueListenableBuilder<List<Pedido>>(
                        valueListenable: _viewModel.pedidosNotifier,
                        builder: (context, pedidos, _) {
                          return ValueListenableBuilder<bool>(
                            valueListenable: _viewModel.isLoadingNotifier,
                            builder: (context, isLoading, _) {
                              return ValueListenableBuilder<String?>(
                                valueListenable: _viewModel.erroNotifier,
                                builder: (context, erro, _) {
                                  return HistoricoPedidosCard(
                                    pedidos: pedidos,
                                    isLoading: isLoading,
                                    erro: erro,
                                    onRefresh: () => _viewModel
                                        .carregarHistorico(forcar: true),
                                    onTapPedido: _abrirProgresso,
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: ValueListenableBuilder<AuthSession?>(
        valueListenable: SessionStore.notifier,
        builder: (context, session, _) {
          final isLoggedIn = session != null;
          return CustomBottomNav(
            selectedIndex: 0,
            isLoggedIn: isLoggedIn,
            onDestinationSelected: (index) =>
                _onNavSelected(index, isLoggedIn: isLoggedIn),
          );
        },
      ),
    );
  }

  Widget _buildAcoesCard() {
    return Container(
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
          ValueListenableBuilder<AuthSession?>(
            valueListenable: SessionStore.notifier,
            builder: (context, session, _) {
              final isAdmin = session?.user.isAdmin ?? false;
              return Row(
                children: [
                  Expanded(
                    child: ActionCardWidget(
                      icon: isAdmin
                          ? Icons.assignment_turned_in
                          : Icons.sailing,
                      color: Colors.green,
                      title: 'Cadastrar\nEmbarcação',
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CadastroembarcacaoPage(),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ActionCardWidget(
                      icon: isAdmin ? Icons.fact_check : Icons.receipt_long,
                      color: Colors.blue,
                      title: 'Novo\nPedido',
                      onTap: _abrirAgendamento,
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  void _onNavSelected(int index, {required bool isLoggedIn}) {
    if (isLoggedIn) {
      if (index == 1) {
        Navigator.push(
          context,
          MaterialPageRoute(builder: (_) => const CadastroembarcacaoPage()),
        );
      } else if (index == 2) {
        _abrirAgendamento();
      }
      return;
    }

    if (index == 1) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CadastroclientePage()),
      );
    } else if (index == 2) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => const CadastroembarcacaoPage()),
      );
    } else if (index == 3) {
      _abrirAgendamento();
    }
  }
}
