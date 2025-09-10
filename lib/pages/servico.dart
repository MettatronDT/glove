import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:glove/helpers/sqlite_helper.dart';
import 'package:glove/pages/providers/servicos_provider.dart';
import 'package:glove/pages/widgets/capp_bar.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

class Servico extends StatefulWidget {
  final Map<String, dynamic> servico;

  const Servico({
    super.key,
    required this.servico,
  });

  @override
  State<Servico> createState() => _ServicoState();
}

class _ServicoState extends State<Servico> {
  final TextEditingController txtQuantidade = TextEditingController();
  final TextEditingController txtData = TextEditingController();
  final SQLiteHelper db = SQLiteHelper();
  final NumberFormat _formatadorReal = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  DateTime dataSelecionada = DateTime.now();
  List<Map<String, dynamic>> linhas = [];
  List<DateTime> mesesDisponiveis = [];

  final datetimeFormatter = MaskTextInputFormatter(
    mask: '##/##/####',
    filter: {"#": RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  @override
  void initState() {
    super.initState();
    txtData.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    _initPage();
  }

  Future<void> _initPage() async {
    await carregarMesesDisponiveis();
    await carregarTabela();
  }

  bool validarData(String data) {
    try {
      final partes = data.split('/');
      if (partes.length != 3) return false;

      final dia = int.parse(partes[0]);
      final mes = int.parse(partes[1]);
      final ano = int.parse(partes[2]);

      final dataObj = DateTime(ano, mes, dia);
      return dataObj.day == dia && dataObj.month == mes && dataObj.year == ano;
    } catch (_) {
      return false;
    }
  }

  Future<void> carregarTabela() async {
    final mesAno = DateFormat('MM/yyyy').format(dataSelecionada);
    linhas = await db.obterParesServico(widget.servico['id'], mesAno);
    setState(() {});
  }

  Future<void> carregarMesesDisponiveis() async {
    final registros = await db.buscarMesesDisponiveis(widget.servico['id']);
    final diaVrMes = widget.servico['dia_vr_mes'] as int;
    final Set<DateTime> datasDeVirada = {};

    for (var reg in registros) {
      final data = DateTime.parse(reg['data']);
      final inicio = (data.day >= diaVrMes)
          ? DateTime(data.year, data.month, diaVrMes)
          : DateTime(
              data.month == 1 ? data.year - 1 : data.year,
              data.month == 1 ? 12 : data.month - 1,
              diaVrMes,
            );
      datasDeVirada.add(inicio);
    }

    final now = DateTime.now();
    final viradaAtual = (now.day >= diaVrMes)
        ? DateTime(now.year, now.month, diaVrMes)
        : DateTime(
            now.month == 1 ? now.year - 1 : now.year,
            now.month == 1 ? 12 : now.month - 1,
            diaVrMes,
          );
    datasDeVirada.add(viradaAtual);
    final proxMes = (viradaAtual.month == 12) ? 1 : viradaAtual.month + 1;
    final proxAno = (viradaAtual.month == 12) ? viradaAtual.year + 1 : viradaAtual.year;
    final viradaProxima = DateTime(proxAno, proxMes, diaVrMes);
    final calendarioVirou = (now.year != viradaAtual.year) || (now.month != viradaAtual.month);
    if (calendarioVirou) {
      datasDeVirada.add(viradaProxima);
    }
    final List<DateTime> ordenadas = datasDeVirada.toList()
      ..sort((a, b) => b.compareTo(a));

    setState(() {
      mesesDisponiveis = ordenadas;
      dataSelecionada = mesesDisponiveis.isNotEmpty
          ? mesesDisponiveis.first
          : viradaAtual;
    });
  }

  void confirmarExclusao(int id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Excluir'),
        content: const Text('Tem certeza que deseja excluir este registro?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () async {
              await db.deletarParServico(id);
              await carregarTabela();
              Navigator.of(context).pop();
            },
            child: const Text(
              'Excluir',
              style: TextStyle(color: Colors.red),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> adicionarParServico() async {
    if (txtQuantidade.text.isEmpty) {
      mostrarSnackBar('Insira uma quantidade primeiro.');
      return;
    }
    if (txtData.text.isEmpty) {
      mostrarSnackBar('Insira uma data primeiro.');
      return;
    }
    if (!validarData(txtData.text)) {
      mostrarSnackBar('Data inválida.');
      txtData.clear();
      return;
    }

    final dataFormatada = DateFormat('yyyy-MM-dd').format(
      DateTime.parse(txtData.text.split('/').reversed.join('-')),
    );

    await db.adicionarParServico({
      'data': dataFormatada,
      'servico_id': widget.servico['id'],
      'quantidade': int.parse(txtQuantidade.text),
      'valor': widget.servico['valor']
    });

    final mesAtual = DateFormat('MM/yyyy').format(DateTime.now());
    final pares = await db.obterParesServico(widget.servico['id'], mesAtual);
    double total = pares.fold(0.0, (sum, p) => sum + (p['quantidade'] * p['valor']));

    context.read<ServicosProvider>().atualizarGanhosPorServico({
      ...context.read<ServicosProvider>().ganhosPorServico,
      widget.servico['id']: total
    });

    txtQuantidade.clear();
    txtData.text = DateFormat('dd/MM/yyyy').format(DateTime.now());
    await carregarMesesDisponiveis();
    await carregarTabela();
  }

  void mostrarSnackBar(String mensagem) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(mensagem)));
  }

  Widget _formulario() {
    return Padding(
      padding: const EdgeInsets.all(10),
      child: Column(
        children: [
          TextField(
            controller: txtQuantidade,
            keyboardType: const TextInputType.numberWithOptions(decimal: false),
            inputFormatters: [FilteringTextInputFormatter.allow(RegExp(r'[\d]'))],
            decoration: const InputDecoration(labelText: 'Quantidade de pares'),
          ),
          TextField(
            controller: txtData,
            keyboardType: TextInputType.datetime,
            inputFormatters: [datetimeFormatter],
            decoration: const InputDecoration(
              labelText: 'Data (DD/MM/YYYY)',
            ),
          ),
          const SizedBox(height: 10),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              style: ButtonStyle(
                backgroundColor: WidgetStatePropertyAll(Colors.indigoAccent),
                shape: WidgetStatePropertyAll(
                  RoundedRectangleBorder(borderRadius: BorderRadius.circular(5)),
                ),
              ),
              onPressed: adicionarParServico,
              child: const Text('Adicionar'),
            ),
          ),
          DropdownButton<DateTime>(
            isExpanded: true,
            value: dataSelecionada,
            items: mesesDisponiveis.map((mes) {
              return DropdownMenuItem(
                value: mes,
                child: Text(DateFormat('dd/MM/yyyy').format(mes)),
              );
            }).toList(),
            onChanged: (value) async {
              if (value == null) return;
              setState(() => dataSelecionada = value);
              await carregarTabela();
            },
          ),
        ],
      ),
    );
  }

  Widget _tabelaRegistros() {
    return Expanded(
      child: SizedBox(
        width: double.infinity,
        child: SingleChildScrollView(
          child: Container(
            color: Colors.grey[100],
            child: DataTable(
              columns: const [
                DataColumn(label: Text("Data")),
                DataColumn(label: Text("Pares")),
                DataColumn(label: Text("Ganhos\ndo dia")),
              ],
              rows: linhas.map((linha) {
                final data = DateTime.parse(linha['data']);
                final dataFormatada = DateFormat('dd/MM/yyyy').format(data);
                final quantidade = linha['quantidade'];
                final valor = linha['valor'] * quantidade;

                return DataRow(cells: [
                  DataCell(
                    Row(
                      children: [
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.black),
                          onPressed: () => confirmarExclusao(linha['id']),
                        ),
                        Text(dataFormatada),
                      ],
                    ),
                  ),
                  DataCell(Text(quantidade.toString())),
                  DataCell(Text(_formatadorReal.format(valor))),
                ]);
              }).toList(),
            ),
          ),
        ),
      ),
    );
  }

  Widget _tabelaTotais() {
    final totalPares = linhas.fold<int>(
      0,
      (sum, item) => sum + (item['quantidade'] as int),
    );

    final totalValor = linhas.fold<double>(
      0.0,
      (sum, item) =>
          sum + (item['quantidade'] as int) * (item['valor'] as double),
    );

    return SizedBox(
      width: double.infinity,
      child: Container(
        color: Colors.grey[200],
        child: DataTable(
          columns: const [
            DataColumn(label: Text("Total de pares")),
            DataColumn(label: Text("Ganhos do mês")),
          ],
          rows: [
            DataRow(cells: [
              DataCell(Text(totalPares.toString())),
              DataCell(Text(_formatadorReal.format(totalValor))),
            ]),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CappBar(
        title: widget.servico['titulo'],
        context: context,
        backButton: true,
      ),
      body: SafeArea(
        child: Column(
          children: [
            _formulario(),
            _tabelaRegistros(),
            _tabelaTotais(),
          ],
        ),
      ),
    );
  }
}