import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:glove/helpers/sqlite_helper.dart';
import 'package:glove/pages/providers/servicos_provider.dart';
import 'package:glove/pages/servico.dart';
import 'package:glove/pages/widgets/capp_bar.dart';
import 'package:glove/pages/widgets/ctext_field.dart';
import 'package:intl/intl.dart';
import 'package:mask_text_input_formatter/mask_text_input_formatter.dart';
import 'package:provider/provider.dart';

class ListaServicos extends StatefulWidget {
  const ListaServicos({super.key});

  @override
  State<ListaServicos> createState() => _ListaServicosState();
}

class _ListaServicosState extends State<ListaServicos> {
  late Future<List<Map<String, dynamic>>> _servicosFuture = Future.value([]);
  final TextEditingController txtTitulo = TextEditingController();
  final TextEditingController txtValor = TextEditingController();
  final TextEditingController txtDiaMes = TextEditingController();
  final SQLiteHelper db = SQLiteHelper();
  final NumberFormat _formatadorReal = NumberFormat.currency(locale: 'pt_BR', symbol: 'R\$');
  final NumberFormat formatadorBr = NumberFormat.currency(locale: 'pt_BR', symbol: '', decimalDigits: 2);

  @override
  void initState() {
    super.initState();
    _servicosFuture = carregarServicos();
  }

  final datetimeFormatter = MaskTextInputFormatter(
    mask: '##/##/####',
    filter: {"#": RegExp(r'[0-9]')},
    type: MaskAutoCompletionType.lazy,
  );

