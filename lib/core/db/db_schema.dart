class DbSchema {
  static const dbName = 'losslesso.db';
  static const dbVersion = 2;

  static const createSongs = '''
CREATE TABLE songs (
  id TEXT PRIMARY KEY,
  title TEXT NOT NULL,
  artist TEXT,
  album TEXT,
  file_path TEXT NOT NULL,
  file_name TEXT NOT NULL,
  format TEXT NOT NULL,
  file_size INTEGER NOT NULL,
  duration_ms INTEGER,
  sample_rate INTEGER,
  bitrate INTEGER,
  channels INTEGER,
  bit_depth INTEGER,
  navidrome_id TEXT,
  artwork_url TEXT,
  imported_at INTEGER NOT NULL,
  updated_at INTEGER NOT NULL
);
''';

  static const upgradeV1ToV2 = <String>[
    'ALTER TABLE songs ADD COLUMN navidrome_id TEXT;',
    'ALTER TABLE songs ADD COLUMN artwork_url TEXT;',
  ];

  static const createAnalyses = '''
CREATE TABLE analyses (
  id TEXT PRIMARY KEY,
  song_id TEXT NOT NULL,
  fidelity_score REAL NOT NULL,
  fidelity_label TEXT NOT NULL,
  codec_type TEXT NOT NULL,
  notes TEXT,
  heuristic_version TEXT NOT NULL,
  created_at INTEGER NOT NULL,
  FOREIGN KEY(song_id) REFERENCES songs(id) ON DELETE CASCADE
);
''';

  static const createSpectrogramCache = '''
CREATE TABLE spectrogram_cache (
  id TEXT PRIMARY KEY,
  song_id TEXT NOT NULL,
  cache_path TEXT,
  matrix_json TEXT,
  generated_at INTEGER NOT NULL,
  FOREIGN KEY(song_id) REFERENCES songs(id) ON DELETE CASCADE
);
''';

  static const createSettings = '''
CREATE TABLE settings (
  key TEXT PRIMARY KEY,
  value TEXT NOT NULL,
  updated_at INTEGER NOT NULL
);
''';

  static const indexes = <String>[
    'CREATE INDEX idx_songs_imported_at ON songs(imported_at DESC);',
    'CREATE INDEX idx_analyses_song_id ON analyses(song_id);',
    'CREATE INDEX idx_analyses_created_at ON analyses(created_at DESC);',
    'CREATE INDEX idx_spectrogram_song_id ON spectrogram_cache(song_id);',
  ];
}
