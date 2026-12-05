import 'dart:convert';
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:just_audio/just_audio.dart';
import 'package:just_audio_background/just_audio_background.dart';
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

const kApp = 'SoundCloudRain';
const kAudiusKey = ''; // optional Audius API key
const kJamendoId = ''; // free client_id from devportal.jamendo.com

class NoKey implements Exception {}

// ---------------------------------------------------------------- strings
const Map<String, Map<String, String>> _s = {
  'ru': {
    'tag': 'Открытая музыка и ваши треки',
    'email': 'Электронная почта',
    'pass': 'Пароль',
    'signin': 'Войти',
    'google': 'Войти через Google',
    'localauth': 'Вход пока работает локально, без облачного аккаунта',
    'badlogin': 'Введите почту и пароль (от 6 символов)',
    'lib': 'Библиотека',
    'libsub': 'Плейлисты и ваши треки',
    'impbtn': 'Импорт по ссылке',
    'own': 'Свой трек',
    'search': 'Поиск',
    'offline': 'Офлайн',
    'settings': 'Настройки',
    'searchph': 'Трек или исполнитель',
    'none': 'Ничего не найдено',
    'nof': 'Не нашли? Вставьте ссылку SoundCloud',
    'nokey': 'Для Jamendo нужен client_id (см. README)',
    'imp': 'Импорт плейлиста',
    'impsub': 'Добавьте плейлист из SoundCloud по ссылке',
    'impph': 'Вставьте ссылку на плейлист…',
    'preview': 'Предпросмотр',
    'addpl': 'Добавить в библиотеку',
    'onlysc': 'Поддерживаются только плейлисты SoundCloud',
    'avail': 'Доступность воспроизведения зависит от SoundCloud',
    'scpending':
        'Воспроизведение плейлистов SoundCloud появится в следующей версии: пока сохраняется только карточка.',
    'bad': 'Нужна полная ссылка на плейлист soundcloud.com/автор/sets/название',
    'added': 'Добавлено',
    'play': 'Слушать',
    'dlall': 'Скачать всё',
    'mine': 'Мои треки',
    'fav': 'Избранное',
    'tracks': 'треков',
    'empty': 'Пока пусто. Найдите музыку в поиске или добавьте свой трек.',
    'emptyoff': 'Скачанные и свои треки появятся здесь',
    'offsub': 'Работает без интернета',
    'nodl': 'Автор отключил скачивание',
    'dlfail': 'Не удалось скачать',
    'downloaded': 'Скачано',
    'noplay': 'Этот трек нельзя воспроизвести',
    'pickfile': 'Выбрать файл',
    'pickcover': 'Сменить обложку',
    'ttl': 'Название',
    'art': 'Исполнитель',
    'save': 'Сохранить',
    'ownsub': 'Файл с телефона и своя обложка',
    'nofile': 'Выберите аудиофайл',
    'lang': 'Язык',
    'signout': 'Выйти',
    'storage': 'Хранилище',
    'clear': 'Удалить загрузки',
    'cleared': 'Загрузки удалены',
    'bat': 'Фоновое воспроизведение',
    'battext':
        'На Xiaomi (HyperOS): Настройки → Приложения → SoundCloud rain. Включите автозапуск, экономию батареи «Нет ограничений» и показ на экране блокировки.',
    'account': 'Аккаунт',
    'queue': 'Очередь',
    'remove': 'Удалить',
    'delq': 'Удалить из библиотеки?',
    'cancel': 'Отмена',
    'neterr': 'Нет соединения',
  },
  'en': {
    'tag': 'Open music and your own tracks',
    'email': 'Email',
    'pass': 'Password',
    'signin': 'Sign in',
    'google': 'Continue with Google',
    'localauth': 'Sign-in is local for now, without a cloud account',
    'badlogin': 'Enter an email and a password (6+ characters)',
    'lib': 'Library',
    'libsub': 'Playlists and your tracks',
    'impbtn': 'Import by link',
    'own': 'Your track',
    'search': 'Search',
    'offline': 'Offline',
    'settings': 'Settings',
    'searchph': 'Track or artist',
    'none': 'Nothing found',
    'nof': 'Can’t find it? Paste a SoundCloud link',
    'nokey': 'Jamendo needs a client_id (see README)',
    'imp': 'Import playlist',
    'impsub': 'Add a playlist from SoundCloud by link',
    'impph': 'Paste playlist link…',
    'preview': 'Preview playlist',
    'addpl': 'Add to library',
    'onlysc': 'Only SoundCloud playlists are supported',
    'avail': 'Playback availability depends on SoundCloud',
    'scpending':
        'SoundCloud playlist playback arrives in the next version: only the card is saved for now.',
    'bad': 'Enter a full playlist link: soundcloud.com/artist/sets/name',
    'added': 'Added',
    'play': 'Play',
    'dlall': 'Download all',
    'mine': 'My tracks',
    'fav': 'Favorites',
    'tracks': 'tracks',
    'empty': 'Nothing here yet. Find music in Search or add your own track.',
    'emptyoff': 'Downloaded and your own tracks will appear here',
    'offsub': 'Works without internet',
    'nodl': 'The author disabled downloads',
    'dlfail': 'Download failed',
    'downloaded': 'Downloaded',
    'noplay': 'This track can’t be played',
    'pickfile': 'Choose file',
    'pickcover': 'Change cover',
    'ttl': 'Title',
    'art': 'Artist',
    'save': 'Save',
    'ownsub': 'A file from your phone and your own cover',
    'nofile': 'Choose an audio file',
    'lang': 'Language',
    'signout': 'Sign out',
    'storage': 'Storage',
    'clear': 'Delete downloads',
    'cleared': 'Downloads deleted',
    'bat': 'Background playback',
    'battext':
        'On Xiaomi (HyperOS): Settings → Apps → SoundCloud rain. Enable autostart, set battery saver to “No restrictions” and allow lock screen display.',
    'account': 'Account',
    'queue': 'Queue',
    'remove': 'Remove',
    'delq': 'Remove from library?',
    'cancel': 'Cancel',
    'neterr': 'No connection',
  },
};

