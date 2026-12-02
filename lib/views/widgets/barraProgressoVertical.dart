import 'package:flutter/material.dart';
import 'package:frontend/views/pages/pedidoProgress_page.dart';

class StatusPedidoBadge extends StatelessWidget {
  final bool recusado;
  final EtapaOperacao etapaAtual;

  const StatusPedidoBadge({
    super.key,
    required this.recusado,
    required this.etapaAtual,
  });

  String get _texto {
    if (recusado) return 'Recusado';
    if (etapaAtual == EtapaOperacao.encerrado) return 'Encerrado';
    return 'Em andamento';
  }

  Color get _corFundo {
    if (recusado) return const Color(0xFFFFDADA);
    if (etapaAtual == EtapaOperacao.encerrado) return const Color(0xFFE7F4EC);
    return const Color(0xFFFFF3E0);
  }

  Color get _corTexto {
    if (recusado) return const Color(0xFFE53950);
    if (etapaAtual == EtapaOperacao.encerrado) return const Color(0xFF1E8E4E);
    return const Color(0xFFEF6C00);
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(
        color: _corFundo,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        _texto,
        style: TextStyle(
          color: _corTexto,
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

class EtapasOperacaoTimeline extends StatelessWidget {
  final EtapaOperacao etapaAtual;
  final bool recusado;

  const EtapasOperacaoTimeline({
    super.key,
    required this.etapaAtual,
    required this.recusado,
  });

  @override
  Widget build(BuildContext context) {
    final etapas = EtapaOperacao.values;

    return Padding(
      padding: const EdgeInsets.only(left: 56),
      child: Column(
        children: List.generate(etapas.length, (index) {
          final etapa = etapas[index];
          final concluidaOuAtual = !recusado && index <= etapaAtual.index;
          final temProximo = index < etapas.length - 1;
          final linhaAtiva = !recusado && index < etapaAtual.index;

          final corCirculo = concluidaOuAtual
              ? const Color(0xFF16A34A)
              : const Color(0xFFD1D5DB);
          final corIcone = concluidaOuAtual
              ? const Color(0xFF052E16)
              : const Color(0xFF6B7280);
          final corTexto = concluidaOuAtual
              ? const Color(0xFF16A34A)
              : const Color(0xFF9CA3AF);

          return Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: corCirculo,
                      shape: BoxShape.circle,
                    ),
                    child: Icon(etapa.icon, color: corIcone, size: 20),
                  ),
                  const SizedBox(width: 14),
                  Text(
                    etapa.label,
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: corTexto,
                    ),
                  ),
                ],
              ),
              if (temProximo)
                Container(
                  margin: const EdgeInsets.only(left: 19),
                  width: 2,
                  height: 22,
                  color: linhaAtiva
                      ? const Color(0xFF16A34A)
                      : const Color(0xFFE5E7EB),
                ),
            ],
          );
        }),
      ),
    );
  }
}
