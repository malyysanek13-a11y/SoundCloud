import 'dart:io';
import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:just_audio/just_audio.dart';
import 'package:permission_handler/permission_handler.dart';

import 'core.dart';
import 'ui.dart';

// ================================================================== login
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final mail = TextEditingController();
  final pass = TextEditingController();

  @override
  void dispose() {
    mail.dispose();
    pass.dispose();
    super.dispose();
  }

  void _email() {
    final m = mail.text.trim();
    if (!m.contains('@') || pass.text.length < 6) {
      toast(tr('badlogin'));
      return;
    }
    app.signIn(m);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(24, 30, 24, 24), children: [
            Center(child: Image.asset('assets/logo.png', width: 230)),
            const SizedBox(height: 6),
            const Center(child: Text('SoundCloud rain', style: h1)),
            const SizedBox(height: 6),
            Center(child: Text(tr('tag'), style: subStyle)),
            const SizedBox(height: 34),
            GlassField(
                controller: mail,
                hint: tr('email'),
                icon: Icons.mail_outline_rounded,
                keyboard: TextInputType.emailAddress),
            const SizedBox(height: 12),
            GlassField(
                controller: pass,
                hint: tr('pass'),
                icon: Icons.lock_outline_rounded,
                obscure: true),
            const SizedBox(height: 16),
            GlassPill(tr('signin'), null, _email, strong: true),
            const SizedBox(height: 12),
            GlassPill(tr('google'), Icons.g_mobiledata_rounded, () => app.signIn('google@local')),
            const SizedBox(height: 18),
            Center(child: Text(tr('localauth'), style: subStyle, textAlign: TextAlign.center)),
          ]),
        ),
      );
}

// =================================================================== shell
Future<void> openPlayer(BuildContext c) => Navigator.of(c).push(PageRouteBuilder(
      opaque: true,
      transitionDuration: const Duration(milliseconds: 320),
      pageBuilder: (_, __, ___) => const PlayerScreen(),
      transitionsBuilder: (_, a, __, child) => SlideTransition(
        position: Tween<Offset>(begin: const Offset(0, 1), end: Offset.zero)
            .animate(CurvedAnimation(parent: a, curve: Curves.easeOutCubic)),
        child: child,
      ),
    ));

Future<void> playFrom(BuildContext c, List<Track> list, int i) async {
  final err = await app.playQueue(list, i);
  if (err != null) {
    toast(err);
  } else if (c.mounted) {
    openPlayer(c);
  }
}

class Shell extends StatefulWidget {
  const Shell({super.key});

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  int tab = 0;

  @override
  void initState() {
    super.initState();
    if (Platform.isAndroid) Permission.notification.request();
  }

  @override
  Widget build(BuildContext context) {
    final bottom = MediaQuery.of(context).padding.bottom;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        bottom: false,
        child: ListenableBuilder(
          listenable: app,
          builder: (c, _) => Stack(children: [
            IndexedStack(index: tab, children: const [
              LibraryScreen(),
              SearchScreen(),
              OfflineScreen(),
              SettingsScreen(),
            ]),
            Positioned(
              left: 14,
              right: 14,
              bottom: 12 + bottom,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                if (app.current != null) ...[const MiniPlayer(), const SizedBox(height: 10)],
                Glass(
                  radius: 34,
                  padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 6),
                  child: Row(mainAxisAlignment: MainAxisAlignment.spaceAround, children: [
                    _nav(0, Icons.library_music_rounded, tr('lib')),
                    _nav(1, Icons.search_rounded, tr('search')),
                    _nav(2, Icons.download_done_rounded, tr('offline')),
                    _nav(3, Icons.settings_rounded, tr('settings')),
                  ]),
                ),
              ]),
            ),
          ]),
        ),
      ),
    );
  }

  Widget _nav(int i, IconData icon, String label) {
    final on = tab == i;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: () => setState(() => tab = i),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          color: on ? w(.16) : Colors.transparent,
        ),
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          Icon(icon, size: 22, color: on ? Colors.white : Colors.white60),
          const SizedBox(height: 2),
          Text(label,
              style: TextStyle(fontSize: 11, color: on ? Colors.white : Colors.white60)),
        ]),
      ),
    );
  }
}