String tr(String k) => _s[app.lang]?[k] ?? k;

// ----------------------------------------------------------------- models
class Track {
  Track({
    required this.id,
    required this.title,
    required this.artist,
    required this.source,
    this.coverUrl,
    this.coverPath,
    this.streamUrl,
    this.downloadUrl,
    this.localPath,
    this.downloadable = true,
    this.durationSec = 0,
  });

  final String id, title, artist, source; // source: audius | jamendo | own
  final String? coverUrl, coverPath, streamUrl, downloadUrl, localPath;
  final bool downloadable;
  final int durationSec;

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'artist': artist,
        'source': source,
        'coverUrl': coverUrl,
        'coverPath': coverPath,
        'streamUrl': streamUrl,
        'downloadUrl': downloadUrl,
        'localPath': localPath,
        'downloadable': downloadable,
        'durationSec': durationSec,
      };

  factory Track.fromJson(Map<String, dynamic> j) => Track(
        id: j['id'] as String,
        title: j['title'] as String? ?? '',
        artist: j['artist'] as String? ?? '',
        source: j['source'] as String? ?? 'own',
        coverUrl: j['coverUrl'] as String?,
        coverPath: j['coverPath'] as String?,
        streamUrl: j['streamUrl'] as String?,
        downloadUrl: j['downloadUrl'] as String?,
        localPath: j['localPath'] as String?,
        downloadable: j['downloadable'] as bool? ?? true,
        durationSec: (j['durationSec'] as num?)?.toInt() ?? 0,
      );
}

class Playlist {
  Playlist({
    required this.id,
    required this.name,
    this.author = '',
    this.scUrl,
    this.coverUrl,
    List<Track>? tracks,
  }) : tracks = tracks ?? [];

  final String id;
  String name, author;
  final String? scUrl, coverUrl;
  final List<Track> tracks;

