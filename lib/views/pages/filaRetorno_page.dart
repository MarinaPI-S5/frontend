import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:frontend/data/session/session_store.dart';
import 'package:frontend/models/saida.dart';
import 'package:frontend/views/widgets/retornoCard.dart';
import 'package:http/http.dart' as http;

class FilaretornoPage extends StatefulWidget {
  const FilaretornoPage({super.key});

  @override
  State<FilaretornoPage> createState() => _FilaretornoPageState();
}

class _FilaretornoPageState extends State<FilaretornoPage> {
  static const String _baseUrl = 'http://localhost:3000/api/v1';

  bool _isLoading = true;
  String? _erro;
  List<Saida> _saidas = [];

  @override
  void initState() {
    super.initState();
    _buscarRetornos();
  }

  Future<void> _buscarRetornos() async {
    setState(() {
      _isLoading = true;
      _erro = null;
    });

    try {
      final token = SessionStore.current?.token.trim() ?? '';

      final response = await http.get(
        Uri.parse('$_baseUrl/departure'),
        headers: {
          'Content-Type': 'application/json',
          if (token.isNotEmpty) 'Authorization': 'Bearer $token',
        },
      );

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw Exception('Erro ao buscar embarcações (${response.statusCode})');
      }

      final decoded = jsonDecode(response.body);

      final List<dynamic> listaBruta;

      if (decoded is List) {
        listaBruta = decoded;
      } else if (decoded is Map) {
        final candidato =
            decoded['data'] ??
            decoded['departures'] ??
            decoded['pedidos'] ??
            decoded['items'];

        listaBruta = candidato is List ? candidato : [];
      } else {
        listaBruta = [];
      }

      final saidas = listaBruta
          .whereType<Map>()
          .where((item) => item['status']?.toString() == 'navegando')
          .map((item) => Saida.fromJson(Map<String, dynamic>.from(item)))
          .toList();

      if (!mounted) return;

      setState(() {
        _saidas = saidas;
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        _erro = e.toString().replaceFirst('Exception: ', '');
      });
    } finally {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Fila de Retornos'),
        actions: [
          IconButton(
            onPressed: _buscarRetornos,
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        color: Colors.white,
        child: _isLoading
            ? const Center(child: CircularProgressIndicator())
            : _erro != null
            ? Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(_erro!),
                    const SizedBox(height: 12),
                    ElevatedButton(
                      onPressed: _buscarRetornos,
                      child: const Text('Tentar novamente'),
                    ),
                  ],
                ),
              )
            : RefreshIndicator(
                onRefresh: _buscarRetornos,
                child: _saidas.isEmpty
                    ? ListView(
                        children: const [
                          SizedBox(height: 120),
                          Center(
                            child: Text(
                              'Nenhuma embarcação navegando no momento.',
                            ),
                          ),
                        ],
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(8),
                        itemCount: _saidas.length,
                        itemBuilder: (context, index) {
                          final saidaAtual = _saidas[index];

                          return Padding(
                            padding: const EdgeInsets.only(bottom: 30),
                            child: Center(
                              child: Retornocard(saida: saidaAtual),
                            ),
                          );
                        },
                      ),
              ),
      ),
    );
  }
}
