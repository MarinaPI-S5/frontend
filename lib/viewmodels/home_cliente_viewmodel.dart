import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:frontend/data/repositores/embarcacao_repository.dart';
import 'package:frontend/data/session/pedido_store.dart';
import 'package:frontend/data/session/session_store.dart';
import 'package:frontend/models/auth_session.dart';
import 'package:frontend/models/pedido.dart';
import 'package:http/http.dart' as http;

typedef MapaNomesBarcos = Map<String, String>;

class HomeClienteViewModel {
  static const String _baseUrl = 'http://localhost:3000/api/v1';

  final EmbarcacaoRepository _embarcacaoRepository;

  HomeClienteViewModel({EmbarcacaoRepository? embarcacaoRepository})
    : _embarcacaoRepository = embarcacaoRepository ?? EmbarcacaoRepository();

  final ValueNotifier<bool> isLoadingNotifier = ValueNotifier<bool>(false);
  final ValueNotifier<String?> erroNotifier = ValueNotifier<String?>(null);
  final ValueNotifier<List<Pedido>> pedidosNotifier =
      ValueNotifier<List<Pedido>>([]);

  String? _ultimoUsuarioCarregado;

  void init() {
    SessionStore.notifier.addListener(_onSessionChanged);
    PedidoStore.notifier.addListener(_onPedidosStoreChanged);
    carregarHistorico(forcar: true);
  }

  void _onSessionChanged() {
    if (_chaveUsuario(SessionStore.current) != _ultimoUsuarioCarregado) {
      carregarHistorico(forcar: true);
    }
  }

  void _onPedidosStoreChanged() {
    pedidosNotifier.value = _ordenarMaisRecentesPrimeiro(
      PedidoStore.notifier.value,
    );
  }

  String? _chaveUsuario(AuthSession? session) {
    if (session == null) return null;
    final id = session.user.id.trim();
    if (id.isNotEmpty) return id;
    final email = session.user.email.trim().toLowerCase();
    return email.isNotEmpty ? email : null;
  }

  List<Pedido> _ordenarMaisRecentesPrimeiro(List<Pedido> lista) {
    final copia = List<Pedido>.from(lista);
    copia.sort((a, b) => b.horarioBrutoPedido.compareTo(a.horarioBrutoPedido));
    return copia;
  }

  List<dynamic> _extrairLista(String body) {
    if (body.trim().isEmpty) return const [];
    final decoded = jsonDecode(body);
    if (decoded is List) return decoded;
    if (decoded is Map) {
      final candidato =
          decoded['data'] ??
          decoded['departures'] ??
          decoded['pedidos'] ??
          decoded['items'];
      if (candidato is List) return candidato;
    }
    return const [];
  }

  bool _nomeGenerico(String nome) {
    final n = nome.trim().toLowerCase();
    return n.isEmpty ||
        n == 'embarcação' ||
        n == 'embarcacao' ||
        n == 'string' ||
        n.startsWith('barco (');
  }

  bool _pareceObjectId(String valor) {
    return RegExp(r'^[a-fA-F0-9]{24}$').hasMatch(valor.trim());
  }

  Future<MapaNomesBarcos> _buscarMapaEmbarcacoes(String userId) async {
    final MapaNomesBarcos mapa = {};
    try {
      final barcos = await _embarcacaoRepository.listarEmbarcacoesPorCliente(
        userId,
      );
      for (final b in barcos) {
        final id = b.id?.trim() ?? '';
        final nome = b.embarcacao.trim();
        if (id.isNotEmpty && !_nomeGenerico(nome)) {
          mapa[id] = nome;
        }
      }
    } catch (_) {}
    return mapa;
  }