  String get title =>
      id == 'fav' ? tr('fav') : (id == 'own' ? tr('mine') : name);

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'author': author,
        'scUrl': scUrl,
        'coverUrl': coverUrl,
        'tracks': tracks.map((e) => e.toJson()).toList(),
      };

  factory Playlist.fromJson(Map<String, dynamic> j) => Playlist(
        id: j['id'] as String,
        name: j['name'] as String? ?? '',
        author: j['author'] as String? ?? '',
        scUrl: j['scUrl'] as String?,
        coverUrl: j['coverUrl'] as String?,
        tracks: ((j['tracks'] as List?) ?? [])
            .map((e) => Track.fromJson(Map<String, dynamic>.from(e as Map)))
            .toList(),
      );
}

class ScInfo {
  ScInfo(this.title, this.author, this.thumb, this.url);
  final String title, author, url;
  final String? thumb;
}

// ------------------------------------------------------------------ state
final AppState app = AppState();

class AppState extends ChangeNotifier {
  String lang = 'ru';
  String? email;
  final List<Playlist> playlists = [];
  final Map<String, String> files = {}; // trackId -> downloaded file path
  final Set<String> downloading = {};

  final AudioPlayer player = AudioPlayer();
  List<Track> queue = [];
  int index = -1;
  Track? get current => (index >= 0 && index < queue.length) ? queue[index] : null;

