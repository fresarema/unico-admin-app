import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  // Patrón Singleton para mantener una sola instancia
  static final DatabaseHelper _instance = DatabaseHelper._internal();
  factory DatabaseHelper() => _instance;
  DatabaseHelper._internal();

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    // Define la ruta donde se guardará el archivo de la DB en el dispositivo
    String path = join(await getDatabasesPath(), 'unicoadmin_offline.db');
    
    return await openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  // CREACION DE TABLA PRINCIPAL
  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE productos_maestros(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        sku TEXT UNIQUE,
        descripcion TEXT,
        formato TEXT
      )
    ''');
  }

  // SEEDER PARA DATOS DE PRUEBA
  Future<void> seedDatabase() async {
    final db = await database;
    
    // VERIFICACION DE DATOS PARA NO DUPLICAR
    var count = Sqflite.firstIntValue(await db.rawQuery('SELECT COUNT(*) FROM productos_maestros'));
    
    if (count == 0) {
      await db.transaction((txn) async {
        await txn.insert('productos_maestros', {
          'sku': '2136500000000',
          'descripcion': 'PAN CORRIENTE UNICO',
          'formato': 'UN'
        });
        await txn.insert('productos_maestros', {
          'sku': '1234567890123',
          'descripcion': 'BEBIDA COLA 2 LTS',
          'formato': 'UN'
        });
        await txn.insert('productos_maestros', {
          'sku': '9876543210987',
          'descripcion': 'ARROZ GRADO 1 1KG',
          'formato': 'UN'
        });
        await txn.insert('productos_maestros', {
          'sku': '1112223334445',
          'descripcion': 'QUESO GAUDA LAMINADO 250G',
          'formato': 'UN'
        });
      });
      print("Base de datos poblada con datos de prueba.");
    }
  }

  // BUSQUEDA DE PRODUCTO POR SKU
  Future<Map<String, dynamic>?> getProductBySku(String sku) async {
    final db = await database;
    final List<Map<String, dynamic>> results = await db.query(
      'productos_maestros',
      where: 'sku = ?',
      whereArgs: [sku],
      limit: 1,
    );
    
    if (results.isNotEmpty) {
      return results.first;
    }
    return null;
  }
}