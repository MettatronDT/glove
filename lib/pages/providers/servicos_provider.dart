import 'package:flutter/material.dart';

class ServicosProvider extends ChangeNotifier {
  double _ganhoMes = 0;
  final Map<int, double> ganhosPorServico = {};
  double get ganhoMes => _ganhoMes;
  double ganhoServico(int id) => ganhosPorServico[id] ?? 0.0;

  void atualizarGanhosPorServico(Map<int, double> ganhos) {
    ganhosPorServico
      ..clear()
      ..addAll(ganhos);

    _ganhoMes = ganhos.values.fold(0.0, (prev, e) => prev + e);
    notifyListeners();
  }
}