class MiniPlayer extends StatelessWidget {
  const MiniPlayer({super.key});

  @override
  Widget build(BuildContext context) {
    final t = app.current;
    if (t == null) return const SizedBox.shrink();
    return Glass(
      radius: 28,
      onTap: () => openPlayer(context),
      padding: const EdgeInsets.fromLTRB(8, 8, 8, 8),
      child: Row(children: [
        CoverThumb(track: t, size: 46, radius: 18),
        const SizedBox(width: 12),
        Expanded(
          child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(t.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(fontWeight: FontWeight.w500)),
            Text(t.artist, maxLines: 1, overflow: TextOverflow.ellipsis, style: subStyle),
          ]),
        ),
        StreamBuilder<bool>(
          stream: app.player.playingStream,
          builder: (c, s) {
            final playing = s.data ?? false;
            return IconButton(
              icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded, size: 30),
              onPressed: () => playing ? app.player.pause() : app.player.play(),
            );
          },
        ),
      ]),
    );
  }
}

// ================================================================ library
class LibraryScreen extends StatelessWidget {
  const LibraryScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          final pls = app.visiblePlaylists;
          return ListView(padding: const EdgeInsets.fromLTRB(18, 16, 18, 210), children: [
            Row(children: [
              Image.asset('assets/logo.png', width: 54),
              const SizedBox(width: 10),
              Text(tr('lib'), style: h1),
            ]),
            const SizedBox(height: 4),
            Text(tr('libsub'), style: subStyle),
            const SizedBox(height: 16),
            Row(children: [
              Expanded(
                  child: GlassPill(tr('impbtn'), Icons.link_rounded,
                      () => push(c, const ImportLinkScreen()),
                      strong: true)),
              const SizedBox(width: 10),
              Expanded(
                  child: GlassPill(
                      tr('own'), Icons.add_rounded, () => push(c, const OwnTrackScreen()))),
            ]),
            const SizedBox(height: 16),
            if (pls.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text(tr('empty'), textAlign: TextAlign.center, style: subStyle),
              ),
            for (final p in pls)
              Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: Glass(
                  radius: 26,
                  padding: const EdgeInsets.all(12),
                  onTap: () => push(c, PlaylistScreen(p)),
                  child: Row(children: [
                    CoverThumb(
                        track: p.tracks.firstOrNull,
                        url: p.coverUrl,
                        seed: p.id,
                        size: 56,
                        radius: 16),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                        Text(p.title,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontWeight: FontWeight.w500, fontSize: 16)),
                        Text('${p.tracks.length} ${tr('tracks')}', style: subStyle),
                      ]),
                    ),
                  ]),
                ),
              ),
          ]);
        },
      );
}

class PlaylistScreen extends StatelessWidget {
  const PlaylistScreen(this.p, {super.key});

  final Playlist p;

  Future<void> _dlAll() async {
    var skipped = 0;
    for (final t in List<Track>.from(p.tracks)) {
      if (app.isLocal(t)) continue;
      if (!t.downloadable) {
        skipped++;
        continue;
      }
      final e = await app.download(t);
      if (e != null) {
        toast(e);
        return;
      }
    }
    toast(skipped > 0 ? '${tr('downloaded')} · ${tr('nodl')}: $skipped' : tr('downloaded'));
  }

