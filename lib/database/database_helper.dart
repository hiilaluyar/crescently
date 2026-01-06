import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('crescently.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createDB,
      onOpen: (db) {
        print('✅ Veritabanı açıldı: $path');
      },
    );
  }

  Future _createDB(Database db, int version) async {
    print('📦 Veritabanı tabloları oluşturuluyor...');

    // Oruç takip tablosu - UNIQUE constraint eklendi
    await db.execute('''
      CREATE TABLE oruc_takip (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        gun INTEGER NOT NULL UNIQUE,
        tutuldu INTEGER NOT NULL,
        tarih TEXT NOT NULL
      )
    ''');

    // Zikirmatik tablosu
    await db.execute('''
      CREATE TABLE zikirmatik (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        zikir_adi TEXT NOT NULL UNIQUE,
        sayac INTEGER NOT NULL,
        hedef INTEGER NOT NULL,
        tarih TEXT NOT NULL
      )
    ''');

    // Ayarlar tablosu
    await db.execute('''
      CREATE TABLE ayarlar (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        anahtar TEXT NOT NULL UNIQUE,
        deger TEXT NOT NULL
      )
    ''');

    print('✅ Tablolar başarıyla oluşturuldu');
  }

  // ============ ORUÇ TAKİP FONKSİYONLARI ============

  Future<void> orucKaydet(int gun, bool tutuldu) async {
    try {
      final db = await database;
      final tarih = DateTime.now().toIso8601String();

      await db.insert('oruc_takip', {
        'gun': gun,
        'tutuldu': tutuldu ? 1 : 0,
        'tarih': tarih,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      print('✅ Oruç kaydedildi: Gün $gun, Tutuldu: $tutuldu');
    } catch (e) {
      print('❌ Oruç kaydetme hatası: $e');
      rethrow;
    }
  }

  Future<List<bool>> orucTakipGetir() async {
    try {
      final db = await database;
      final result = await db.query('oruc_takip', orderBy: 'gun ASC');

      List<bool> orucListesi = List.filled(30, false);

      for (var row in result) {
        int gun = row['gun'] as int;
        int tutuldu = row['tutuldu'] as int;
        if (gun > 0 && gun <= 30) {
          orucListesi[gun - 1] = tutuldu == 1;
        }
      }

      print('✅ Oruç takip getirdi: ${result.length} kayıt');
      return orucListesi;
    } catch (e) {
      print('❌ Oruç takip getirme hatası: $e');
      return List.filled(30, false);
    }
  }

  Future<void> orucTakipSifirla() async {
    try {
      final db = await database;
      await db.delete('oruc_takip');
      print('✅ Oruç takip sıfırlandı');
    } catch (e) {
      print('❌ Oruç takip sıfırlama hatası: $e');
      rethrow;
    }
  }

  // ============ ZİKİRMATİK FONKSİYONLARI ============

  Future<void> zikirKaydet(String zikirAdi, int sayac, int hedef) async {
    try {
      final db = await database;
      final tarih = DateTime.now().toIso8601String();

      await db.insert('zikirmatik', {
        'zikir_adi': zikirAdi,
        'sayac': sayac,
        'hedef': hedef,
        'tarih': tarih,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

      print('✅ Zikir kaydedildi: $zikirAdi, Sayaç: $sayac');
    } catch (e) {
      print('❌ Zikir kaydetme hatası: $e');
      rethrow;
    }
  }

  Future<Map<String, int>> zikirGetir(String zikirAdi) async {
    try {
      final db = await database;
      final result = await db.query(
        'zikirmatik',
        where: 'zikir_adi = ?',
        whereArgs: [zikirAdi],
      );

      if (result.isNotEmpty) {
        final data = {
          'sayac': result.first['sayac'] as int,
          'hedef': result.first['hedef'] as int,
        };
        print(
          '✅ Zikir getirildi: $zikirAdi, ${data['sayac']}/${data['hedef']}',
        );
        return data;
      }

      print('ℹ️ Zikir bulunamadı, varsayılan değerler döndürülüyor: $zikirAdi');
      return {'sayac': 0, 'hedef': 33};
    } catch (e) {
      print('❌ Zikir getirme hatası: $e');
      return {'sayac': 0, 'hedef': 33};
    }
  }

  Future<List<Map<String, dynamic>>> tumZikirleriGetir() async {
    try {
      final db = await database;
      final result = await db.query('zikirmatik', orderBy: 'tarih DESC');
      print('✅ Tüm zikirler getirildi: ${result.length} kayıt');
      return result;
    } catch (e) {
      print('❌ Tüm zikirler getirme hatası: $e');
      return [];
    }
  }

  // ============ AYARLAR FONKSİYONLARI ============

  Future<void> ayarKaydet(String anahtar, String deger) async {
    try {
      final db = await database;
      await db.insert('ayarlar', {
        'anahtar': anahtar,
        'deger': deger,
      }, conflictAlgorithm: ConflictAlgorithm.replace);
      print('✅ Ayar kaydedildi: $anahtar = $deger');
    } catch (e) {
      print('❌ Ayar kaydetme hatası: $e');
      rethrow;
    }
  }

  Future<String?> ayarGetir(String anahtar) async {
    try {
      final db = await database;
      final result = await db.query(
        'ayarlar',
        where: 'anahtar = ?',
        whereArgs: [anahtar],
      );

      if (result.isNotEmpty) {
        final deger = result.first['deger'] as String;
        print('✅ Ayar getirildi: $anahtar = $deger');
        return deger;
      }

      print('ℹ️ Ayar bulunamadı: $anahtar');
      return null;
    } catch (e) {
      print('❌ Ayar getirme hatası: $e');
      return null;
    }
  }

  // Veritabanı bilgilerini yazdır (debug için)
  Future<void> debugBilgileri() async {
    try {
      final db = await database;

      final orucSayisi = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM oruc_takip'),
      );

      final zikirSayisi = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM zikirmatik'),
      );

      print('📊 Veritabanı Durumu:');
      print('   - Oruç kayıtları: $orucSayisi');
      print('   - Zikir kayıtları: $zikirSayisi');
    } catch (e) {
      print('❌ Debug bilgileri hatası: $e');
    }
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
      print('🔒 Veritabanı kapatıldı');
    }
  }
}
