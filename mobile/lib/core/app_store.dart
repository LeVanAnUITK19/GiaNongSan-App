import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path/path.dart' as p;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite/sqflite.dart';

const enableDemoData = bool.fromEnvironment(
  'ENABLE_DEMO_DATA',
  defaultValue: false,
);

class Season {
  const Season({
    this.id,
    required this.name,
    required this.crop,
    required this.region,
    required this.area,
    this.areaUnit = 'ha',
    required this.sowingAt,
    required this.harvestAt,
    this.phase = 'Đang sản xuất',
    this.expectedKg = 0,
  });

  final int? id;
  final String name;
  final String crop;
  final String region;
  final double area;
  final String areaUnit;
  final DateTime sowingAt;
  final DateTime harvestAt;
  final String phase;
  final double expectedKg;

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'crop': crop,
    'region': region,
    'area': area,
    'areaUnit': areaUnit,
    'sowingAt': sowingAt.toIso8601String(),
    'harvestAt': harvestAt.toIso8601String(),
    'phase': phase,
    'expectedKg': expectedKg,
  };

  factory Season.fromMap(Map<String, Object?> map) => Season(
    id: map['id'] as int?,
    name: map['name'] as String,
    crop: map['crop'] as String,
    region: map['region'] as String,
    area: (map['area'] as num).toDouble(),
    areaUnit: map['areaUnit'] as String,
    sowingAt: DateTime.parse(map['sowingAt'] as String),
    harvestAt: DateTime.parse(map['harvestAt'] as String),
    phase: map['phase'] as String,
    expectedKg: (map['expectedKg'] as num).toDouble(),
  );
}

class FarmRecord {
  const FarmRecord({
    this.id,
    required this.seasonId,
    required this.type,
    required this.title,
    required this.category,
    this.details = '',
    this.amount = 0,
    this.quantity = 0,
    this.unit = 'kg',
    required this.occurredAt,
    this.imagePath,
  });

  final int? id;
  final int seasonId;
  final String type;
  final String title;
  final String category;
  final String details;
  final double amount;
  final double quantity;
  final String unit;
  final DateTime occurredAt;
  final String? imagePath;

  Map<String, Object?> toMap() => {
    'id': id,
    'seasonId': seasonId,
    'type': type,
    'title': title,
    'category': category,
    'details': details,
    'amount': amount,
    'quantity': quantity,
    'unit': unit,
    'occurredAt': occurredAt.toIso8601String(),
    'imagePath': imagePath,
  };

  factory FarmRecord.fromMap(Map<String, Object?> map) => FarmRecord(
    id: map['id'] as int?,
    seasonId: map['seasonId'] as int,
    type: map['type'] as String,
    title: map['title'] as String,
    category: map['category'] as String,
    details: map['details'] as String? ?? '',
    amount: (map['amount'] as num).toDouble(),
    quantity: (map['quantity'] as num).toDouble(),
    unit: map['unit'] as String,
    occurredAt: DateTime.parse(map['occurredAt'] as String),
    imagePath: map['imagePath'] as String?,
  );
}

class LocalDatabase {
  late final Database _db;

