import 'package:frontend/models/pedido.dart';

class PedidoAdminItem {
  final Pedido pedido;
  final String nomeCliente;
  final String nomeEmbarcacao;

  const PedidoAdminItem({
    required this.pedido,
    required this.nomeCliente,
    required this.nomeEmbarcacao,
  });
}