  Future<void> _confirmRemove(BuildContext c, Track t) async {
    final ok = await showDialog<bool>(
      context: c,
      builder: (d) => AlertDialog(
        title: Text(tr('delq')),
        content: Text(t.title),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d, false), child: Text(tr('cancel'))),
          TextButton(onPressed: () => Navigator.pop(d, true), child: Text(tr('remove'))),
        ],
      ),
    );
    if (ok == true) await app.removeTrack(p, t);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: ListenableBuilder(
            listenable: app,
            builder: (c, _) => ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
              Align(
                alignment: Alignment.centerLeft,
                child: GlassCircle(
                    icon: Icons.arrow_back_ios_new_rounded,
                    size: 46,
                    onTap: () => Navigator.pop(c)),
              ),
              const SizedBox(height: 14),
              Center(
                child: CoverThumb(
                    track: p.tracks.firstOrNull,
                    url: p.coverUrl,
                    seed: p.id,
                    size: 160,
                    radius: 34),
              ),
              const SizedBox(height: 14),
              Center(child: Text(p.title, style: h1, textAlign: TextAlign.center)),
              Center(
                  child: Text(
                      p.author.isEmpty
                          ? '${p.tracks.length} ${tr('tracks')}'
                          : '${p.author} · ${p.tracks.length} ${tr('tracks')}',
                      style: subStyle)),
              const SizedBox(height: 16),
              if (p.scUrl != null)
                Glass(
                  radius: 24,
                  padding: const EdgeInsets.all(16),
                  child: Text(tr('scpending'), style: subStyle),
                ),
              if (p.tracks.isNotEmpty) ...[
                Row(children: [
                  Expanded(
                      child: GlassPill(tr('play'), Icons.play_arrow_rounded,
                          () => playFrom(c, p.tracks, 0),
                          strong: true)),
                  const SizedBox(width: 10),
                  Expanded(child: GlassPill(tr('dlall'), Icons.download_rounded, _dlAll)),
                ]),
                const SizedBox(height: 10),
              ],
              for (var i = 0; i < p.tracks.length; i++)
                TrackTile(
                  track: p.tracks[i],
                  onTap: () => playFrom(c, p.tracks, i),
                  onLongPress: () => _confirmRemove(c, p.tracks[i]),
                  trailing: [DlButton(p.tracks[i])],
                ),
            ]),
          ),
        ),
      );
}

// ================================================================= search
class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final ctl = TextEditingController();
  int src = 0;
  bool loading = false, searched = false;
  List<Track> results = [];

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final q = ctl.text.trim();
    if (q.isEmpty) return;
    setState(() => loading = true);
    try {
      final r = src == 0 ? await searchAudius(q) : await searchJamendo(q);
      if (!mounted) return;
      setState(() {
        results = r;
        searched = true;
      });
    } on NoKey {
      toast(tr('nokey'));
    } catch (e) {
      toast('${tr('neterr')}: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Widget _chip(int i, String label) {
    final on = src == i;
    return GestureDetector(
      onTap: () {
        setState(() => src = i);
        _go();
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 9),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(22),
          color: on ? w(.25) : w(.07),
          border: Border.all(color: w(.2)),
        ),
        child: Text(label, style: const TextStyle(fontSize: 14)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) => ListView(padding: const EdgeInsets.fromLTRB(18, 16, 18, 210), children: [
          Text(tr('search'), style: h1),
          const SizedBox(height: 14),
          GlassField(
              controller: ctl,
              hint: tr('searchph'),
              icon: Icons.search_rounded,
              onSubmit: (_) => _go()),
          const SizedBox(height: 12),
          Row(children: [_chip(0, 'Audius'), const SizedBox(width: 8), _chip(1, 'Jamendo')]),
          const SizedBox(height: 10),
          if (loading) const Padding(
            padding: EdgeInsets.all(24),
            child: Center(child: CircularProgressIndicator()),
          ),
          if (!loading && searched && results.isEmpty)
            Padding(
              padding: const EdgeInsets.all(20),
              child: Center(child: Text(tr('none'), style: subStyle)),
            ),
          for (var i = 0; i < results.length; i++)
            TrackTile(
              track: results[i],
              onTap: () => playFrom(c, results, i),
              trailing: [
                IconButton(
                  icon: Icon(
                      app.isFav(results[i])
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      color: app.isFav(results[i]) ? const Color(0xFFFF4D6D) : Colors.white),
                  onPressed: () async {
                    final added = await app.toggleFav(results[i]);
                    if (added) toast(tr('added'));
                  },
                ),
                DlButton(results[i]),
              ],
            ),
          const SizedBox(height: 14),
          Glass(
            radius: 30,
            onTap: () => push(c, const ImportLinkScreen()),
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Row(children: [
              const Icon(Icons.link_rounded, size: 20),
              const SizedBox(width: 10),
              Expanded(child: Text(tr('nof'), style: subStyle)),
            ]),
          ),
        ]),
      );
}