  Future<void> open() async {
    final root = await getDatabasesPath();
    _db = await openDatabase(
      p.join(root, 'nong_san_viet.db'),
      version: 1,
      onConfigure: (db) => db.execute('PRAGMA foreign_keys = ON'),
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE seasons (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            crop TEXT NOT NULL,
            region TEXT NOT NULL,
            area REAL NOT NULL,
            areaUnit TEXT NOT NULL,
            sowingAt TEXT NOT NULL,
            harvestAt TEXT NOT NULL,
            phase TEXT NOT NULL,
            expectedKg REAL NOT NULL DEFAULT 0
          )
        ''');
        await db.execute('''
          CREATE TABLE records (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            seasonId INTEGER NOT NULL REFERENCES seasons(id) ON DELETE CASCADE,
            type TEXT NOT NULL,
            title TEXT NOT NULL,
            category TEXT NOT NULL,
            details TEXT NOT NULL DEFAULT '',
            amount REAL NOT NULL DEFAULT 0,
            quantity REAL NOT NULL DEFAULT 0,
            unit TEXT NOT NULL DEFAULT 'kg',
            occurredAt TEXT NOT NULL,
            imagePath TEXT
          )
        ''');
        await db.execute(
          'CREATE INDEX records_season_date ON records(seasonId, occurredAt DESC)',
        );
        await db.execute(
          'CREATE TABLE metadata (key TEXT PRIMARY KEY, value TEXT NOT NULL)',
        );
      },
    );
  }

  Future<List<Season>> seasons() async {
    final rows = await _db.query('seasons', orderBy: 'id DESC');
    return rows.map(Season.fromMap).toList();
  }

  Future<List<FarmRecord>> records(int seasonId) async {
    final rows = await _db.query(
      'records',
      where: 'seasonId = ?',
      whereArgs: [seasonId],
      orderBy: 'occurredAt DESC, id DESC',
    );
    return rows.map(FarmRecord.fromMap).toList();
  }

  Future<int> addSeason(Season season) => _db.insert('seasons', season.toMap());

  Future<void> updateSeason(Season season) async {
    if (season.id == null) {
      throw ArgumentError('Season id is required to update.');
    }
    await _db.update(
      'seasons',
      season.toMap()..remove('id'),
      where: 'id = ?',
      whereArgs: [season.id],
    );
  }

  Future<String> keepAttachment(String sourcePath) async {
    final extension = p.extension(sourcePath).toLowerCase();
    final safeExtension =
        const {'.jpg', '.jpeg', '.png', '.webp'}.contains(extension)
        ? extension
        : '.jpg';
    final directory = Directory(p.join(p.dirname(_db.path), 'attachments'));
    await directory.create(recursive: true);
    final destination = File(
      p.join(
        directory.path,
        'record_${DateTime.now().microsecondsSinceEpoch}$safeExtension',
      ),
    );
    await File(sourcePath).copy(destination.path);
    return destination.path;
  }

  Future<Map<String, Object?>> createBackup() async {
    final seasonList = await seasons();
    final recordList = <Map<String, Object?>>[];
    for (final season in seasonList) {
      if (season.id == null) continue;
      for (final record in await records(season.id!)) {
        final value = record.toMap();
        final path = record.imagePath;
        if (path != null && await File(path).exists()) {
          value['attachmentBase64'] = base64Encode(
            await File(path).readAsBytes(),
          );
        }
        value.remove('imagePath');
        recordList.add(value);
      }
    }
    return {
      'format': 'nong-san-viet-backup',
      'version': 1,
      'createdAt': DateTime.now().toUtc().toIso8601String(),
      'seasons': seasonList.map((season) => season.toMap()).toList(),
      'records': recordList,
    };
  }

  Future<void> restoreBackup(Map<String, dynamic> backup) async {
    if (backup['format'] != 'nong-san-viet-backup' || backup['version'] != 1) {
      throw const FormatException(
        'Tệp không phải bản sao lưu Nông Sản Việt hỗ trợ.',
      );
    }
    final rawSeasons = backup['seasons'];
    final rawRecords = backup['records'];
    if (rawSeasons is! List ||
        rawRecords is! List ||
        rawSeasons.length > 5000 ||
        rawRecords.length > 100000) {
      throw const FormatException('Cấu trúc bản sao lưu không hợp lệ.');
    }
    final idMap = <int, int>{};
    final createdFiles = <File>[];
    final directory = Directory(p.join(p.dirname(_db.path), 'attachments'));
    try {
      await _db.transaction((txn) async {
        await txn.delete('records');
        await txn.delete('seasons');
        for (final item in rawSeasons) {
          if (item is! Map) {
            throw const FormatException('Dữ liệu mùa vụ không hợp lệ.');
          }
          final season = Season.fromMap(Map<String, Object?>.from(item));
          final oldId = season.id;
          if (oldId == null) {
            throw const FormatException('Mùa vụ thiếu mã định danh.');
          }
          final newId = await txn.insert(
            'seasons',
            season.toMap()..remove('id'),
          );
          idMap[oldId] = newId;
        }
        for (final item in rawRecords) {
          if (item is! Map) {
            throw const FormatException('Dữ liệu ghi chép không hợp lệ.');
          }
          final values = Map<String, Object?>.from(item);
          final record = FarmRecord.fromMap(values);
          final newSeasonId = idMap[record.seasonId];
          if (newSeasonId == null) {
            throw const FormatException(
              'Ghi chép không thuộc mùa vụ trong tệp.',
            );
          }
          String? savedPath;
          final encoded = values['attachmentBase64'];
          if (encoded != null) {
            if (encoded is! String) {
              throw const FormatException('Ảnh đính kèm không hợp lệ.');
            }
            final bytes = base64Decode(encoded);
            if (bytes.length > 15 * 1024 * 1024) {
              throw const FormatException('Ảnh trong bản sao lưu quá lớn.');
            }
            await directory.create(recursive: true);
            final destination = File(
              p.join(
                directory.path,
                'restore_${DateTime.now().microsecondsSinceEpoch}_${createdFiles.length}.jpg',
              ),
            );
            await destination.writeAsBytes(bytes, flush: true);
            createdFiles.add(destination);
            savedPath = destination.path;
          }
          await txn.insert(
            'records',
            FarmRecord(
              seasonId: newSeasonId,
              type: record.type,
              title: record.title,
              category: record.category,
              details: record.details,
              amount: record.amount,
              quantity: record.quantity,
              unit: record.unit,
              occurredAt: record.occurredAt,
              imagePath: savedPath,
            ).toMap()..remove('id'),
          );
        }
        await txn.insert('metadata', {
          'key': 'demo_seeded',
          'value': '1',
        }, conflictAlgorithm: ConflictAlgorithm.replace);
      });
    } catch (_) {
      for (final file in createdFiles) {
        if (await file.exists()) await file.delete();
      }
      rethrow;
    }
  }

  Future<int> addRecord(FarmRecord record) =>
      _db.insert('records', record.toMap());

  Future<void> deleteRecord(int id) =>
      _db.delete('records', where: 'id = ?', whereArgs: [id]);

  Future<bool> hasSeededDemo() async {
    final rows = await _db.query(
      'metadata',
      columns: ['value'],
      where: 'key = ?',
      whereArgs: ['demo_seeded'],
      limit: 1,
    );
    return rows.isNotEmpty;
  }

  Future<void> markDemoSeeded() => _db.insert('metadata', {
    'key': 'demo_seeded',
    'value': '1',
  }, conflictAlgorithm: ConflictAlgorithm.replace);
}

class AppStore extends ChangeNotifier {
  AppStore(this.database, this.preferences);

  final LocalDatabase database;
  final SharedPreferences preferences;
  List<Season> seasons = [];
  ThemeMode themeMode = ThemeMode.system;
  bool onboardingComplete = false;
  bool initialized = false;

  Future<void> initialize() async {
    await database.open();
    onboardingComplete = preferences.getBool('onboarding_complete') ?? false;
    themeMode = switch (preferences.getString('theme_mode')) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      _ => ThemeMode.system,
    };
    if (enableDemoData && !await database.hasSeededDemo()) {
      final seasonId = await database.addSeason(
        Season(
          name: 'Vụ cà phê 2026',
          crop: 'Cà phê Robusta',
          region: 'Đắk Lắk',
          area: 1.5,
          sowingAt: DateTime(2026, 1, 10),
          harvestAt: DateTime(2026, 12, 15),
          phase: 'Đang sản xuất',
          expectedKg: 2000,
        ),
      );
      await database.addRecord(
        FarmRecord(
          seasonId: seasonId,
          type: 'expense',
          title: 'Phân NPK 16-16-8',
          category: 'Phân bón',
          amount: 12000000,
          quantity: 20,
          unit: 'bao',
          occurredAt: DateTime(2026, 1, 26),
        ),
      );
      await database.addRecord(
        FarmRecord(
          seasonId: seasonId,
          type: 'expense',
          title: 'Nhân công làm cỏ',
          category: 'Nhân công',
          amount: 8000000,
          occurredAt: DateTime(2026, 1, 20),
        ),
      );
      await database.addRecord(
        FarmRecord(
          seasonId: seasonId,
          type: 'expense',
          title: 'Thuốc bảo vệ thực vật',
          category: 'Thuốc BVTV',
          amount: 5000000,
          occurredAt: DateTime(2026, 1, 10),
        ),
      );
      await database.markDemoSeeded();
    }
    seasons = await database.seasons();
    initialized = true;
    notifyListeners();
  }

  Future<void> finishOnboarding() async {
    onboardingComplete = true;
    await preferences.setBool('onboarding_complete', true);
    notifyListeners();
  }

  Future<void> setTheme(ThemeMode mode) async {
    themeMode = mode;
    await preferences.setString('theme_mode', switch (mode) {
      ThemeMode.light => 'light',
      ThemeMode.dark => 'dark',
      _ => 'system',
    });
    notifyListeners();
  }

  Future<void> addSeason(Season season) async {
    await database.addSeason(season);
    seasons = await database.seasons();
    notifyListeners();
  }

  Future<void> refreshSeasons() async {
    seasons = await database.seasons();
    notifyListeners();
  }

  Future<void> updateSeason(Season season) async {
    await database.updateSeason(season);
    seasons = await database.seasons();
    notifyListeners();
  }

  Future<void> addRecord(FarmRecord record) async {
    await database.addRecord(record);
    notifyListeners();
  }

  Future<List<FarmRecord>> recordsFor(int seasonId) =>
      database.records(seasonId);

  Future<void> removeRecord(int id) async {
    await database.deleteRecord(id);
    notifyListeners();
  }
}