  Future<List<Map<String, dynamic>>> carregarServicos() async {
    final mesAtual = DateFormat('MM/yyyy').format(DateTime.now());
    final listaServicos = await db.obterServicos();

    final Map<int, double> ganhosMap = {};

    for (var servico in listaServicos) {
      double totalServico = 0.0;
      final pares = await db.obterParesServico(servico['id'], mesAtual);
      for (var par in pares) {
        totalServico += (par['quantidade'] * par['valor']);
      }
      ganhosMap[servico['id'] as int] = totalServico;
    }

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ServicosProvider>().atualizarGanhosPorServico(ganhosMap);
    });

    setState(() {
      _servicosFuture = Future.value(listaServicos);
    });

    return listaServicos;
  }

  Future<void> _deletarServico(int id) async {
    await db.deletarServico(id);
    carregarServicos();
  }

  Future<void> exibirDialogAdicionarEditarServico({
    required String tituloDialogo,
    Map<String, dynamic>? servicoParaEditar,
  }) async {
    if (servicoParaEditar != null) {
      txtTitulo.text = servicoParaEditar['titulo'] ?? '';
      txtDiaMes.text = servicoParaEditar['dia_vr_mes'].toString();
      dynamic valorBruto = servicoParaEditar['valor'];
      double valorDouble;

      if (valorBruto is int) {
        valorDouble = valorBruto.toDouble();
      } else if (valorBruto is double) {
        valorDouble = valorBruto;
      } else {
        valorDouble = double.tryParse(valorBruto?.toString() ?? '') ?? 0.0;
      }

      txtValor.text = formatadorBr.format(valorDouble);
    } else {
      txtTitulo.clear();
      txtValor.clear();
      txtDiaMes.text = '5';
    }

    double parseValorDouble(String valor) {
      String textoSemMilhar = valor.replaceAll('.', '');
      String textoFormatado = textoSemMilhar.replaceAll(',', '.');
      return double.tryParse(textoFormatado) ?? 0.0;
    }

    onConfirm() async {
      double valorConvertido = parseValorDouble(txtValor.text);
      if (servicoParaEditar == null) {
        await db.adicionarServico({
          'titulo': txtTitulo.text,
          'valor': valorConvertido,
          'dia_vr_mes ': int.parse(txtDiaMes.text)
        });
      } else {
        await db.atualizarServico({
          'titulo': txtTitulo.text,
          'valor': valorConvertido,
          'dia_vr_mes': int.parse(txtDiaMes.text)
        }, servicoParaEditar['id']);
      }
      carregarServicos();
      Navigator.of(context).pop();
    }

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Text(tituloDialogo),
        content: SizedBox(
          width: MediaQuery.of(context).size.width * 0.8,
          height: MediaQuery.of(context).size.height * 0.25,
          child: Column(
            spacing: 15,
            children: [
              CtextField(
                label: "Titulo",
                controller: txtTitulo,
                prefixIcon: Icons.title,
              ),
              CtextField(
                label: "Valor por par",
                controller: txtValor,
                prefixIcon: Icons.attach_money,
                keyboardType: TextInputType.numberWithOptions(decimal: true),
                inputFormatters: [
                  FilteringTextInputFormatter.allow(RegExp(r'[\d,]')),
                ],
              ),
              CtextField(
                label: "Dia de fechamento do mês",
                controller: txtDiaMes,
                prefixIcon: Icons.calendar_month_outlined,
                keyboardType: TextInputType.datetime,
                inputFormatters: [
                  datetimeFormatter,
                  FilteringTextInputFormatter.allow(RegExp(r'[\d]')),
                ],
              ),
            ],
          ),
        ),
        actions: [
          TextButton.icon(
            onPressed: () => Navigator.pop(context),
            icon: Icon(Icons.close, color: Colors.grey, size: 20),
            label: Text('Cancelar', style: TextStyle(fontSize: 16)),
          ),
          TextButton.icon(
            onPressed: onConfirm,
            icon: Icon(Icons.check_circle, color: Colors.deepPurple, size: 20),
            label: Text(servicoParaEditar == null ? 'Adicionar' : 'Salvar', style: TextStyle(fontSize: 16)),
          ),
        ],
      ),
    );
  }

  Future<void> abrirDialogEditarExcluir(Map<String, dynamic> servico, String selecao) async {
    switch (selecao) {
      case 'editar':
        await exibirDialogAdicionarEditarServico(
          tituloDialogo: 'Editar Serviço',
          servicoParaEditar: servico,
        );
        break;

      case 'excluir':
        final confirmacao = await showDialog<bool>(
          context: context,
          builder: (_) => AlertDialog(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            title: Text('Confirmar Exclusão'),
            content: Text('Deseja realmente excluir o serviço "${servico['titulo']}"?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text('Excluir', style: TextStyle(color: Colors.red)),
              ),
            ],
          ),
        );

        if (confirmacao == true) {
          await _deletarServico(servico['id']);
        }
        break;
    }
  }

  Widget listaServicos(List<Map<String, dynamic>> lista) {
    final mesAtual = DateFormat('MM/yyyy').format(DateTime.now());

    return ListView.builder(
      itemCount: lista.length,
      itemBuilder: (_, index) {
        final servico = lista[index];

        return FutureBuilder<List<Map<String, dynamic>>>(
          future: db.obterParesServico(servico['id'], mesAtual),
          builder: (_, snapshot) {
            if (!snapshot.hasData) {
              return SizedBox.shrink();
            }
            final prov = context.watch<ServicosProvider>();
            final ganhoDoServico = prov.ganhoServico(servico['id']);
            final dataVirada = (DateTime.now().day >= servico['dia_vr_mes'])
                ? '${servico['dia_vr_mes'].toString().padLeft(2, '0')}/${(int.parse(mesAtual.split('/')[0]) + 1).toString().padLeft(2, '0')}'
                : '${servico['dia_vr_mes'].toString().padLeft(2, '0')}/${mesAtual.split('/')[0]}';

            return Padding(
              padding: EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              child: Card(
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
                elevation: 4,
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  leading: CircleAvatar(
                    backgroundColor: Colors.deepPurpleAccent,
                    child: Text(
                      servico['titulo'].toString().substring(0, 1).toUpperCase(),
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                    ),
                  ),
                  title: Text(
                    servico['titulo'],
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      fontSize: 20,
                      color: Colors.indigo,
                    ),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 8),
                      Row(
                        children: [
                          const Icon(Icons.bar_chart, size: 18, color: Colors.blue),
                          const SizedBox(width: 6),
                          Text(
                            "Total ganho: ${_formatadorReal.format(ganhoDoServico)}",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.monetization_on, size: 18, color: Colors.green),
                          const SizedBox(width: 6),
                          Text("Valor por par: ${_formatadorReal.format(servico['valor'])}"),
                        ],
                      ),
                      Row(
                        children: [
                          const Icon(Icons.calendar_month, size: 18, color: Colors.deepPurple),
                          const SizedBox(width: 6),
                          Text("Fechamento: $dataVirada"),
                        ],
                      ),
                    ],
                  ),
                  trailing: PopupMenuButton(
                    itemBuilder: (context) => [
                      const PopupMenuItem(value: 'editar', child: Text("Editar")),
                      const PopupMenuItem(value: 'excluir', child: Text("Excluir")),
                    ],
                    onSelected: (selecao) {
                      abrirDialogEditarExcluir(servico, selecao);
                    },
                  ),
                  onTap: () => Navigator.push(
                    context,
                    MaterialPageRoute(builder: (_) => Servico(servico: servico)),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }

  Widget body() {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Colors.white, Colors.grey[100]!],
        ),
      ),
      child: FutureBuilder<List<Map<String, dynamic>>>(
        future: _servicosFuture,
        builder: (_, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(child: Text('Erro ao carregar serviços.'));
          }

          final lista = snapshot.data ?? [];

          if (lista.isEmpty) {
            return Center(child: Text('Nenhum serviço adicionado.'));
          }

          return SafeArea(child: listaServicos(lista));
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: CappBar(title: "Lista de serviços", context: context),
      floatingActionButton: FloatingActionButton.extended(
        tooltip: 'Adicionar Serviço',
        backgroundColor: Colors.pinkAccent,
        onPressed: () {
          exibirDialogAdicionarEditarServico(tituloDialogo: 'Adicionar Serviço');
        },
        icon: Icon(Icons.add, color: Colors.white),
        label: Text("Serviço", style: TextStyle(color: Colors.white)),
      ),
      body: body(),
    );
  }

  @override
  void dispose() {
    txtTitulo.dispose();
    txtValor.dispose();
    super.dispose();
  }
}