  late SharedPreferences _prefs;
  late Directory dir;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    dir = await getApplicationDocumentsDirectory();
    final sys = ui.PlatformDispatcher.instance.locale.languageCode;
    lang = sys == 'ru' ? 'ru' : 'en';
    final raw = _prefs.getString('state');
    if (raw != null) {
      try {
        final j = jsonDecode(raw) as Map<String, dynamic>;
        lang = j['lang'] as String? ?? lang;
        email = j['email'] as String?;
        playlists.addAll(((j['playlists'] as List?) ?? [])
            .map((e) => Playlist.fromJson(Map<String, dynamic>.from(e as Map))));
        files.addAll(Map<String, String>.from((j['files'] as Map?) ?? {}));
      } catch (_) {}
    }
    player.currentIndexStream.listen((i) {
      if (i != null && i != index) {
        index = i;
        notifyListeners();
      }
    });
  }

  Future<void> save() async {
    await _prefs.setString(
        'state',
        jsonEncode({
          'lang': lang,
          'email': email,
          'playlists': playlists.map((e) => e.toJson()).toList(),
          'files': files,
        }));
  }

  // --- account (local stub; Firebase comes later)
  Future<void> signIn(String mail) async {
    email = mail;
    await save();
    notifyListeners();
  }

  Future<void> signOut() async {
    await player.stop();
    queue = [];
    index = -1;
    email = null;
    await save();
    notifyListeners();
  }

  Future<void> setLang(String l) async {
    lang = l;
    await save();
    notifyListeners();
  }

  // --- library
  List<Playlist> get visiblePlaylists =>
      playlists.where((p) => p.tracks.isNotEmpty || p.scUrl != null).toList();

  Playlist _sys(String id) {
    var p = playlists.where((e) => e.id == id).firstOrNull;
    if (p == null) {
      p = Playlist(id: id, name: id);
      playlists.insert(0, p);
    }
    return p;
  }

  bool isFav(Track t) => playlists
      .where((p) => p.id == 'fav')
      .any((p) => p.tracks.any((e) => e.id == t.id));

  Future<bool> toggleFav(Track t) async {
    final p = _sys('fav');
    final i = p.tracks.indexWhere((e) => e.id == t.id);
    if (i >= 0) {
      p.tracks.removeAt(i);
    } else {
      p.tracks.add(t);
    }
    await save();
    notifyListeners();
    return i < 0;
  }

  Future<void> addPlaylist(Playlist p) async {
    playlists.removeWhere((e) => e.id == p.id);
    playlists.add(p);
    await save();
    notifyListeners();
  }

  Future<void> deletePlaylist(Playlist p) async {
    for (final t in List<Track>.from(p.tracks)) {
      await removeTrack(p, t);
    }
    playlists.remove(p);
    await save();
    notifyListeners();
  }

  void _del(String? path) {
    if (path == null) return;
    try {
      File(path).deleteSync();
    } catch (_) {}
  }

  Future<void> removeTrack(Playlist p, Track t) async {
    p.tracks.removeWhere((e) => e.id == t.id);
    final still = playlists.any((q) => q.tracks.any((e) => e.id == t.id));
    if (!still) {
      if (t.source == 'own') {
        _del(t.localPath);
        _del(t.coverPath);
      } else {
        _del(files.remove(t.id));
      }
    }
    await save();
    notifyListeners();
  }

  String _ext(String p, String def) {
    final i = p.lastIndexOf('.');
    final j = p.lastIndexOf('/');
    return (i > j && i >= 0) ? p.substring(i) : def;
  }

  Future<void> addOwnTrack({
    required String srcPath,
    required String title,
    required String artist,
    String? coverSrc,
  }) async {
    final id = 'own_${DateTime.now().microsecondsSinceEpoch}';
    final d = Directory('${dir.path}/own');
    await d.create(recursive: true);
    final f = await File(srcPath).copy('${d.path}/$id${_ext(srcPath, '.mp3')}');
    String? cp;
    if (coverSrc != null) {
      cp = (await File(coverSrc).copy('${d.path}/$id.cover${_ext(coverSrc, '.jpg')}')).path;
    }
    _sys('own').tracks.add(Track(
          id: id,
          title: title,
          artist: artist,
          source: 'own',
          localPath: f.path,
          coverPath: cp,
        ));
    await save();
    notifyListeners();
  }

  // --- offline
  String? _localPathOf(Track t) => t.localPath ?? files[t.id];

  bool isLocal(Track t) {
    final p = _localPathOf(t);
    return p != null && File(p).existsSync();
  }

  List<Track> offlineTracks() {
    final seen = <String>{};
    final out = <Track>[];
    for (final p in playlists) {
      for (final t in p.tracks) {
        if (isLocal(t) && seen.add(t.id)) out.add(t);
      }
    }
    return out;
  }

  /// Returns an error text, or null on success.
  Future<String?> download(Track t) async {
    if (!t.downloadable) return tr('nodl');
    final url = t.downloadUrl ?? t.streamUrl;
    if (url == null) return tr('dlfail');
    if (downloading.contains(t.id)) return null;
    downloading.add(t.id);
    notifyListeners();
    try {
      final res = await http.Client()
          .send(http.Request('GET', Uri.parse(url)))
          .timeout(const Duration(seconds: 30));
      if (res.statusCode != 200) throw 'HTTP ${res.statusCode}';
      final safe = t.id.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '_');
      final f = File('${dir.path}/dl_$safe.mp3');
      await res.stream.pipe(f.openWrite());
      files[t.id] = f.path;
      await save();
      return null;
    } catch (e) {
      return '${tr('dlfail')}: $e';
    } finally {
      downloading.remove(t.id);
      notifyListeners();
    }
  }

  Future<void> clearDownloads() async {
    for (final p in files.values) {
      _del(p);
    }
    files.clear();
    await save();
    notifyListeners();
  }

  // --- playback
  Uri? _art(Track t) {
    final cp = t.coverPath;
    if (cp != null) return Uri.file(cp);
    final u = t.coverUrl;
    if (u != null && u.isNotEmpty) return Uri.tryParse(u);
    return null;
  }

  AudioSource _src(Track t) {
    final tag = MediaItem(
      id: t.id,
      title: t.title,
      artist: t.artist,
      artUri: _art(t),
      duration: t.durationSec > 0 ? Duration(seconds: t.durationSec) : null,
    );
    final lp = _localPathOf(t);
    if (lp != null && File(lp).existsSync()) {
      return AudioSource.file(lp, tag: tag);
    }
    return AudioSource.uri(Uri.parse(t.streamUrl ?? ''), tag: tag);
  }

  /// Returns an error text, or null on success.
  Future<String?> playQueue(List<Track> list, int start) async {
    final playable = <Track>[];
    var si = 0;
    for (var i = 0; i < list.length; i++) {
      final t = list[i];
      final ok = isLocal(t) || t.streamUrl != null;
      if (ok) {
        if (i == start) si = playable.length;
        playable.add(t);
      } else if (i == start) {
        return tr('noplay');
      }
    }
    if (playable.isEmpty) return tr('noplay');
    queue = playable;
    index = si;
    try {
      await player.setAudioSource(
        ConcatenatingAudioSource(children: playable.map(_src).toList()),
        initialIndex: si,
        initialPosition: Duration.zero,
      );
      player.play();
    } catch (e) {
      return '${tr('noplay')}: $e';
    }
    notifyListeners();
    return null;
  }
}

