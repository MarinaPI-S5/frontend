import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frontend/data/session/session_store.dart';
import 'package:frontend/models/pedido.dart';
import 'package:frontend/views/widgets/headerCard.dart';
import 'package:frontend/views/widgets/barraProgressoVertical.dart';
import 'package:frontend/views/widgets/slideIniciarPasseio.dart';
import 'package:frontend/views/widgets/slideRetornarEmbarcacao.dart';
import 'package:frontend/views/widgets/slideEncerrarPedido.dart';
import 'package:http/http.dart' as http;

enum EtapaOperacao {
  emAnalise('Em análise', Icons.hourglass_bottom),
  aprovado('Aprovado', Icons.check),
  emEspera('Em espera', Icons.hourglass_full),
  emPreparo('Em preparo', Icons.inventory_2_outlined),
  pronto('Pronto', Icons.check_circle),
  navegando('Navegando', Icons.sailing),
  retornando('Retornando', Icons.directions_boat_filled_outlined),
  encerrado('Encerrado', Icons.verified_outlined);

  final String label;
  final IconData icon;
  const EtapaOperacao(this.label, this.icon);
}

class PedidoProgressPage extends StatefulWidget {
  final Pedido pedido;

  const PedidoProgressPage({super.key, required this.pedido});

  @override
  State<PedidoProgressPage> createState() => _PedidoProgressPageState();
}

class _PedidoProgressPageState extends State<PedidoProgressPage> {
  static const String _baseUrl = 'http://localhost:3000/api/v1';

  late Pedido _pedidoAtual;
  EtapaOperacao _etapaAtual = EtapaOperacao.emAnalise;
  bool _recusado = false;

  @override
  void initState() {
    super.initState();
    _pedidoAtual = widget.pedido;
    _sincronizarStatusLocal(_pedidoAtual);
    _buscarStatusAtualizado();
  }

  void _sincronizarStatusLocal(Pedido pedido) {
    final dynamic dyn = pedido;
    String rawStatus = '';
    try {
      rawStatus = (dyn.status ?? '').toString().toLowerCase().trim();
    } catch (_) {
      rawStatus = '';
    }

    if (rawStatus == 'rejected' ||
        rawStatus == 'denied' ||
        rawStatus == 'negado' ||
        rawStatus == 'recusado') {
      _recusado = true;
      _etapaAtual = EtapaOperacao.emAnalise;
      return;
    }

    _recusado = false;
    _etapaAtual = _mapearStatusParaEtapa(rawStatus);
  }

  EtapaOperacao _mapearStatusParaEtapa(String raw) {
    switch (raw.toLowerCase().trim()) {
      case 'approved':
      case 'aprovado':
        return EtapaOperacao.aprovado;
      case 'waiting':
      case 'em_espera':
      case 'em espera':
        return EtapaOperacao.emEspera;
      case 'preparing':
      case 'em_preparo':
      case 'em preparo':
        return EtapaOperacao.emPreparo;
      case 'ready':
      case 'pronto':
        return EtapaOperacao.pronto;
      case 'sailing':
      case 'navigating':
      case 'navegando':
        return EtapaOperacao.navegando;
      case 'returning':
      case 'retornando':
        return EtapaOperacao.retornando;
      case 'finished':
      case 'completed':
      case 'encerrado':
        return EtapaOperacao.encerrado;
      default:
        return EtapaOperacao.emAnalise;
    }
  }

  String _mapearEtapaParaStatusApi(EtapaOperacao etapa) {
    switch (etapa) {
      case EtapaOperacao.emAnalise:
        return 'analise';
      case EtapaOperacao.aprovado:
        return 'aprovado';
      case EtapaOperacao.emEspera:
        return 'em espera';
      case EtapaOperacao.emPreparo:
        return 'em preparo';
      case EtapaOperacao.pronto:
        return 'pronto';
      case EtapaOperacao.navegando:
        return 'navegando';
      case EtapaOperacao.retornando:
        return 'retornando';
      case EtapaOperacao.encerrado:
        return 'encerrado';
    }
  }

