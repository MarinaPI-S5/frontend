import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:frontend/models/embarcacao.dart';
import 'package:frontend/viewmodels/agendamento_viewmodel.dart';

class AppFormField extends StatelessWidget {
  final String label;
  final IconData icon;
  final TextEditingController? controller;
  final String? Function(String?)? validator;
  final TextInputType keyboardType;
  final bool obscureText;
  final bool enabled;
  final Widget? suffixIcon;
  final List<TextInputFormatter>? inputFormatters;
  final String? hintText;

  const AppFormField({
    super.key,
    required this.label,
    required this.icon,
    this.controller,
    this.validator,
    this.keyboardType = TextInputType.text,
    this.obscureText = false,
    this.enabled = true,
    this.suffixIcon,
    this.inputFormatters,
    this.hintText,
  });

  @override
  Widget build(BuildContext context) {
    return TextFormField(
      enabled: enabled,
      keyboardType: keyboardType,
      obscureText: obscureText,
      controller: controller,
      validator: validator,
      inputFormatters: inputFormatters,
      decoration: InputDecoration(
        labelText: label,
        hintText: hintText,
        prefixIcon: Icon(icon),
        suffixIcon: suffixIcon,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(10)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(10),
          borderSide: const BorderSide(color: Colors.black, width: 2),
        ),
        floatingLabelStyle: const TextStyle(color: Colors.black),
      ),
    );
  }
}

class EmbarcacaoSelectorField extends StatelessWidget {
  final AgendamentoViewModel viewModel;
  final bool isSubmitting;

  const EmbarcacaoSelectorField({
    super.key,
    required this.viewModel,
    required this.isSubmitting,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: viewModel.isLoadingEmbarcacoesNotifier,
      builder: (context, isLoading, _) {
        if (isLoading) {
          return InputDecorator(
            decoration: InputDecoration(
              labelText: 'Nome da Embarcação',
              prefixIcon: const Icon(Icons.directions_boat),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(10),
              ),
            ),
            child: const Row(
              children: [
                SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                SizedBox(width: 12),
                Text('Carregando embarcações...'),
              ],
            ),
          );
        }

        return ValueListenableBuilder<List<EmbarcacaoCadastrada>>(
          valueListenable: viewModel.embarcacoesNotifier,
          builder: (context, embarcacoes, _) {
            return ValueListenableBuilder<EmbarcacaoCadastrada?>(
              valueListenable: viewModel.embarcacaoSelecionadaNotifier,
              builder: (context, selecionada, _) {
                final erroApi = viewModel.erroEmbarcacoesNotifier.value;
                final valorValido =
                    selecionada != null && embarcacoes.contains(selecionada)
                    ? selecionada
                    : (embarcacoes.isNotEmpty ? embarcacoes.first : null);

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    DropdownButtonFormField<EmbarcacaoCadastrada>(
                      value: valorValido,
                      isExpanded: true,
                      validator: viewModel.validateEmbarcacao,
                      decoration: InputDecoration(
                        labelText: 'Nome da Embarcação',
                        prefixIcon: const Icon(Icons.directions_boat),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(10),
                          borderSide: const BorderSide(
                            color: Colors.black,
                            width: 2,
                          ),
                        ),
                        floatingLabelStyle: const TextStyle(
                          color: Colors.black,
                        ),
                      ),
                      hint: Text(
                        embarcacoes.isEmpty
                            ? 'Nenhuma embarcação cadastrada'
                            : 'Selecione a embarcação',
                      ),
                      items: embarcacoes.map((emb) {
                        return DropdownMenuItem<EmbarcacaoCadastrada>(
                          value: emb,
                          child: Text(
                            emb.embarcacao,
                            overflow: TextOverflow.ellipsis,
                          ),
                        );
                      }).toList(),
                      onChanged: (isSubmitting || embarcacoes.isEmpty)
                          ? null
                          : viewModel.selecionarEmbarcacao,
                    ),
                    if (erroApi != null && erroApi.isNotEmpty) ...[
                      const SizedBox(height: 6),
                      Text(
                        erroApi,
                        style: const TextStyle(color: Colors.red, fontSize: 12),
                      ),
                    ] else if (embarcacoes.isEmpty) ...[
                      const SizedBox(height: 6),
                      const Text(
                        'Cadastre uma embarcação antes de agendar.',
                        style: TextStyle(color: Colors.black54, fontSize: 12),
                      ),
                    ],
                  ],
                );
              },
            );
          },
        );
      },
    );
  }
}

class PedidoItemTile extends StatelessWidget {
  final dynamic item;
  final bool enabled;
  final ValueChanged<bool?> onToggle;
  final VoidCallback onIncrement;
  final VoidCallback onDecrement;

  const PedidoItemTile({
    super.key,
    required this.item,
    required this.enabled,
    required this.onToggle,
    required this.onIncrement,
    required this.onDecrement,
  });

  @override
  Widget build(BuildContext context) {
    final bool selecionado = item.selecionado;
    final bool podeAlterarQtd = enabled && selecionado;

    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6.0),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Row(
            children: [
              Checkbox(
                value: selecionado,
                onChanged: enabled ? onToggle : null,
              ),
              Text(item.nome, style: const TextStyle(fontSize: 16)),
            ],
          ),
          Row(
            children: [
              InkWell(
                onTap: podeAlterarQtd ? onDecrement : null,
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Text(
                    '-',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: podeAlterarQtd ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              Text(
                selecionado ? '${item.quantidade}' : 'Quantidade',
                style: TextStyle(
                  fontSize: 14,
                  color: selecionado ? Colors.black : Colors.grey,
                ),
              ),
              const SizedBox(width: 8),
              InkWell(
                onTap: podeAlterarQtd ? onIncrement : null,
                child: Padding(
                  padding: const EdgeInsets.all(4.0),
                  child: Text(
                    '+',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: podeAlterarQtd ? Colors.black : Colors.grey,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
