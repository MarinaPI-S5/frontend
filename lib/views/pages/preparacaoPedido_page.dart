import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frontend/data/session/session_store.dart';
import 'package:frontend/models/pedido.dart';
import 'package:frontend/views/widgets/slideButton.dart';
import 'package:http/http.dart' as http;

class PreparacaoPedidoPage extends StatefulWidget {
  final Pedido pedido;

  const PreparacaoPedidoPage({super.key, required this.pedido});

  @override
  State<PreparacaoPedidoPage> createState() => _PreparacaoPedidoPageState();
}

class _PreparacaoPedidoPageState extends State<PreparacaoPedidoPage> {
  static const String _baseUrl = 'http://localhost:3000/api/v1';

  final Set<int> _itensConcluidos = {};

  bool _finalizando = false;

  int get _totalItens => widget.pedido.itens.length;

  bool get _todosConcluidos =>
      _totalItens > 0 && _itensConcluidos.length == _totalItens;

  double get _progresso =>
      _totalItens == 0 ? 0 : _itensConcluidos.length / _totalItens;

  void _alternarItem(int index, bool? marcado) {
    setState(() {
      if (marcado == true) {
        _itensConcluidos.add(index);
      } else {
        _itensConcluidos.remove(index);
      }
    });
  }

  Future<void> _finalizarPreparacao() async {
    if (!_todosConcluidos || _finalizando) return;

    final id = widget.pedido.id?.trim() ?? '';

    if (id.isEmpty) {
      _mostrarMensagem('ID do pedido não encontrado.', erro: true);
      return;
    }

    setState(() {
      _finalizando = true;
    });

    try {
      final token = SessionStore.current?.token.trim() ?? '';

      final response = await http.put(
        Uri.parse('$_baseUrl/departure/$id'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
        body: jsonEncode({'status': 'pronto'}),
      );

      print('URL: $_baseUrl/departure/$id');
      print('ID: $id');
      print('Status enviado: pronto');
      print('Código HTTP: ${response.statusCode}');
      print('Resposta do servidor: ${response.body}');

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception(
          'Não foi possível finalizar o pedido (${response.statusCode}).',
        );
      }

      if (!mounted) return;

      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;

      _mostrarMensagem(
        e.toString().replaceFirst('Exception: ', ''),
        erro: true,
      );
    } finally {
      if (mounted) {
        setState(() {
          _finalizando = false;
        });
      }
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

  Widget _buildItem(int index) {
    final item = widget.pedido.itens[index];
    final concluido = _itensConcluidos.contains(index);

    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: concluido ? const Color(0xFFF0F9F2) : Colors.white,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: concluido ? const Color(0xFF86C99B) : Colors.grey.shade300,
        ),
      ),
      child: CheckboxListTile(
        value: concluido,
        onChanged: _finalizando ? null : (valor) => _alternarItem(index, valor),
        activeColor: const Color(0xFF20A455),
        controlAffinity: ListTileControlAffinity.leading,
        title: Text(
          item.nome,
          style: TextStyle(
            fontWeight: FontWeight.w600,
            decoration: concluido
                ? TextDecoration.lineThrough
                : TextDecoration.none,
            color: concluido ? Colors.grey : Colors.black87,
          ),
        ),
        subtitle: Text(
          'Quantidade: ${item.quantidade}',
          style: TextStyle(color: Colors.grey.shade600),
        ),
        secondary: Icon(
          concluido ? Icons.check_circle : Icons.restaurant_menu,
          color: concluido ? const Color(0xFF20A455) : Colors.grey,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final pedido = widget.pedido;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),

      appBar: AppBar(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        elevation: 0,
        title: const Text('Preparação do pedido'),
      ),

      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Container(
                    padding: const EdgeInsets.all(18),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: Colors.grey.shade300),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Informações do pedido',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                        ),

                        const SizedBox(height: 16),

                        Text('Cliente: ${pedido.dono}'),
                        const SizedBox(height: 8),

                        Text('Embarcação: ${pedido.embarcacao}'),
                        const SizedBox(height: 8),

                        Text('Responsável: ${pedido.responsavel}'),
                        const SizedBox(height: 8),

                        Text('Total: ${pedido.preco}'),
                      ],
                    ),
                  ),

                  const SizedBox(height: 24),

                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Itens do pedido',
                        style: TextStyle(
                          fontSize: 19,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      Text(
                        '${_itensConcluidos.length}/$_totalItens',
                        style: const TextStyle(
                          color: Color(0xFF20A455),
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 12),

                  ClipRRect(
                    borderRadius: BorderRadius.circular(20),
                    child: LinearProgressIndicator(
                      value: _progresso,
                      minHeight: 9,
                      backgroundColor: Colors.grey.shade300,
                      valueColor: const AlwaysStoppedAnimation<Color>(
                        Color(0xFF20A455),
                      ),
                    ),
                  ),

                  const SizedBox(height: 8),

                  Text(
                    '${(_progresso * 100).toInt()}% concluído',
                    style: TextStyle(color: Colors.grey.shade600, fontSize: 12),
                  ),

                  const SizedBox(height: 18),

                  if (pedido.itens.isEmpty)
                    const Center(
                      child: Padding(
                        padding: EdgeInsets.all(20),
                        child: Text(
                          'Este pedido não possui itens cadastrados.',
                          textAlign: TextAlign.center,
                        ),
                      ),
                    )
                  else
                    ...List.generate(
                      pedido.itens.length,
                      (index) => _buildItem(index),
                    ),
                ],
              ),
            ),

            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(18),
              decoration: BoxDecoration(
                color: Colors.white,
                border: Border(top: BorderSide(color: Colors.grey.shade300)),
              ),
              child: Column(
                children: [
                  Text(
                    _todosConcluidos
                        ? 'Todos os itens foram preparados!'
                        : 'Finalize todos os itens para liberar o pedido.',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: _todosConcluidos
                          ? const Color(0xFF20A455)
                          : Colors.grey.shade600,
                    ),
                  ),

                  const SizedBox(height: 14),

                  Opacity(
                    opacity: _todosConcluidos ? 1 : 0.4,
                    child: IgnorePointer(
                      ignoring: !_todosConcluidos || _finalizando,
                      child: SlideButton(
                        text: _finalizando
                            ? 'Finalizando...'
                            : 'Deslize para finalizar pedido',
                        color: const Color(0xFF20A455),
                        backgroundColor: const Color(0xFFD7F5E2),
                        icon: Icons.check,
                        onSubmit: _finalizarPreparacao,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