  Future<void> _buscarStatusAtualizado() async {
    final id = _pedidoAtual.id?.trim() ?? '';
    if (id.isEmpty) return;

    final token = SessionStore.current?.token.trim() ?? '';

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/departure/$id'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode >= 200 &&
          response.statusCode < 300 &&
          response.body.trim().isNotEmpty) {
        final decoded = jsonDecode(response.body);
        final Map<String, dynamic>? data = decoded is Map<String, dynamic>
            ? (decoded['data'] is Map<String, dynamic>
                  ? decoded['data'] as Map<String, dynamic>
                  : decoded)
            : null;

        if (data != null && mounted) {
          final atualizado = Pedido.fromJson(data);
          final statusStr = (data['status'] ?? '').toString();
          setState(() {
            _pedidoAtual = atualizado;
            if (statusStr.isNotEmpty) {
              final s = statusStr.toLowerCase().trim();
              if (s == 'rejected' ||
                  s == 'denied' ||
                  s == 'negado' ||
                  s == 'recusado') {
                _recusado = true;
              } else {
                _recusado = false;
                _etapaAtual = _mapearStatusParaEtapa(s);
              }
            }
          });
        }
      }
    } catch (_) {}
  }

  Future<void> _atualizarStatusNoBackend(EtapaOperacao novaEtapa) async {
    final id = _pedidoAtual.id?.trim() ?? '';
    if (id.isEmpty) {
      setState(() {
        _recusado = false;
        _etapaAtual = novaEtapa;
      });
      return;
    }

    final token = SessionStore.current?.token.trim() ?? '';
    final statusApi = _mapearEtapaParaStatusApi(novaEtapa);

    final response = await http.put(
      Uri.parse('$_baseUrl/departure/$id'),
      headers: {
        'Content-Type': 'application/json',
        if (token.isNotEmpty) 'Authorization': 'Bearer $token',
      },
      body: jsonEncode({'status': statusApi}),
    );

    if (response.statusCode < 200 || response.statusCode >= 300) {
      String msg = 'Erro ao atualizar etapa (${response.statusCode})';
      if (response.body.trim().isNotEmpty) {
        try {
          final decoded = jsonDecode(response.body);
          if (decoded is Map && decoded['message'] != null) {
            msg = decoded['message'].toString();
          }
        } catch (_) {}
      }
      throw Exception(msg);
    }

    if (mounted) {
      setState(() {
        _recusado = false;
        _etapaAtual = novaEtapa;
      });
    }
  }

  void _mostrarErro(Object e) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(e.toString().replaceFirst('Exception: ', '')),
        backgroundColor: Colors.red.shade700,
      ),
    );
  }

  Future<void> _iniciarPasseio() async {
    final id = _pedidoAtual.id?.trim() ?? '';

    if (id.isEmpty) {
      _mostrarErro(Exception('ID do pedido não encontrado.'));
      return;
    }

    final token = SessionStore.current?.token.trim() ?? '';

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/departure/$id/start'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': 'navegando'}),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        String msg = 'Erro ao iniciar passeio (${response.statusCode})';

        if (response.body.trim().isNotEmpty) {
          try {
            final decoded = jsonDecode(response.body);
            if (decoded is Map && decoded['message'] != null) {
              msg = decoded['message'].toString();
            }
          } catch (_) {}
        }

        throw Exception(msg);
      }

      if (!mounted) return;

      setState(() {
        _recusado = false;
        _etapaAtual = EtapaOperacao.navegando;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passeio iniciado! Status: Navegando.')),
      );
    } catch (e) {
      _mostrarErro(e);
    }
  }

  Future<void> _retornarDoPasseio() async {
    final id = _pedidoAtual.id?.trim() ?? '';

    if (id.isEmpty) {
      _mostrarErro(Exception('ID do pedido não encontrado.'));
      return;
    }

    final token = SessionStore.current?.token.trim() ?? '';

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/departure/$id/return'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': 'retornando'}),
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        String msg = 'Erro ao retornar do passeio (${response.statusCode})';

        if (response.body.trim().isNotEmpty) {
          try {
            final decoded = jsonDecode(response.body);
            if (decoded is Map && decoded['message'] != null) {
              msg = decoded['message'].toString();
            }
          } catch (_) {}
        }

        throw Exception(msg);
      }

      if (!mounted) return;

      setState(() {
        _recusado = false;
        _etapaAtual = EtapaOperacao.retornando;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Passeio retornado! Status: Retornando.')),
      );
    } catch (e) {
      _mostrarErro(e);
    }
  }

  Future<void> _encerrarPedido() async {
    final token = SessionStore.current?.token ?? '';
    final id = _pedidoAtual.id;

    try {
      final response = await http.put(
        Uri.parse('$_baseUrl/departure/$id/finish'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 200) {
        setState(() {
          _etapaAtual = EtapaOperacao.encerrado;
        });

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Pedido encerrado com sucesso!'),
            backgroundColor: Colors.green,
          ),
        );
      } else {
        final body = jsonDecode(response.body);

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              body['message'] ?? 'Não foi possível encerrar o pedido.',
            ),
            backgroundColor: Colors.red,
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Erro ao encerrar pedido: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final isAdmin = SessionStore.current?.user.isAdmin ?? false;
    final podeDeslizar =
        !_recusado && (isAdmin || _etapaAtual == EtapaOperacao.pronto);

    final nomeEmbarcacao = _pedidoAtual.embarcacao.trim().isNotEmpty
        ? _pedidoAtual.embarcacao.trim()
        : 'Embarcação';

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          CustomHeader(
            title: 'Status do Pedido',
            showBackButton: true,
            onBackPressed: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: RefreshIndicator(
              onRefresh: _buscarStatusAtualizado,
              child: SingleChildScrollView(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.all(16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 600),
                    child: Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(20),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        border: Border.all(
                          color: Colors.grey.shade300,
                          width: 1,
                        ),
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.center,
                            children: [
                              Expanded(
                                child: Text(
                                  nomeEmbarcacao,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 20,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF111827),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 12),
                              StatusPedidoBadge(
                                recusado: _recusado,
                                etapaAtual: _etapaAtual,
                              ),
                            ],
                          ),
                          const SizedBox(height: 24),
                          EtapasOperacaoTimeline(
                            etapaAtual: _etapaAtual,
                            recusado: _recusado,
                          ),
                          const SizedBox(height: 24),
                          if (!isAdmin) ...{
                            if (_etapaAtual == EtapaOperacao.navegando)
                              SlideRetornarEmbarcacaoWidget(
                                habilitado: true,
                                onRetornarEmbarcacao: _retornarDoPasseio,
                              )
                            else
                              SlideIniciarPasseioWidget(
                                habilitado: podeDeslizar,
                                onIniciarPasseio: _iniciarPasseio,
                              ),
                          },
                          if (isAdmin &&
                              _etapaAtual == EtapaOperacao.retornando) ...[
                            const SizedBox(height: 16),
                            SlideEncerrarPedidoWidget(
                              habilitado: true,
                              onEncerrarPedido: _encerrarPedido,
                            ),
                          ],
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
