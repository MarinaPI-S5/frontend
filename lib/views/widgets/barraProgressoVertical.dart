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

class SlideIniciarPasseioWidget extends StatefulWidget {
  final bool habilitado;
  final Future<void> Function() onIniciarPasseio;

  const SlideIniciarPasseioWidget({
    super.key,
    required this.habilitado,
    required this.onIniciarPasseio,
  });

  @override
  State<SlideIniciarPasseioWidget> createState() =>
      _SlideIniciarPasseioWidgetState();
}

class _SlideIniciarPasseioWidgetState extends State<SlideIniciarPasseioWidget> {
  double _dragX = 0;
  bool _enviando = false;

  void _resetarSlide() {
    if (!mounted) return;
    setState(() {
      _dragX = 0;
      _enviando = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final podeInteragir = widget.habilitado && !_enviando;

    return LayoutBuilder(
      builder: (context, constraints) {
        const double altura = 58;
        const double thumbSize = 46;
        const double paddingHorizontal = 6;
        final double maxDrag =
            (constraints.maxWidth - thumbSize - (paddingHorizontal * 2)).clamp(
              0.0,
              double.infinity,
            );

        return Opacity(
          opacity: podeInteragir ? 1.0 : 0.45,
          child: Container(
            height: altura,
            padding: const EdgeInsets.symmetric(horizontal: paddingHorizontal),
            decoration: BoxDecoration(
              color: podeInteragir
                  ? const Color(0xFFE7F4EC)
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(altura / 2),
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Center(
                  child: Text(
                    podeInteragir
                        ? 'Deslize para iniciar passeio'
                        : 'Aguardando status Pronto',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: podeInteragir
                          ? const Color(0xFF1E8E4E)
                          : Colors.grey.shade600,
                    ),
                  ),
                ),
                Positioned(
                  left: _dragX.clamp(0.0, maxDrag),
                  child: GestureDetector(
                    onHorizontalDragUpdate: !podeInteragir
                        ? null
                        : (details) {
                            setState(() {
                              _dragX = (_dragX + details.delta.dx).clamp(
                                0.0,
                                maxDrag,
                              );
                            });
                          },
                    onHorizontalDragEnd: !podeInteragir
                        ? null
                        : (_) async {
                            if (maxDrag > 0 && _dragX >= maxDrag * 0.75) {
                              setState(() {
                                _dragX = maxDrag;
                                _enviando = true;
                              });
                              try {
                                await widget.onIniciarPasseio();
                              } finally {
                                _resetarSlide();
                              }
                            } else {
                              setState(() => _dragX = 0);
                            }
                          },
                    child: Container(
                      width: thumbSize,
                      height: thumbSize,
                      decoration: BoxDecoration(
                        color: podeInteragir
                            ? const Color(0xFF1E8E4E)
                            : Colors.grey.shade400,
                        shape: BoxShape.circle,
                      ),
                      child: _enviando
                          ? const Padding(
                              padding: EdgeInsets.all(12),
                              child: CircularProgressIndicator(
                                strokeWidth: 2,
                                color: Colors.white,
                              ),
                            )
                          : const Icon(
                              Icons.directions_boat,
                              color: Colors.white,
                              size: 22,
                            ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
