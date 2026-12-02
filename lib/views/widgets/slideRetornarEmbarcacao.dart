import 'package:flutter/material.dart';

class SlideRetornarEmbarcacaoWidget extends StatefulWidget {
  final bool habilitado;
  final Future<void> Function() onRetornarEmbarcacao;

  const SlideRetornarEmbarcacaoWidget({
    super.key,
    required this.habilitado,
    required this.onRetornarEmbarcacao,
  });

  @override
  State<SlideRetornarEmbarcacaoWidget> createState() =>
      _SlideRetornarEmbarcacaoWidgetState();
}

class _SlideRetornarEmbarcacaoWidgetState
    extends State<SlideRetornarEmbarcacaoWidget> {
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
                  ? const Color(0xFFFFEAD5)
                  : Colors.grey.shade200,
              borderRadius: BorderRadius.circular(altura / 2),
            ),
            child: Stack(
              alignment: Alignment.centerLeft,
              children: [
                Center(
                  child: Text(
                    podeInteragir
                        ? 'Deslize para retornar embarcação'
                        : 'Aguardando embarcação navegando',
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: podeInteragir
                          ? const Color(0xFFE67E22)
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
                                await widget.onRetornarEmbarcacao();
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
                            ? const Color(0xFFE67E22)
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
