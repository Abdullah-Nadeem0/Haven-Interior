import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';

class DBHelper {
  static final DBHelper _instance = DBHelper._internal();
  factory DBHelper() => _instance;
  DBHelper._internal();

  static Database? _db;

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDB();
    return _db!;
  }

  // ============================================================
  // INIT DB
  // ============================================================
  Future<Database> _initDB() async {
    Directory documentsDirectory = await getApplicationDocumentsDirectory();
    String path = join(documentsDirectory.path, 'appdata.db');

    return await openDatabase(
      path,
      version: 3, // ⬅️ NEW VERSION because we added isPublic
      onCreate: (db, version) async {
        // -------------- saved_designs table --------------
        await db.execute('''
          CREATE TABLE saved_designs(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            imagePath TEXT,
            isPublic INTEGER DEFAULT 0
          )
        ''');

        // -------------- likes table --------------
        await db.execute('''
          CREATE TABLE likes(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            postId INTEGER,
            userId TEXT
          )
        ''');

        // -------------- comments table --------------
        await db.execute('''
          CREATE TABLE comments(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            postId INTEGER,
            text TEXT
          )
        ''');
      },

      // UPGRADE — add isPublic column if missing
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 3) {
          await db.execute(
            'ALTER TABLE saved_designs ADD COLUMN isPublic INTEGER DEFAULT 0',
          );
        }
      },
    );
  }

  // ============================================================
  // SAVED DESIGNS (with Public / Private)
  // ============================================================

  // Insert design with public flag
  Future<int> insertDesignWithPublic(String path, int isPublic) async {
    final db = await database;
    return await db.insert("saved_designs", {
      "imagePath": path,
      "isPublic": isPublic,
    });
  }

  // Old function (still works but not used)
  Future<int> insertDesign(String path) async {
    final db = await database;
    return await db.insert("saved_designs", {"imagePath": path, "isPublic": 0});
  }

  // Fetch all designs (private + public)
  Future<List<Map<String, dynamic>>> fetchDesigns() async {
    final db = await database;
    return await db.query("saved_designs", orderBy: "id DESC");
  }

  // Fetch only PUBLIC designs (for community screen)
  Future<List<Map<String, dynamic>>> fetchPublicDesigns() async {
    final db = await database;
    return await db.query(
      "saved_designs",
      where: "isPublic = ?",
      whereArgs: [1],
      orderBy: "id DESC",
    );
  }

  // Delete design
  Future<int> deleteDesign(int id) async {
    final db = await database;
    return await db.delete("saved_designs", where: "id = ?", whereArgs: [id]);
  }

  // ============================================================
  // LIKES (same as before)
  // ============================================================
  Future<int> insertLike(int postId, String userId) async {
    final db = await database;
    return await db.insert("likes", {"postId": postId, "userId": userId});
  }

  Future<int> deleteLike(int postId, String userId) async {
    final db = await database;
    return await db.delete(
      "likes",
      where: "postId=? AND userId=?",
      whereArgs: [postId, userId],
    );
  }

  Future<List<Map<String, dynamic>>> fetchLikes(int postId) async {
    final db = await database;
    return await db.query("likes", where: "postId=?", whereArgs: [postId]);
  }

  Future<bool> isLiked(int postId, String userId) async {
    final db = await database;
    final result = await db.query(
      "likes",
      where: "postId=? AND userId=?",
      whereArgs: [postId, userId],
    );
    return result.isNotEmpty;
  }

  // ============================================================
  // COMMENTS (same as before)
  // ============================================================
  Future<int> insertComment(int postId, String text) async {
    final db = await database;
    return await db.insert("comments", {"postId": postId, "text": text});
  }

  Future<int> updateComment(int commentId, String text) async {
    final db = await database;
    return await db.update(
      "comments",
      {"text": text},
      where: "id=?",
      whereArgs: [commentId],
    );
  }

  Future<int> deleteComment(int commentId) async {
    final db = await database;
    return await db.delete("comments", where: "id=?", whereArgs: [commentId]);
  }

  Future<List<Map<String, dynamic>>> fetchComments(int postId) async {
    final db = await database;
    return await db.query(
      "comments",
      where: "postId=?",
      whereArgs: [postId],
      orderBy: "id DESC",
    );
  }
}
