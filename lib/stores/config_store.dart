import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:json_annotation/json_annotation.dart';
import 'package:lemmy_api_client/v3.dart';
import 'package:mobx/mobx.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../l10n/l10n.dart';
import '../util/async_store.dart';
import '../util/mobx_provider.dart';

part 'config_store.g.dart';

/// Store managing user-level configuration such as theme or language
@JsonSerializable()
@LocaleConverter()
class ConfigStore extends _ConfigStore with _$ConfigStore, DisposableStore {
  static const _prefsKey = 'v1:ConfigStore';
  late final SharedPreferences _sharedPrefs;

  @visibleForTesting
  ConfigStore();

  factory ConfigStore.load(SharedPreferences sharedPrefs) {
    final store = _$ConfigStoreFromJson(
      jsonDecode(sharedPrefs.getString(_prefsKey) ?? '{}')
          as Map<String, dynamic>,
    ).._sharedPrefs = sharedPrefs;

    store.addReaction(autorun((_) => store.save()));

    return store;
  }

  Future<void> save() async {
    final serialized = jsonEncode(_$ConfigStoreToJson(this));

    await _sharedPrefs.setString(_prefsKey, serialized);
  }
}

abstract class _ConfigStore with Store {
  @observable
  @JsonKey(defaultValue: false)
  bool disableAnimations = false;

  @observable
  @JsonKey(defaultValue: true)
  bool useInAppBrowser = true;

  @observable
  @JsonKey(defaultValue: false)
  bool convertWebpToPng = false;

  // default value is set in the `LocaleConverter.fromJson`
  @observable
  Locale locale = const Locale('en');

  // post style
  @observable
  @JsonKey(defaultValue: false)
  bool compactPostView = false;

  @observable
  @JsonKey(defaultValue: false)
  bool postRoundedCornersV2 = false;

  @observable
  @JsonKey(defaultValue: false)
  bool postCardShadowV2 = false;

  @observable
  @JsonKey(defaultValue: true)
  bool showAvatars = true;

  @observable
  @JsonKey(defaultValue: true)
  bool showScores = true;

  @observable
  @JsonKey(defaultValue: false)
  bool hideOwnScores = false;

  // Opt-in display-only score hiding; leaves Lemmy API calls and sorting intact.
  @observable
  @JsonKey(defaultValue: false)
  bool hideAggregateScores = false;

  // Replaces numeric unread bell count with a muted dot to avoid obligation cues.
  @observable
  @JsonKey(defaultValue: false)
  bool hideUnreadBadge = false;

  // Opt-in 3-second send delay on reply/post submit; cancel restores draft text.
  @observable
  @JsonKey(defaultValue: false)
  bool sendDelayEnabled = false;

  // Opt-in greyscale/desaturation filter; preserves true OLED black surfaces.
  @observable
  @JsonKey(defaultValue: false)
  bool greyscaleMode = false;
  @observable
  @JsonKey(defaultValue: false)
  bool amoledTextSoftening = false;
  @observable
  @JsonKey(defaultValue: false)
  bool flatPullToRefresh = false;
  @observable
  @JsonKey(defaultValue: 0)
  int sessionTimerMinutes = 0;

  @observable
  @JsonKey(defaultValue: false)
  bool hideNegativeScorePosts = false;

  @observable
  @JsonKey(defaultValue: true)
  bool blurNsfw = true;

  @observable
  @JsonKey(defaultValue: <String>[])
  List<String> instanceFilter = [];

  // Opt-in client-side host filter for replies/mentions (#487); separate from post instanceFilter.
  List<String> blockedReplyInstances = [];

  @observable
  @JsonKey(defaultValue: true)
  bool showThumbnail = true;

  @observable
  @JsonKey(defaultValue: true)
  bool autoPlayVideo = true;

  @observable
  @JsonKey(defaultValue: true)
  bool autoMuteVideo = true;

  // font size
  @observable
  @JsonKey(defaultValue: 16)
  double titleFontSize = 16;

  @observable
  @JsonKey(defaultValue: 15)
  double postHeaderFontSize = 15;

  @observable
  @JsonKey(defaultValue: 15)
  double postBodySize = 15;

  @observable
  @JsonKey(defaultValue: 15)
  double commentTitleSize = 15;

  @observable
  @JsonKey(defaultValue: 15)
  double commentBodySize = 15;

  @observable
  @JsonKey(defaultValue: 3)
  double commentIndentWidth = 3;

  @observable
  @JsonKey(defaultValue: 8)
  double commentPillSize = 8;

  @observable
  @JsonKey(defaultValue: 14)
  double commentTimestampSize = 14;

  /// Allows the user to see the combined EVERYTHING feed, which can be
  /// confusing, so default it off.
  @observable
  @JsonKey(defaultValue: false)
  bool showEverythingFeed = false;

  // default is set in fromJson
  @observable
  @JsonKey(fromJson: _sortTypeFromJson)
  SortType defaultSortType = SortType.hot;

  @observable
  @JsonKey(fromJson: _commentSortTypeFromJson)
  CommentSortType defaultCommentSort = CommentSortType.hot;

  // default is set in fromJson
  @observable
  @JsonKey(fromJson: _postListingTypeFromJson)
  PostListingType defaultListingType = PostListingType.all;

  final lemmyImportState = AsyncStore<FullSiteView>();

  /// Copies over settings from lemmy to [ConfigStore]
  @action
  void copyLemmyUserSettings(LocalUserSettings localUserSettings) {
    showAvatars = localUserSettings.showAvatars;

    if (L10n.supportedLocales
        .contains(Locale(localUserSettings.interfaceLanguage))) {
      locale = Locale(localUserSettings.interfaceLanguage);
    }

    blurNsfw = localUserSettings.showNsfw;

    showScores = localUserSettings.showScores;
    defaultSortType = localUserSettings.defaultSortType ?? SortType.active;
    defaultListingType =
        localUserSettings.defaultListingType ?? PostListingType.all;
  }

  /// Fetches [LocalUserSettings] and imports them with [.copyLemmyUserSettings]
  @action
  Future<void> importLemmyUserSettings(Jwt token) async {
    final site = await lemmyImportState.runLemmy(
      token.payload.iss,
      GetSite(auth: token.raw),
    );

    if (site != null) {
      copyLemmyUserSettings(site.myUser!.localUserView.localUser);
    }
  }
}

SortType _sortTypeFromJson(String? json) =>
    json != null ? SortType.fromJson(json) : SortType.hot;
CommentSortType _commentSortTypeFromJson(String? json) =>
    json != null ? CommentSortType.fromJson(json) : CommentSortType.hot;
PostListingType _postListingTypeFromJson(String? json) =>
    json != null ? PostListingType.fromJson(json) : PostListingType.all;