  Pedido _enriquecer(
    Pedido api,
    Map<String, Pedido> cachePorId,
    MapaNomesBarcos nomesBarcosPorId,
  ) {
    final idApi = api.id?.trim() ?? '';
    final anterior = idApi.isNotEmpty ? cachePorId[idApi] : null;
    final boatId = (api.boatId ?? anterior?.boatId ?? '').trim();

    var nomeBarco = api.embarcacao.trim();

    if (boatId.isNotEmpty && nomesBarcosPorId.containsKey(boatId)) {
      nomeBarco = nomesBarcosPorId[boatId]!;
    } else if (nomesBarcosPorId.containsKey(nomeBarco)) {
      nomeBarco = nomesBarcosPorId[nomeBarco]!;
    } else if (_nomeGenerico(nomeBarco) || _pareceObjectId(nomeBarco)) {
      if (anterior != null &&
          !_nomeGenerico(anterior.embarcacao) &&
          !_pareceObjectId(anterior.embarcacao)) {
        nomeBarco = anterior.embarcacao.trim();
      } else {
        for (final entry in nomesBarcosPorId.entries) {
          if (nomeBarco.contains(entry.key) || boatId.contains(entry.key)) {
            nomeBarco = entry.value;
            break;
          }
        }
      }
    }

    if (_nomeGenerico(nomeBarco) || _pareceObjectId(nomeBarco)) {
      nomeBarco = 'Embarcação';
    }

    return Pedido(
      id: api.id ?? anterior?.id,
      clientId: api.clientId ?? anterior?.clientId,
      boatId: boatId.isNotEmpty ? boatId : null,
      embarcacao: nomeBarco,
      dono: api.dono.trim().isNotEmpty && api.dono != 'Cliente'
          ? api.dono
          : (anterior?.dono ?? api.dono),
      telefone: api.telefone.trim().isNotEmpty
          ? api.telefone
          : (anterior?.telefone ?? ''),
      responsavel:
          api.responsavel.trim().isNotEmpty && api.responsavel != 'Cliente'
          ? api.responsavel
          : (anterior?.responsavel ?? api.responsavel),
      qtdItens: api.qtdItens > 0 ? api.qtdItens : (anterior?.qtdItens ?? 0),
      valor: api.valor > 0 ? api.valor : (anterior?.valor ?? 0.0),
      horarioBrutoPedido: api.horarioBrutoPedido,
      status: api.status,
      motivo: api.motivo ?? anterior?.motivo,
      itens: api.itens.isNotEmpty ? api.itens : (anterior?.itens ?? const []),
    );
  }

  Future<void> carregarHistorico({bool forcar = false}) async {
    final session = SessionStore.current;
    final userId = session?.user.id.trim() ?? '';
    final token = session?.token.trim() ?? '';
    final chave = _chaveUsuario(session);

    if (chave == null) {
      PedidoStore.limpar();
      _ultimoUsuarioCarregado = null;
      erroNotifier.value = null;
      isLoadingNotifier.value = false;
      pedidosNotifier.value = const [];
      return;
    }

    if (!forcar &&
        _ultimoUsuarioCarregado == chave &&
        !isLoadingNotifier.value) {
      return;
    }

    await PedidoStore.carregarDoCacheUsuario(chave);
    final ordenadosCache = _ordenarMaisRecentesPrimeiro(
      PedidoStore.notifier.value,
    );
    if (ordenadosCache.isNotEmpty) {
      await PedidoStore.definirPedidosUsuario(chave, ordenadosCache);
    }
    pedidosNotifier.value = ordenadosCache;

    if (userId.isEmpty) {
      _ultimoUsuarioCarregado = chave;
      return;
    }

    isLoadingNotifier.value = true;
    erroNotifier.value = null;

    try {
      final response = await http.get(
        Uri.parse('$_baseUrl/departure/client/$userId'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode == 400 || response.statusCode == 404) {
        if (PedidoStore.notifier.value.isEmpty) {
          await PedidoStore.definirPedidosUsuario(chave, const []);
          pedidosNotifier.value = const [];
        }
        _ultimoUsuarioCarregado = chave;
        return;
      }

      if (response.statusCode == 403) {
        _ultimoUsuarioCarregado = chave;
        if (pedidosNotifier.value.isEmpty) {
          erroNotifier.value =
              'Sem permissão (403) para consultar o histórico no servidor.';
        }
        return;
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Erro ao carregar histórico (${response.statusCode})');
      }

      final cachePorId = <String, Pedido>{
        for (final p in PedidoStore.notifier.value)
          if ((p.id?.trim() ?? '').isNotEmpty) p.id!.trim(): p,
      };

      final nomesBarcosPorId = await _buscarMapaEmbarcacoes(userId);
      final listaBruta = _extrairLista(response.body);

      final pedidosApi = _ordenarMaisRecentesPrimeiro(
        listaBruta
            .whereType()
            .map(
              (item) => _enriquecer(
                Pedido.fromJson(Map<String, dynamic>.from(item)),
                cachePorId,
                nomesBarcosPorId,
              ),
            )
            .toList(),
      );

      if (pedidosApi.isNotEmpty) {
        await PedidoStore.definirPedidosUsuario(chave, pedidosApi);
        pedidosNotifier.value = pedidosApi;
      } else if (PedidoStore.notifier.value.isEmpty) {
        await PedidoStore.definirPedidosUsuario(chave, const []);
        pedidosNotifier.value = const [];
      }

      _ultimoUsuarioCarregado = chave;
    } catch (e) {
      erroNotifier.value = e.toString().replaceFirst('Exception: ', '');
    } finally {
      isLoadingNotifier.value = false;
    }
  }

  void dispose() {
    SessionStore.notifier.removeListener(_onSessionChanged);
    PedidoStore.notifier.removeListener(_onPedidosStoreChanged);
    isLoadingNotifier.dispose();
    erroNotifier.dispose();
    pedidosNotifier.dispose();
  }
}
