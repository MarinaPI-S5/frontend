import 'package:flutter/material.dart';
import 'package:frontend/models/pedido_admin_item.dart';

class PedidoAdminTile extends StatelessWidget {
  final PedidoAdminItem item;
  final VoidCallback? onTap;

  const PedidoAdminTile({super.key, required this.item, this.onTap});

  @override
  Widget build(BuildContext context) {
    final pedido = item.pedido;

    return ListTile(
      contentPadding: EdgeInsets.zero,
      onTap: onTap,
      leading: const Icon(Icons.person, color: Colors.blue),
      title: Text(
        item.nomeCliente,
        style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14),
      ),
      subtitle: Text(
        'Lancha: ${item.nomeEmbarcacao} • ${pedido.horarioPedido}',
        style: const TextStyle(fontSize: 12),
      ),
      trailing: Text(
        pedido.preco,
        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
      ),
    );
  }
}
