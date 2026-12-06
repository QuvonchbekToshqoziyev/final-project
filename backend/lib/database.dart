import 'dart:ffi';
import 'dart:io';

import 'package:sqlite3/open.dart';
import 'package:sqlite3/sqlite3.dart';

bool _sqliteConfigured = false;

void _ensureSqliteLoaded() {
  if (_sqliteConfigured) return;
  _sqliteConfigured = true;
  if (Platform.isLinux) {
    open.overrideFor(OperatingSystem.linux, () {
      try {
        return DynamicLibrary.open('libsqlite3.so');
      } catch (_) {
        return DynamicLibrary.open('libsqlite3.so.0');
      }
    });
  }
}

/// Manages the SQLite database schema and connection for the Dart REST backend.
class BackendDatabase {
  BackendDatabase(this.db);

  final Database db;

  /// Opens an on-disk or in-memory SQLite database and ensures schema exists.
  factory BackendDatabase.open(String path) {
    _ensureSqliteLoaded();
    final database = path == ':memory:' ? sqlite3.openInMemory() : sqlite3.open(path);
    final instance = BackendDatabase(database);
    instance.migrate();
    return instance;
  }

  /// Creates all normalized tables for the office-hours booking domain.
  void migrate() {
    db.execute('''
      PRAGMA foreign_keys = ON;

      CREATE TABLE IF NOT EXISTS cohorts (
        code TEXT PRIMARY KEY,
        title TEXT NOT NULL,
        department TEXT NOT NULL,
        student_count INTEGER NOT NULL DEFAULT 30
      );

      CREATE TABLE IF NOT EXISTS campus_rooms (
        room_number TEXT PRIMARY KEY,
        building TEXT NOT NULL,
        floor INTEGER NOT NULL,
        wing TEXT NOT NULL,
        landmarks TEXT NOT NULL
      );

      CREATE TABLE IF NOT EXISTS instructors (
        id TEXT PRIMARY KEY,
        name TEXT NOT NULL,
        subject TEXT NOT NULL,
        department TEXT NOT NULL,
        room TEXT NOT NULL,
        building TEXT NOT NULL,
        cohorts_json TEXT NOT NULL,
        bio TEXT NOT NULL,
        office_hours_summary TEXT NOT NULL,
        presence_status TEXT NOT NULL DEFAULT 'available',
        rating REAL NOT NULL DEFAULT 4.8,
        avg_reply_minutes INTEGER NOT NULL DEFAULT 15
      );

      CREATE TABLE IF NOT EXISTS slots (
        id TEXT PRIMARY KEY,
        instructor_id TEXT NOT NULL,
        date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL DEFAULT 5,
        is_booked INTEGER NOT NULL DEFAULT 0,
        booking_id TEXT,
        FOREIGN KEY (instructor_id) REFERENCES instructors(id) ON DELETE CASCADE
      );

      CREATE TABLE IF NOT EXISTS bookings (
        id TEXT PRIMARY KEY,
        instructor_id TEXT NOT NULL,
        instructor_name TEXT NOT NULL,
        room TEXT NOT NULL,
        slot_ids_json TEXT NOT NULL,
        date TEXT NOT NULL,
        start_time TEXT NOT NULL,
        end_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL,
        topic_category TEXT NOT NULL,
        reason TEXT NOT NULL,
        prep_notes TEXT NOT NULL DEFAULT '',
        status TEXT NOT NULL DEFAULT 'confirmed',
        created_at TEXT NOT NULL,
        FOREIGN KEY (instructor_id) REFERENCES instructors(id) ON DELETE CASCADE
      );

      CREATE TABLE IF NOT EXISTS instructor_requests (
        id TEXT PRIMARY KEY,
        instructor_id TEXT NOT NULL,
        instructor_name TEXT NOT NULL,
        preferred_date TEXT NOT NULL,
        preferred_time TEXT NOT NULL,
        duration_minutes INTEGER NOT NULL DEFAULT 5,
        reason TEXT NOT NULL,
        status TEXT NOT NULL DEFAULT 'pending',
        instructor_reply TEXT NOT NULL DEFAULT '',
        created_at TEXT NOT NULL,
        FOREIGN KEY (instructor_id) REFERENCES instructors(id) ON DELETE CASCADE
      );

      CREATE TABLE IF NOT EXISTS reviews (
        id TEXT PRIMARY KEY,
        instructor_id TEXT NOT NULL,
        booking_id TEXT NOT NULL,
        rating INTEGER NOT NULL,
        comment TEXT NOT NULL,
        helpful_tag TEXT NOT NULL,
        created_at TEXT NOT NULL
      );
    ''');
  }

  void close() => db.dispose();
}
