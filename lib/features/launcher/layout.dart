import 'package:flutter/widgets.dart';

import '../../data/scenario.dart';
import 'artwork.dart';

/// Slots keep their positions even if an app is removed. Apps absent from both
/// lists are still installed and available from Spotlight and the library.
class HomeLayout {
  static const pageSize = 24;
  static const dockStart = pageSize * 2;
  static const capacity = dockStart + 4;
  final List<LauncherApp?> slots;
  final Set<LauncherApp> removed;

  HomeLayout._(List<LauncherApp?> slots, Set<LauncherApp> removed)
    : slots = List.unmodifiable(slots),
      removed = Set.unmodifiable(removed);

  factory HomeLayout.initial() => HomeLayout._([
    ...homeApps,
    ...List.filled(pageSize - homeApps.length, null),
    ...secondApps,
    ...List.filled(pageSize - secondApps.length, null),
    ...dockApps,
  ], {});

  factory HomeLayout.read(Scenario data) {
    final json = data.launcher['layout'];
    if (json is! Map || json['slots'] is! List || json['removed'] is! List) {
      return HomeLayout.initial();
    }
    final slots = json['slots'] as List;
    final removed = json['removed'] as List;
    final ids = LauncherApp.values.asNameMap();
    final seen = <String>{};
    if (slots.length != capacity || removed.contains(null)) {
      return HomeLayout.initial();
    }
    for (final id in slots.followedBy(removed)) {
      if (id != null &&
          (id is! String || !ids.containsKey(id) || !seen.add(id))) {
        return HomeLayout.initial();
      }
    }
    return HomeLayout._(
      [for (final id in slots) ids[id]],
      {for (final id in removed) ids[id]!},
    );
  }

  Json toJson() => {
    'slots': [for (final app in slots) app?.name],
    'removed': [for (final app in removed) app.name],
  };

  Iterable<LauncherApp> get installed =>
      LauncherApp.values.where((app) => !removed.contains(app));

  HomeLayout remove(LauncherApp app, {required bool delete}) => HomeLayout._(
    [for (final slot in slots) slot == app ? null : slot],
    {...removed, if (delete) app},
  );

  HomeLayout? add(LauncherApp app, int page) {
    if (slots.contains(app)) return this;
    final start = page == 2 ? pageSize : 0;
    for (var i = 0; i < dockStart; i++) {
      final index = (start + i) % dockStart;
      if (slots[index] == null) {
        return HomeLayout._(
          [...slots]..[index] = app,
          {...removed}..remove(app),
        );
      }
    }
    return null;
  }

  HomeLayout move(int from, int to) {
    final next = [...slots];
    final app = next[from];
    if (from == to || app == null) return this;
    if (next[to] == null || from ~/ pageSize != to ~/ pageSize) {
      // A cross-page swap never pushes an unrelated icon out of the dock.
      next[from] = next[to];
      next[to] = app;
    } else {
      next.removeAt(from);
      next.insert(to, app);
    }
    return HomeLayout._(next, removed);
  }
}

const libraryGroups = <String, List<LauncherApp>>{
  'social': [
    LauncherApp.line,
    LauncherApp.instagram,
    LauncherApp.facebook,
    LauncherApp.messenger,
    LauncherApp.xSocial,
    LauncherApp.zalo,
    LauncherApp.whatsapp,
    LauncherApp.messages,
    LauncherApp.phone,
    LauncherApp.faceTime,
    LauncherApp.zoom,
  ],
  'entertainment': [
    LauncherApp.youtube,
    LauncherApp.spotify,
    LauncherApp.tiktok,
    LauncherApp.music,
    LauncherApp.netflix,
    LauncherApp.tv,
    LauncherApp.games,
    LauncherApp.podcast,
    LauncherApp.books,
    LauncherApp.movies,
    LauncherApp.garageBand,
  ],
  'photo': [
    LauncherApp.photos,
    LauncherApp.camera,
    LauncherApp.googlePhotos,
    LauncherApp.preview,
  ],
  'utilities': [
    LauncherApp.store,
    LauncherApp.settings,
    LauncherApp.clock,
    LauncherApp.calculator,
    LauncherApp.utilities,
    LauncherApp.translate,
    LauncherApp.find,
    LauncherApp.measure,
    LauncherApp.magnifier,
    LauncherApp.support,
    LauncherApp.shortcuts,
    LauncherApp.control,
    LauncherApp.auth,
    LauncherApp.tips,
    LauncherApp.voiceMemos,
  ],
  'work': [
    LauncherApp.exercise,
    LauncherApp.mail,
    LauncherApp.calendar,
    LauncherApp.wallet,
    LauncherApp.stocks,
    LauncherApp.token,
    LauncherApp.notes,
    LauncherApp.files,
    LauncherApp.reminders,
    LauncherApp.contacts,
    LauncherApp.freeform,
    LauncherApp.gmail,
    LauncherApp.outlook,
    LauncherApp.drive,
    LauncherApp.workvivo,
  ],
  'shopping': [LauncherApp.amazon, LauncherApp.mercari, LauncherApp.yahoo],
  'lifestyle': [
    LauncherApp.maps,
    LauncherApp.weather,
    LauncherApp.health,
    LauncherApp.watch,
    LauncherApp.fitness,
    LauncherApp.home,
    LauncherApp.journal,
    LauncherApp.safari,
    LauncherApp.chrome,
    LauncherApp.google,
    LauncherApp.googleMaps,
  ],
};

