import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class SQLiteHelper {
  static final SQLiteHelper _instance = SQLiteHelper._internal();
  factory SQLiteHelper() => _instance;
  SQLiteHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB();
    return _database!;
  }

  Future<Database> _initDB() async {
    final databasePath = await getDatabasesPath();
    final path = join(databasePath, 'database.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE IF NOT EXISTS servicos (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        titulo TEXT NOT NULL,
        valor REAL NOT NULL CHECK (valor >= 0),
        dia_vr_mes INTEGER NOT NULL CHECK (dia_vr_mes BETWEEN 1 AND 31)
      )
    ''');
    await db.execute('''
      CREATE TABLE IF NOT EXISTS servico_pares (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        data DATETIME DEFAULT CURRENT_TIMESTAMP,
        servico_id INTEGER NOT NULL,
        quantidade INTEGER NOT NULL,
        valor REAL NOT NULL,
        FOREIGN KEY (servico_id) REFERENCES servicos(id)
      )
    ''');
  }

  // CRUD destinado para serviços
  Future<int> adicionarServico(Map<String, dynamic> servico) async {
    final db = await database;
    return await db.insert('servicos', servico);
  }

  Future<List<Map<String, dynamic>>> obterServicos() async {
    final db = await database;
    return await db.query('servicos');
  }

  Future<int> atualizarServico(Map<String, dynamic> servico, int id) async {
    final db = await database;
    return await db.update(
      'servicos',
      servico,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> deletarServico(int id) async {
    final db = await database;
    return await db.delete(
      'servicos',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // CRUD destinado para pares feitos no dia
  Future<int> adicionarParServico(Map<String, dynamic> parServico) async {
    final db = await database;
    return await db.insert('servico_pares', parServico);
  }

  Future<List<Map<String, dynamic>>> obterParesServico(
    int servicoId, String mesAno) async {
    final db = await database;

    final partes = mesAno.split('/');
    int mes = int.parse(partes[0]);
    int ano = int.parse(partes[1]);

    final servico = await db.query(
      'servicos',
      where: 'id = ?',
      whereArgs: [servicoId],
      limit: 1,
    );
    final diaVirada = servico.first['dia_vr_mes'] as int;
    final dataInicial = DateTime(ano, mes, diaVirada);
    final dataFinal = DateTime(ano, mes + 1, diaVirada);

    return await db.rawQuery('''
      SELECT *
      FROM servico_pares
      WHERE servico_id = ?
        AND date(data) >= date(?)
        AND date(data) < date(?)
      ORDER BY data DESC
    ''', [
      servicoId,
      dataInicial.toIso8601String(),
      dataFinal.toIso8601String(),
    ]);
  }

  Future<int> deletarParServico(int id) async {
    final db = await database;
    return await db.delete(
      'servico_pares',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<List<Map<String, dynamic>>> buscarMesesDisponiveis(int servicoId) async {
    final dbx = await database;
    final rows = await dbx.rawQuery('''
      SELECT DISTINCT data
      FROM servico_pares
      WHERE servico_id = ?
      ORDER BY data DESC
    ''', [servicoId]);
    final datas = rows
        .map((r) => Map<String, dynamic>.from(r))
        .toList(growable: true);
    return datas;
  }
}
