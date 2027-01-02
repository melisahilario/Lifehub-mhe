import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

class AppDatabase {
  AppDatabase._();
  static final AppDatabase instance = AppDatabase._();
  Database? _db;

  Future<Database> get db async {
    _db ??= await _open();
    return _db!;
  }

  Future<Database> _open() async {
    final dir = await getDatabasesPath();
    final path = p.join(dir, 'lifehub.db');
    return openDatabase(
      path,
      version: 12,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE habits (
            id TEXT PRIMARY KEY,
            name TEXT NOT NULL,
            icon TEXT NOT NULL DEFAULT 'target',
            category TEXT NOT NULL DEFAULT '',
            description TEXT NOT NULL DEFAULT '',
            color INTEGER NOT NULL,
            sortOrder INTEGER NOT NULL DEFAULT 0,
            perDayTarget REAL NOT NULL DEFAULT 1,
            interval INTEGER NOT NULL DEFAULT 0,
            targetFrequency INTEGER NOT NULL DEFAULT 1,
            scheduleWeekdays TEXT NOT NULL DEFAULT '[]',
            scheduleEvery INTEGER NOT NULL DEFAULT 2,
            scheduleUnit INTEGER NOT NULL DEFAULT 0,
            kind INTEGER NOT NULL DEFAULT 0,
            unitLabel TEXT NOT NULL DEFAULT '',
            incrementAmount REAL NOT NULL DEFAULT 1,
            quantKind INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL,
            archivedAt TEXT,
            restDays TEXT NOT NULL DEFAULT '[]',
            reminderHour INTEGER,
            reminderMinute INTEGER,
            keepReminding INTEGER NOT NULL DEFAULT 0,
            reminderWeekdays TEXT NOT NULL DEFAULT '[]',
            substeps TEXT NOT NULL DEFAULT '',
            todoLink TEXT NOT NULL DEFAULT '',
            coverPath TEXT NOT NULL DEFAULT '',
            customIcon TEXT NOT NULL DEFAULT '',
            iconIsImage INTEGER NOT NULL DEFAULT 0,
            pastGoals TEXT NOT NULL DEFAULT '{}',
            missReasons TEXT NOT NULL DEFAULT '{}',
            fromLastDone INTEGER NOT NULL DEFAULT 0,
            vacationStart TEXT,
            vacationEnd TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE habit_logs (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            habitId TEXT NOT NULL,
            date TEXT NOT NULL,
            count REAL NOT NULL DEFAULT 1,
            hour INTEGER,
            minute INTEGER,
            marks TEXT NOT NULL DEFAULT '[]',
            steps TEXT NOT NULL DEFAULT '[]',
            spent REAL NOT NULL DEFAULT 0,
            note TEXT NOT NULL DEFAULT '',
            UNIQUE(habitId, date)
          )
        ''');
        await db.execute('''
          CREATE TABLE settings (
            key TEXT PRIMARY KEY,
            value TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE focus_sessions (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            habitId TEXT,
            startedAt TEXT NOT NULL,
            endedAt TEXT NOT NULL,
            minutes INTEGER NOT NULL,
            kind TEXT NOT NULL DEFAULT 'free'
          )
        ''');
        await db.execute('''
          CREATE TABLE todos (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            title TEXT NOT NULL,
            notes TEXT NOT NULL DEFAULT '',
            project TEXT NOT NULL DEFAULT '',
            tags TEXT NOT NULL DEFAULT '',
            done INTEGER NOT NULL DEFAULT 0,
            dueDate TEXT,
            repeat TEXT NOT NULL DEFAULT '',
            pinned INTEGER NOT NULL DEFAULT 0,
            createdAt TEXT NOT NULL
          )
        ''');
        await db.execute('''
          CREATE TABLE categories (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            name TEXT NOT NULL,
            color INTEGER NOT NULL
          )
        ''');
      },
      onUpgrade: (db, oldVersion, newVersion) async {
        if (oldVersion < 2) {
          await db.execute('ALTER TABLE habits ADD COLUMN reminderHour INTEGER');
          await db.execute('ALTER TABLE habits ADD COLUMN reminderMinute INTEGER');
          await db.execute("ALTER TABLE habits ADD COLUMN substeps TEXT NOT NULL DEFAULT ''");
        }
        if (oldVersion < 3) {
          await db.execute('ALTER TABLE habits ADD COLUMN vacationStart TEXT');
          await db.execute('ALTER TABLE habits ADD COLUMN vacationEnd TEXT');
        }
        if (oldVersion < 4) {
          await db.execute('''
            CREATE TABLE settings (
              key TEXT PRIMARY KEY,
              value TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 5) {
          await db.execute("ALTER TABLE habit_logs ADD COLUMN note TEXT NOT NULL DEFAULT ''");
        }
        if (oldVersion < 6) {
          await db.execute('ALTER TABLE habits ADD COLUMN keepReminding INTEGER NOT NULL DEFAULT 0');
          await db.execute("ALTER TABLE habits ADD COLUMN reminderWeekdays TEXT NOT NULL DEFAULT '[]'");
        }
        if (oldVersion < 7) {
          await db.execute('''
            CREATE TABLE focus_sessions (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              habitId TEXT,
              startedAt TEXT NOT NULL,
              endedAt TEXT NOT NULL,
              minutes INTEGER NOT NULL,
              kind TEXT NOT NULL DEFAULT 'free'
            )
          ''');
        }
        if (oldVersion < 8) {
          await db.execute('''
            CREATE TABLE todos (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              title TEXT NOT NULL,
              notes TEXT NOT NULL DEFAULT '',
              project TEXT NOT NULL DEFAULT '',
              tags TEXT NOT NULL DEFAULT '',
              done INTEGER NOT NULL DEFAULT 0,
              dueDate TEXT,
              repeat TEXT NOT NULL DEFAULT '',
              pinned INTEGER NOT NULL DEFAULT 0,
              createdAt TEXT NOT NULL
            )
          ''');
        }
        if (oldVersion < 9) {
          await db.execute('''
            CREATE TABLE categories (
              id INTEGER PRIMARY KEY AUTOINCREMENT,
              name TEXT NOT NULL,
              color INTEGER NOT NULL
            )
          ''');
        }
        if (oldVersion < 10) {
          await db.execute("ALTER TABLE habits ADD COLUMN todoLink TEXT NOT NULL DEFAULT ''");
        }
        if (oldVersion < 11) {
          await db.execute("ALTER TABLE habits ADD COLUMN coverPath TEXT NOT NULL DEFAULT ''");
          await db.execute("ALTER TABLE habits ADD COLUMN customIcon TEXT NOT NULL DEFAULT ''");
          await db.execute('ALTER TABLE habits ADD COLUMN iconIsImage INTEGER NOT NULL DEFAULT 0');
        }
        if (oldVersion < 12) {
          await db.execute("ALTER TABLE habits ADD COLUMN pastGoals TEXT NOT NULL DEFAULT '{}'");
          await db.execute("ALTER TABLE habits ADD COLUMN missReasons TEXT NOT NULL DEFAULT '{}'");
          await db.execute('ALTER TABLE habits ADD COLUMN fromLastDone INTEGER NOT NULL DEFAULT 0');
        }
      },
    );
  }
}