extension AppLabel on LauncherApp {
  static const labels = <LauncherApp, (String, String)>{
    LauncherApp.calendar: ('Calendar', 'Lịch'),
    LauncherApp.photos: ('Photos', 'Ảnh'),
    LauncherApp.camera: ('Camera', 'Camera'),
    LauncherApp.mail: ('Mail', 'Mail'),
    LauncherApp.notes: ('Notes', 'Ghi chú'),
    LauncherApp.reminders: ('Reminders', 'Lời nhắc'),
    LauncherApp.clock: ('Clock', 'Đồng hồ'),
    LauncherApp.games: ('Games', 'Trò chơi'),
    LauncherApp.maps: ('Maps', 'Bản đồ'),
    LauncherApp.health: ('Health', 'Sức khỏe'),
    LauncherApp.wallet: ('Wallet', 'Ví'),
    LauncherApp.settings: ('Settings', 'Cài đặt'),
    LauncherApp.files: ('Files', 'Tệp'),
    LauncherApp.weather: ('Weather', 'Thời tiết'),
    LauncherApp.stocks: ('Stocks', 'Chứng khoán'),
    LauncherApp.find: ('Find My', 'Tìm'),
    LauncherApp.home: ('Home', 'Nhà'),
    LauncherApp.podcast: ('Podcasts', 'Podcast'),
    LauncherApp.books: ('Books', 'Sách'),
    LauncherApp.fitness: ('Fitness', 'Thể dục'),
    LauncherApp.contacts: ('Contacts', 'Danh bạ'),
    LauncherApp.preview: ('Preview', 'Xem trước'),
    LauncherApp.utilities: ('Utilities', 'Tiện ích'),
    LauncherApp.translate: ('Translate', 'Dịch'),
    LauncherApp.freeform: ('Freeform', 'Freeform'),
    LauncherApp.journal: ('Journal', 'Nhật ký'),
    LauncherApp.tips: ('Tips', 'Mẹo'),
    LauncherApp.token: ('Token', 'Token'),
    LauncherApp.phone: ('Phone', 'Điện thoại'),
    LauncherApp.messages: ('Messages', 'Tin nhắn'),
    LauncherApp.music: ('Music', 'Nhạc'),
    LauncherApp.googleMaps: ('Google Maps', 'Google Maps'),
    LauncherApp.googlePhotos: ('Google Photos', 'Google Ảnh'),
    LauncherApp.mercari: ('Mercari', 'Mercari'),
    LauncherApp.drive: ('Drive', 'Drive'),
    LauncherApp.calculator: ('Calculator', 'Máy tính'),
    LauncherApp.shortcuts: ('Shortcuts', 'Phím tắt'),
    LauncherApp.voiceMemos: ('Voice Memos', 'Ghi âm'),
    LauncherApp.measure: ('Measure', 'Đo'),
    LauncherApp.magnifier: ('Magnifier', 'Kính lúp'),
    LauncherApp.support: ('Apple Support', 'Hỗ trợ Apple'),
  };

  String title(BuildContext context, Scenario data) {
    if (this == LauncherApp.exercise) return data.launcher['displayName'];
    return switch (Localizations.localeOf(context).languageCode) {
      'vi' => labels[this]?.$2 ?? label,
      'en' => labels[this]?.$1 ?? label,
      _ => label,
    };
  }

  bool matches(BuildContext context, Scenario data, String input) {
    if (this == LauncherApp.exercise) return data.matches(input);
    final q = normalize(input);
    return q.isNotEmpty &&
        [
          label,
          title(context, data),
          labels[this]?.$1 ?? name,
        ].any((text) => normalize(text).contains(q));
  }
}
