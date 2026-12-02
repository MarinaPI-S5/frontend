import 'package:flutter/material.dart';

class SlideEncerrarPedidoWidget extends StatefulWidget {
  final bool habilitado;
  final Future<void> Function() onEncerrarPedido;

  const SlideEncerrarPedidoWidget({
    super.key,
    required this.habilitado,
    required this.onEncerrarPedido,
  });

  @override
  State<SlideEncerrarPedidoWidget> createState() =>
      _SlideEncerrarPedidoWidgetState();
}

class _SlideEncerrarPedidoWidgetState extends State<SlideEncerrarPedidoWidget> {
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
                        ? 'Deslize para encerrar pedido'
                        : 'Aguardando retorno da embarcação',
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
                                await widget.onEncerrarPedido();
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
                              Icons.check_circle_outline,
                              color: Colors.white,
                              size: 24,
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
