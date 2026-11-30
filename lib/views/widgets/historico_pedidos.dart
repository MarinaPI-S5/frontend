import 'package:flutter/material.dart';
import 'package:frontend/models/pedido.dart';

class HistoricoPedidosCard extends StatelessWidget {
  final List<Pedido> pedidos;
  final bool isLoading;
  final String? erro;
  final VoidCallback onRefresh;
  final Future<void> Function(Pedido pedido) onTapPedido;

  const HistoricoPedidosCard({
    super.key,
    required this.pedidos,
    required this.isLoading,
    required this.erro,
    required this.onRefresh,
    required this.onTapPedido,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border.all(color: Colors.grey.shade300, width: 0.5),
        borderRadius: BorderRadius.circular(16),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Histórico de Pedidos',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              IconButton(
                onPressed: isLoading ? null : onRefresh,
                icon: const Icon(Icons.refresh, size: 20),
                tooltip: 'Atualizar histórico',
              ),
            ],
          ),
          const SizedBox(height: 8),
          if (isLoading && pedidos.isEmpty)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 12),
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else if (erro != null && pedidos.isEmpty)
            Text(erro!, style: const TextStyle(fontSize: 13, color: Colors.red))
          else if (pedidos.isEmpty)
            const Text(
              'Nenhum pedido realizado ainda.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pedidos.length,
              separatorBuilder: (_, _) => const Divider(height: 12),
              itemBuilder: (context, index) {
                final pedido = pedidos[index];
                return Material(
                  color: Colors.transparent,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.receipt_long, color: Colors.blue),
                    title: Text(
                      pedido.embarcacao,
                      style: const TextStyle(
                        fontWeight: FontWeight.w600,
                        fontSize: 14,
                      ),
                    ),
                    subtitle: Text(
                      'Resp.: ${pedido.responsavel} • ${pedido.horarioPedido}',
                      style: const TextStyle(fontSize: 12),
                    ),
                    trailing: Text(
                      pedido.preco,
                      style: const TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    onTap: () => onTapPedido(pedido),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }
}