// --------------------------------------------------------- music sources
String _audiusStream(String id) => Uri.https('api.audius.co', '/v1/tracks/$id/stream', {
      'app_name': kApp,
      if (kAudiusKey.isNotEmpty) 'api_key': kAudiusKey,
    }).toString();

Future<List<Track>> searchAudius(String q) async {
  final u = Uri.https('api.audius.co', '/v1/tracks/search', {
    'query': q,
    'limit': '20',
    'app_name': kApp,
    if (kAudiusKey.isNotEmpty) 'api_key': kAudiusKey,
  });
  final r = await http.get(u).timeout(const Duration(seconds: 15));
  if (r.statusCode != 200) throw 'HTTP ${r.statusCode}';
  final data = (jsonDecode(r.body)['data'] as List?) ?? [];
  final out = <Track>[];
  for (final e in data) {
    final m = Map<String, dynamic>.from(e as Map);
    if (m['is_streamable'] == false) continue;
    final id = m['id'].toString();
    String? art;
    final aw = m['artwork'];
    if (aw is Map) {
      art = (aw['480x480'] ?? aw['1000x1000'] ?? aw['150x150'])?.toString();
    }
    final user = m['user'];
    out.add(Track(
      id: 'audius_$id',
      title: (m['title'] ?? '').toString(),
      artist: user is Map ? (user['name'] ?? '').toString() : '',
      source: 'audius',
      coverUrl: art,
      streamUrl: _audiusStream(id),
      downloadUrl: _audiusStream(id),
      downloadable: m['is_downloadable'] == true,
      durationSec: (m['duration'] as num?)?.toInt() ?? 0,
    ));
  }
  return out;
}

Future<List<Track>> searchJamendo(String q) async {
  if (kJamendoId.isEmpty) throw NoKey();
  final u = Uri.https('api.jamendo.com', '/v3.0/tracks/', {
    'client_id': kJamendoId,
    'format': 'json',
    'limit': '20',
    'search': q,
    'audioformat': 'mp32',
  });
  final r = await http.get(u).timeout(const Duration(seconds: 15));
  if (r.statusCode != 200) throw 'HTTP ${r.statusCode}';
  final data = (jsonDecode(r.body)['results'] as List?) ?? [];
  return data.map<Track>((e) {
    final m = Map<String, dynamic>.from(e as Map);
    return Track(
      id: 'jamendo_${m['id']}',
      title: (m['name'] ?? '').toString(),
      artist: (m['artist_name'] ?? '').toString(),
      source: 'jamendo',
      coverUrl: m['image']?.toString(),
      streamUrl: m['audio']?.toString(),
      downloadUrl: m['audiodownload']?.toString(),
      downloadable: m['audiodownload_allowed'] == true,
      durationSec: (m['duration'] as num?)?.toInt() ?? 0,
    );
  }).toList();
}

// ------------------------------------------------------------- SoundCloud
String? cleanScUrl(String raw) {
  try {
    var s = raw.trim();
    if (!s.startsWith('http')) s = 'https://$s';
    final u = Uri.parse(s);
    final h = u.host.toLowerCase();
    if (!(h == 'soundcloud.com' || h.endsWith('.soundcloud.com'))) return null;
    final seg = u.pathSegments.where((e) => e.isNotEmpty).toList();
    if (seg.length < 3 || seg[1] != 'sets') return null;
    return 'https://soundcloud.com/${seg.take(4).join('/')}';
  } catch (_) {
    return null;
  }
}

Future<ScInfo> fetchOembed(String url) async {
  final r = await http
      .get(Uri.https('soundcloud.com', '/oembed', {'format': 'json', 'url': url}))
      .timeout(const Duration(seconds: 15));
  if (r.statusCode != 200) throw 'HTTP ${r.statusCode}';
  final j = jsonDecode(r.body) as Map<String, dynamic>;
  return ScInfo((j['title'] ?? '').toString(), (j['author_name'] ?? '').toString(),
      j['thumbnail_url']?.toString(), url);
}