// ================================================================ offline
class OfflineScreen extends StatelessWidget {
  const OfflineScreen({super.key});

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          final list = app.offlineTracks();
          return ListView(padding: const EdgeInsets.fromLTRB(18, 16, 18, 210), children: [
            Text(tr('offline'), style: h1),
            const SizedBox(height: 4),
            Text(tr('offsub'), style: subStyle),
            const SizedBox(height: 14),
            if (list.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 40),
                child: Text(tr('emptyoff'), textAlign: TextAlign.center, style: subStyle),
              ),
            for (var i = 0; i < list.length; i++)
              TrackTile(
                track: list[i],
                onTap: () => playFrom(c, list, i),
                trailing: [DlButton(list[i])],
              ),
          ]);
        },
      );
}

// ============================================================ import link
class ImportLinkScreen extends StatefulWidget {
  const ImportLinkScreen({super.key});

  @override
  State<ImportLinkScreen> createState() => _ImportLinkScreenState();
}

class _ImportLinkScreenState extends State<ImportLinkScreen> {
  final ctl = TextEditingController();
  bool loading = false;
  ScInfo? info;

  @override
  void dispose() {
    ctl.dispose();
    super.dispose();
  }

  Future<void> _preview() async {
    final u = cleanScUrl(ctl.text);
    if (u == null) {
      toast(tr('bad'));
      setState(() => info = null);
      return;
    }
    setState(() => loading = true);
    try {
      final r = await fetchOembed(u);
      if (mounted) setState(() => info = r);
    } catch (e) {
      toast('${tr('neterr')}: $e');
    } finally {
      if (mounted) setState(() => loading = false);
    }
  }

  Future<void> _add() async {
    final i = info;
    if (i == null) return;
    await app.addPlaylist(Playlist(
      id: 'sc_${hashOf(i.url)}',
      name: i.title,
      author: i.author,
      scUrl: i.url,
      coverUrl: i.thumb,
    ));
    toast(tr('added'));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final i = info;
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
          Align(
            alignment: Alignment.centerLeft,
            child: GlassCircle(
                icon: Icons.arrow_back_ios_new_rounded,
                size: 46,
                onTap: () => Navigator.pop(context)),
          ),
          Center(child: Image.asset('assets/logo.png', width: 190)),
          Center(child: Text(tr('imp'), style: h1)),
          const SizedBox(height: 6),
          Center(child: Text(tr('impsub'), style: subStyle)),
          const SizedBox(height: 20),
          GlassField(
              controller: ctl,
              hint: tr('impph'),
              icon: Icons.link_rounded,
              onSubmit: (_) => _preview(),
              keyboard: TextInputType.url),
          const SizedBox(height: 12),
          GlassPill(tr('preview'), Icons.search_rounded, _preview, strong: true),
          if (loading)
            const Padding(
                padding: EdgeInsets.all(24), child: Center(child: CircularProgressIndicator())),
          if (i != null) ...[
            const SizedBox(height: 14),
            Glass(
              radius: 30,
              padding: const EdgeInsets.all(16),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Row(children: [
                  CoverThumb(url: i.thumb, seed: i.url, size: 86, radius: 20),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(i.title,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
                      Text(i.author, style: subStyle),
                    ]),
                  ),
                ]),
                const SizedBox(height: 12),
                Text(tr('scpending'), style: subStyle),
                const SizedBox(height: 12),
                GlassPill(tr('addpl'), Icons.add_rounded, _add, strong: true),
              ]),
            ),
          ],
          const SizedBox(height: 14),
          Glass(
            radius: 30,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 15),
            child: Row(children: [
              const Icon(Icons.shield_outlined, size: 22),
              const SizedBox(width: 12),
              Expanded(child: Text(tr('onlysc'), style: subStyle)),
            ]),
          ),
        ]),
      ),
    );
  }
}

