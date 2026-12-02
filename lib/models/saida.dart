import 'package:frontend/models/embarcacao.dart';
import 'package:intl/intl.dart';

class Saida extends Embarcacao {
  String responsavel;
  DateTime horarioSaidaBruto;
  DateTime horarioPrevistoBruto;
  DateTime? horarioRetornoBruto;

  Saida({
    required super.embarcacao,
    required super.dono,
    required super.telefone,
    required this.responsavel,
    required this.horarioSaidaBruto,
    required this.horarioPrevistoBruto,
    this.horarioRetornoBruto,
  });

  String get horarioSaida => DateFormat('HH:mm').format(horarioSaidaBruto);

  String get horarioPrevisto =>
      DateFormat('HH:mm').format(horarioPrevistoBruto);

  String get horarioRetorno => horarioRetornoBruto != null
      ? DateFormat('HH:mm').format(horarioRetornoBruto!)
      : '--:--';

  factory Saida.fromJson(Map<String, dynamic> json) {
    final boat = json['boat'] is Map
        ? Map<String, dynamic>.from(json['boat'])
        : <String, dynamic>{};

    final client = json['client'] is Map
        ? Map<String, dynamic>.from(json['client'])
        : <String, dynamic>{};

    final dataSaida =
        DateTime.tryParse((json['date'] ?? json['createdAt'] ?? '').toString())
            ?.toLocal() ??
        DateTime.now();

    final nomeBarco =
        (boat['name'] ?? boat['nome'] ?? json['boatName'] ?? 'Embarcação')
            .toString();

    final nomeDono =
        (client['name'] ?? client['nome'] ?? json['dono'] ?? 'Proprietário')
            .toString();

    final telefone =
        (client['phone'] ?? client['telefone'] ?? json['telefone'] ?? '')
            .toString();

    return Saida(
      embarcacao: nomeBarco,
      dono: nomeDono,
      telefone: telefone,
      responsavel: (json['responsibleEmail'] ?? json['responsavel'] ?? '')
          .toString(),
      horarioSaidaBruto: dataSaida,
      horarioPrevistoBruto: dataSaida,
      horarioRetornoBruto: null,
    );
  }
}
