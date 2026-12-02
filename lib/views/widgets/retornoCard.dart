import 'package:flutter/material.dart';
import 'package:frontend/models/saida.dart';
import 'package:frontend/views/widgets/messageButton.dart';
import 'package:frontend/views/widgets/statusBadge.dart';

class Retornocard extends StatelessWidget {
  final Saida saida;

  const Retornocard({super.key, required this.saida});

  @override
  Widget build(BuildContext context) {
    final retornou = saida.horarioRetorno != "--:--";

    return ConstrainedBox(
      constraints: const BoxConstraints(maxWidth: 600),
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          border: Border.all(color: Colors.grey.shade300, width: 0.8),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Expanded(
                  child: Text(
                    saida.embarcacao,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontSize: 21,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF111827),
                    ),
                  ),
                ),
                const SizedBox(width: 10),
                StatusBadge(concluido: retornou),
              ],
            ),

            const SizedBox(height: 20),

            _linha('Responsável', saida.responsavel),
            _linha('Dono', saida.dono),
            _linha('Horário de saída', saida.horarioSaida),
            _linha('Retorno previsto', saida.horarioPrevisto),
            _linha('Retorno efetivo', saida.horarioRetorno),
            _linha('Telefone', saida.telefone),

            const SizedBox(height: 18),

            Align(alignment: Alignment.centerRight, child: Messagebutton()),
          ],
        ),
      ),
    );
  }

  Widget _linha(String titulo, String valor) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 5,
            child: Text(
              titulo,
              style: const TextStyle(fontSize: 15, color: Colors.grey),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            flex: 5,
            child: Text(
              valor,
              textAlign: TextAlign.end,
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.w500,
                color: Color(0xFF1F2937),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