// ============================================================== own track
class OwnTrackScreen extends StatefulWidget {
  const OwnTrackScreen({super.key});

  @override
  State<OwnTrackScreen> createState() => _OwnTrackScreenState();
}

class _OwnTrackScreenState extends State<OwnTrackScreen> {
  final title = TextEditingController();
  final artist = TextEditingController();
  String? audioPath, coverPath;

  @override
  void dispose() {
    title.dispose();
    artist.dispose();
    super.dispose();
  }

  Future<void> _pickAudio() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.audio);
    final f = r?.files.single;
    if (f?.path == null) return;
    setState(() {
      audioPath = f!.path;
      if (title.text.isEmpty) {
        title.text = f.name.replaceAll(RegExp(r'\.[^.]+$'), '');
      }
    });
  }

  Future<void> _pickCover() async {
    final r = await FilePicker.platform.pickFiles(type: FileType.image);
    final p = r?.files.single.path;
    if (p != null) setState(() => coverPath = p);
  }

  Future<void> _save() async {
    final a = audioPath;
    if (a == null) {
      toast(tr('nofile'));
      return;
    }
    final t = title.text.trim();
    if (t.isEmpty) return;
    await app.addOwnTrack(
      srcPath: a,
      title: t,
      artist: artist.text.trim().isEmpty ? '—' : artist.text.trim(),
      coverSrc: coverPath,
    );
    toast(tr('added'));
    if (mounted) Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: Colors.black,
        body: SafeArea(
          child: ListView(padding: const EdgeInsets.fromLTRB(18, 8, 18, 30), children: [
            Align(
              alignment: Alignment.centerLeft,
              child: GlassCircle(
                  icon: Icons.arrow_back_ios_new_rounded,
                  size: 46,
                  onTap: () => Navigator.pop(context)),
            ),
            const SizedBox(height: 10),
            Center(child: Text(tr('own'), style: h1)),
            const SizedBox(height: 4),
            Center(child: Text(tr('ownsub'), style: subStyle)),
            const SizedBox(height: 18),
            Center(
              child: GestureDetector(
                onTap: _pickCover,
                child: Glass(
                  radius: 36,
                  child: SizedBox(
                    width: 170,
                    height: 170,
                    child: ClipRRect(
                      borderRadius: BorderRadius.circular(36),
                      child: coverPath == null
                          ? Column(mainAxisAlignment: MainAxisAlignment.center, children: [
                              const Icon(Icons.image_outlined, size: 34),
                              const SizedBox(height: 8),
                              Text(tr('pickcover'), style: subStyle),
                            ])
                          : CoverImage(
                              track: Track(
                                  id: 'preview',
                                  title: '',
                                  artist: '',
                                  source: 'own',
                                  coverPath: coverPath)),
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            GlassPill(
              audioPath == null ? tr('pickfile') : audioPath!.split(RegExp(r'[\\/]')).last,
              Icons.audio_file_rounded,
              _pickAudio,
            ),
            const SizedBox(height: 12),
            GlassField(controller: title, hint: tr('ttl')),
            const SizedBox(height: 12),
            GlassField(controller: artist, hint: tr('art')),
            const SizedBox(height: 16),
            GlassPill(tr('save'), Icons.check_rounded, _save, strong: true),
          ]),
        ),
      );
}

// ============================================================== settings
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  Widget _lang(String code, String label) {
    final on = app.lang == code;
    return Expanded(
      child: GestureDetector(
        onTap: () => app.setLang(code),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 12),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(22),
            color: on ? w(.25) : Colors.transparent,
          ),
          child: Center(child: Text(label)),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) => ListView(padding: const EdgeInsets.fromLTRB(18, 16, 18, 210), children: [
          Text(tr('settings'), style: h1),
          const SizedBox(height: 18),
          Text(tr('lang'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Glass(
            radius: 26,
            padding: const EdgeInsets.all(5),
            child: Row(children: [_lang('ru', 'Русский'), _lang('en', 'English')]),
          ),
          const SizedBox(height: 22),
          Text(tr('storage'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          GlassPill(tr('clear'), Icons.delete_outline_rounded, () async {
            await app.clearDownloads();
            toast(tr('cleared'));
          }),
          const SizedBox(height: 22),
          Text(tr('bat'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 10),
          Glass(
            radius: 24,
            padding: const EdgeInsets.all(16),
            child: Text(tr('battext'), style: subStyle),
          ),
          const SizedBox(height: 22),
          Text(tr('account'), style: const TextStyle(fontSize: 17, fontWeight: FontWeight.w700)),
          const SizedBox(height: 4),
          Text(app.email ?? '', style: subStyle),
          const SizedBox(height: 10),
          GlassPill(tr('signout'), Icons.logout_rounded, app.signOut),
        ]),
      );
}

// ================================================================ player
class PlayerScreen extends StatelessWidget {
  const PlayerScreen({super.key});

  void _queue(BuildContext c) {
    showModalBottomSheet<void>(
      context: c,
      backgroundColor: Colors.transparent,
      builder: (d) => Padding(
        padding: const EdgeInsets.all(14),
        child: Glass(
          radius: 30,
          padding: const EdgeInsets.all(14),
          child: ListView(shrinkWrap: true, children: [
            Text(tr('queue'), style: const TextStyle(fontSize: 18, fontWeight: FontWeight.w700)),
            for (var i = 0; i < app.queue.length; i++)
              TrackTile(
                track: app.queue[i],
                onTap: () {
                  app.player.seek(Duration.zero, index: i);
                  Navigator.pop(d);
                },
              ),
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => ListenableBuilder(
        listenable: app,
        builder: (c, _) {
          final t = app.current;
          if (t == null) return const Scaffold(backgroundColor: Colors.black);
          return Scaffold(
            backgroundColor: Colors.black,
            body: Stack(fit: StackFit.expand, children: [
              CoverImage(track: t),
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0x80000000), Color(0x00000000), Color(0x00000000), Color(0xB8000000)],
                    stops: [0, .28, .42, 1],
                  ),
                ),
              ),
              Positioned(
                left: -100,
                bottom: -100,
                child: ImageFiltered(
                  imageFilter: ui.ImageFilter.blur(sigmaX: 60, sigmaY: 60),
                  child: Container(
                    width: 280,
                    height: 280,
                    decoration: const BoxDecoration(
                        shape: BoxShape.circle, color: Color(0x88FF6E28)),
                  ),
                ),
              ),
              SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(14, 8, 14, 14),
                  child: Column(children: [
                    Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Expanded(
                        child: Glass(
                          radius: 30,
                          padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
                          child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(t.title,
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(
                                        fontSize: 17, fontWeight: FontWeight.w700, height: 1.25)),
                                const SizedBox(height: 6),
                                Text(t.artist,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: const TextStyle(fontSize: 15, color: Colors.white70)),
                              ]),
                        ),
                      ),
                      const SizedBox(width: 10),
                      GlassCircle(
                          icon: Icons.keyboard_arrow_down_rounded,
                          size: 56,
                          onTap: () => Navigator.pop(c)),
                    ]),
                    const Spacer(),
                    Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                      GlassCircle(
                          icon: Icons.skip_previous_rounded,
                          size: 52,
                          onTap: () => app.player.seekToPrevious()),
                      const SizedBox(width: 16),
                      StreamBuilder<bool>(
                        stream: app.player.playingStream,
                        builder: (c, s) {
                          final playing = s.data ?? false;
                          return GlassCircle(
                            icon: playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                            size: 68,
                            onTap: () => playing ? app.player.pause() : app.player.play(),
                          );
                        },
                      ),
                      const SizedBox(width: 16),
                      GlassCircle(
                          icon: Icons.skip_next_rounded,
                          size: 52,
                          onTap: () => app.player.seekToNext()),
                    ]),
                    const SizedBox(height: 12),
                    StreamBuilder<Duration>(
                      stream: app.player.positionStream,
                      builder: (c, s) {
                        final pos = s.data ?? Duration.zero;
                        final dur = app.player.duration ?? Duration(seconds: t.durationSec);
                        final p = dur.inMilliseconds == 0
                            ? 0.0
                            : (pos.inMilliseconds / dur.inMilliseconds).clamp(0.0, 1.0).toDouble();
                        return Glass(
                          radius: 30,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                          child: SizedBox(
                            height: 76,
                            child: LayoutBuilder(builder: (c, box) {
                              final maxL = math.max(60.0, box.maxWidth - 60);
                              final left = (p * box.maxWidth).clamp(60.0, maxL).toDouble();
                              return Stack(children: [
                                Positioned.fill(
                                  child: Waveform(
                                    seed: t.id,
                                    progress: p,
                                    onSeek: (v) {
                                      if (dur.inMilliseconds > 0) app.player.seek(dur * v);
                                    },
                                  ),
                                ),
                                Positioned(
                                  left: left,
                                  top: 0,
                                  bottom: 0,
                                  child: IgnorePointer(
                                    child: Align(
                                      alignment: Alignment.centerLeft,
                                      child: FractionalTranslation(
                                        translation: const Offset(-.5, 0),
                                        child: Container(
                                          padding: const EdgeInsets.symmetric(
                                              horizontal: 12, vertical: 5),
                                          decoration: BoxDecoration(
                                            color: const Color(0x99000000),
                                            borderRadius: BorderRadius.circular(20),
                                            border: Border.all(color: w(.25)),
                                          ),
                                          child: Text('${fmt(pos)} | ${fmt(dur)}',
                                              style: const TextStyle(fontSize: 13)),
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ]);
                            }),
                          ),
                        );
                      },
                    ),
                    const SizedBox(height: 12),
                    Glass(
                      radius: 34,
                      padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
                      child: Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: [
                        IconButton(
                          icon: Icon(
                              app.isFav(t)
                                  ? Icons.favorite_rounded
                                  : Icons.favorite_border_rounded,
                              color: app.isFav(t) ? const Color(0xFFFF4D6D) : Colors.white),
                          onPressed: () => app.toggleFav(t),
                        ),
                        DlButton(t, size: 26),
                        IconButton(
                            icon: const Icon(Icons.queue_music_rounded),
                            onPressed: () => _queue(c)),
                        StreamBuilder<LoopMode>(
                          stream: app.player.loopModeStream,
                          builder: (c, s) {
                            final m = s.data ?? LoopMode.off;
                            return IconButton(
                              icon: Icon(
                                  m == LoopMode.one
                                      ? Icons.repeat_one_rounded
                                      : Icons.repeat_rounded,
                                  color: m == LoopMode.off ? Colors.white : const Color(0xFFFF8A4C)),
                              onPressed: () => app.player.setLoopMode(m == LoopMode.off
                                  ? LoopMode.all
                                  : (m == LoopMode.all ? LoopMode.one : LoopMode.off)),
                            );
                          },
                        ),
                      ]),
                    ),
                  ]),
                ),
              ),
            ]),
          );
        },
      );
}
