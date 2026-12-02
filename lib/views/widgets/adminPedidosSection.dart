import 'package:flutter/material.dart';
import 'package:frontend/models/pedido_admin_item.dart';
import 'package:frontend/views/widgets/pedidoAdminTile.dart';
import 'package:frontend/models/pedido.dart';

class AdminPedidosSection extends StatelessWidget {
  final List<PedidoAdminItem> pedidos;
  final bool isLoading;
  final String? erro;
  final VoidCallback onRefresh;
  final ValueChanged<Pedido> onTapPedido;

  const AdminPedidosSection({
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
      width: double.infinity,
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
                'Pedidos / Saídas',
                style: TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                  color: Colors.black87,
                ),
              ),
              IconButton(
                onPressed: isLoading ? null : onRefresh,
                icon: const Icon(Icons.refresh, size: 20),
                tooltip: 'Atualizar pedidos',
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
              'Nenhum pedido registrado.',
              style: TextStyle(fontSize: 13, color: Colors.black54),
            )
          else
            ListView.separated(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: pedidos.length,
              separatorBuilder: (_, _) => const Divider(height: 12),
              itemBuilder: (context, index) {
                final item = pedidos[index];

                return PedidoAdminTile(
                  item: item,
                  onTap: () => onTapPedido(item.pedido),
                );
              },
            ),
        ],
      ),
    );
  }
}
