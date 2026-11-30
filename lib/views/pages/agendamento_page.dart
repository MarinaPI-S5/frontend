import 'package:flutter/material.dart';
import 'package:frontend/viewmodels/agendamento_viewmodel.dart';
import 'package:frontend/views/pages/pedidoProgress_page.dart';
import 'package:frontend/views/widgets/agendamento_widgets.dart';
import 'package:frontend/views/widgets/headerCard.dart';

class AgendamentoPage extends StatefulWidget {
  const AgendamentoPage({super.key});

  @override
  State<AgendamentoPage> createState() => _AgendamentoPageState();
}

class _AgendamentoPageState extends State<AgendamentoPage> {
  final _viewModel = AgendamentoViewModel();

  final _proprietarioController = TextEditingController();
  final _responsavelController = TextEditingController();
  final _dataController = TextEditingController();

  final _formKey = GlobalKey<FormState>();
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    _viewModel.proprietarioNotifier.addListener(_onProprietarioChanged);
    _viewModel.carregarDadosIniciais();
  }

  void _onProprietarioChanged() {
    final novoNome = _viewModel.proprietarioNotifier.value;
    if (_proprietarioController.text != novoNome) {
      _proprietarioController.text = novoNome;
    }
  }

  @override
  void dispose() {
    _viewModel.proprietarioNotifier.removeListener(_onProprietarioChanged);
    _proprietarioController.dispose();
    _responsavelController.dispose();
    _dataController.dispose();
    _viewModel.dispose();
    super.dispose();
  }

  Future<void> _aoConcluirAgendamento() async {
    if (_isSubmitting) return;

    final isValid = _formKey.currentState?.validate() ?? false;
    if (!isValid) return;

    setState(() => _isSubmitting = true);

    try {
      final novoPedido = await _viewModel.concluirAgendamento(
        proprietario: _proprietarioController.text,
        responsavel: _responsavelController.text,
        dataTexto: _dataController.text,
      );

      if (!mounted) return;

      if (novoPedido == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Não foi possível concluir o agendamento.'),
          ),
        );
        return;
      }

      await Navigator.of(context).push(
        MaterialPageRoute(
          builder: (_) => PedidoProgressPage(pedido: novoPedido),
        ),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Erro ao salvar pedido: $e')));
    } finally {
      if (mounted) {
        setState(() => _isSubmitting = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final valorFormatado = _viewModel.valorTotal
        .toStringAsFixed(2)
        .replaceAll('.', ',');

    return Scaffold(
      backgroundColor: Colors.white,
      body: Column(
        children: [
          CustomHeader(
            title: 'Agendar serviço',
            showBackButton: true,
            onBackPressed: () => Navigator.maybePop(context),
          ),
          Expanded(
            child: SafeArea(
              top: false,
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(16),
                child: Form(
                  key: _formKey,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const SizedBox(height: 8),
                      AppFormField(
                        label: 'Proprietario',
                        icon: Icons.person,
                        enabled: !_isSubmitting,
                        validator: _viewModel.validateProprietario,
                        controller: _proprietarioController,
                      ),
                      const SizedBox(height: 16),
                      AppFormField(
                        label: 'Responsável',
                        icon: Icons.person,
                        enabled: !_isSubmitting,
                        validator: _viewModel.validateResponsavel,
                        controller: _responsavelController,
                      ),
                      const SizedBox(height: 16),
                      EmbarcacaoSelectorField(
                        viewModel: _viewModel,
                        isSubmitting: _isSubmitting,
                      ),
                      const SizedBox(height: 16),
                      AppFormField(
                        label: 'Data do agendamento',
                        icon: Icons.calendar_today,
                        enabled: !_isSubmitting,
                        keyboardType: TextInputType.number,
                        inputFormatters: [_viewModel.dateMaskFormatter],
                        validator: _viewModel.validateData,
                        controller: _dataController,
                        hintText: 'DD/MM/AAAA',
                      ),
                      const SizedBox(height: 24),
                      const Text(
                        'Pedido',
                        style: TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 8),
                      ListView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        itemCount: _viewModel.itensDisponiveis.length,
                        itemBuilder: (context, index) {
                          final item = _viewModel.itensDisponiveis[index];
                          return PedidoItemTile(
                            item: item,
                            enabled: !_isSubmitting,
                            onToggle: (value) => setState(
                              () => _viewModel.toggleItemSelecao(item, value),
                            ),
                            onIncrement: () => setState(
                              () => _viewModel.incrementarQuantidade(item),
                            ),
                            onDecrement: () => setState(
                              () => _viewModel.decrementarQuantidade(item),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Text(
                        'VALOR TOTAL: R\$ $valorFormatado',
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.black,
                        ),
                      ),
                      const SizedBox(height: 24),
                      ElevatedButton(
                        onPressed: _isSubmitting
                            ? null
                            : _aoConcluirAgendamento,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.green,
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(10),
                          ),
                        ),
                        child: _isSubmitting
                            ? const SizedBox(
                                width: 22,
                                height: 22,
                                child: CircularProgressIndicator(
                                  strokeWidth: 2,
                                  color: Colors.white,
                                ),
                              )
                            : const Text(
                                'Concluir Agendamento',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
