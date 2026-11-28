// Nagisinnra Browser — 既定値 (about:config で上書き可能)
// ※ 一部のキーは Firefox のバージョンによって無効 (存在しない場合は無視されます)

// ══ 1. 起動を速く ═════════════════════════════════════
pref("browser.startup.homepage", "about:blank");
pref("browser.startup.page", 3);                                  // 前回のタブを復元…
pref("browser.sessionstore.restore_on_demand", true);             // …ただしクリックされるまで読み込まない
pref("browser.sessionstore.restore_pinned_tabs_on_demand", true);
pref("browser.shell.checkDefaultBrowser", false);
pref("browser.aboutwelcome.enabled", false);
pref("browser.messaging-system.whatsNewPanel.enabled", false);
pref("browser.vpn_promo.enabled", false);
pref("browser.region.update.enabled", false);                     // 起動時のリージョン問い合わせを止める
pref("browser.tabs.firefox-view", false);                          // Firefox View (ロゴ付き) は使わない → 履歴は下の「履歴」節
pref("browser.tabs.tabmanager.enabled", false);

// ══ 2. 新規タブ = Google ══════════════════════════════
// 新規タブの URL は autoconfig (nagisinnra.cfg) で https://www.google.com/ に固定。
// about:newtab (Activity Stream) は使わないので、その各機能は全部オフ。
pref("browser.newtabpage.enabled", true);                            // 実体は nagisinnra.cfg で Google に差し替え (中身の about:newtab は読み込まれない)
pref("browser.newtabpage.activity-stream.feeds.topsites", false);
pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
pref("browser.newtabpage.activity-stream.feeds.section.highlights", false);
pref("browser.newtabpage.activity-stream.feeds.asrouterfeed", false);
pref("browser.newtabpage.activity-stream.showSponsored", false);
pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
pref("browser.newtabpage.activity-stream.telemetry", false);
pref("dom.ipc.processPrelaunch.enabled", false);                  // 空のプロセスを先に用意 (新規タブ/ページ遷移が速い)

// ══ 3. メモリを抑える ═════════════════════════════════
pref("dom.ipc.processCount", 2);                                  // 既定 8 (超軽量: 2)
pref("fission.webContentIsolationStrategy", 0);                   // サイト分離なし (0=なし 1=全分離[既定] 2=重要サイトのみ) ※最も省メモリ
pref("browser.tabs.unloadOnLowMemory", true);
pref("browser.tabs.min_inactive_duration_before_unload", 300000); // 5分
pref("browser.sessionhistory.max_total_viewers", 1);              // 戻る/進むキャッシュ(bfcache)
pref("browser.cache.memory.capacity", 32768);                     // KB
pref("browser.cache.disk.capacity", 102400);                      // KB
pref("browser.sessionstore.interval", 120000);
pref("browser.pagethumbnails.capturing_disabled", true);

// ══ 4. タブ切替の応答性 ═══════════════════════════════
pref("browser.tabs.remote.warmup.enabled", false);                // 切替先のタブを先に温める
pref("browser.tabs.remote.warmup.maxTabs", 3);
pref("browser.tabs.hoverPreview.enabled", false);                 // ホバー時のプレビュー生成を止める
pref("toolkit.cosmeticAnimations.enabled", false);                // 装飾アニメーションを省く
pref("browser.uidensity", 1);
pref("browser.tabs.inTitlebar", 1);
pref("browser.tabs.closeWindowWithLastTab", true);
pref("toolkit.legacyUserProfileCustomizations.stylesheets", true); // userChrome.css を有効化
pref("browser.toolbars.bookmarks.visibility", "never");

// ══ 5. 不要なバックグラウンド処理を減らす ═════════════
// 計測・実験
pref("toolkit.telemetry.enabled", false);
pref("toolkit.telemetry.unified", false);
pref("datareporting.healthreport.uploadEnabled", false);
pref("datareporting.policy.dataSubmissionEnabled", false);
pref("browser.crashReports.unsubmittedCheck.enabled", false);
pref("app.normandy.enabled", false);
pref("app.shield.optoutstudies.enabled", false);
pref("messaging-system.rsexperimentloader.enabled", false);
pref("browser.ping-centre.telemetry", false);
pref("browser.discovery.enabled", false);
pref("extensions.getAddons.showPane", false);
pref("extensions.pocket.enabled", false);
// ネットワークの先読み・常時接続
pref("network.prefetch-next", false);
pref("network.dns.disablePrefetch", true);
pref("network.predictor.enabled", false);
pref("network.http.speculative-parallel-limit", 0);
pref("browser.urlbar.speculativeConnect.enabled", false);
pref("network.captive-portal-service.enabled", false);
pref("network.connectivity-service.enabled", false);
pref("dom.push.enabled", false);                                  // Web Push の常駐接続 (通知の受信は不可)
// 入力ごとの問い合わせ・サジェスト
pref("browser.search.suggest.enabled", false);
pref("browser.urlbar.suggest.topsites", false);
pref("browser.urlbar.quicksuggest.enabled", false);
pref("browser.urlbar.suggest.quicksuggest.sponsored", false);
pref("browser.urlbar.suggest.quicksuggest.nonsponsored", false);
pref("browser.urlbar.trending.featureGate", false);
// ページ処理・自動再生・AI
pref("reader.parse-on-load.enabled", false);
pref("media.autoplay.default", 5);                                // 自動再生を全面ブロック (音声・動画)
pref("browser.ml.enable", false);
pref("browser.ml.chat.enabled", false);
pref("browser.ml.linkPreview.enabled", false);
pref("browser.tabs.groups.smart.enabled", false);

// ══ 6. 履歴を見やすく ═════════════════════════════════
// 左のサイドバーに「履歴」「ブックマーク」アイコンが並ぶ。Ctrl+H で履歴パネル、Ctrl+Shift+H で一覧ウィンドウ。
pref("sidebar.revamp", true);
pref("sidebar.verticalTabs", false);                              // true にすると縦タブ
pref("sidebar.main.tools", "history,bookmarks");
pref("sidebar.visibility", "always-show");                        // always-show / hide-sidebar / expand-on-hover
// 履歴を消さない (終了時のクリア無効)
pref("places.history.enabled", true);
pref("privacy.sanitize.sanitizeOnShutdown", false);
pref("privacy.clearOnShutdown.history", false);
pref("privacy.clearOnShutdown_v2.browsingHistoryAndDownloads", false);
// アドレスバーをクリックしただけで履歴 / 開いているタブの候補が出る
pref("browser.urlbar.suggest.history", true);
pref("browser.urlbar.suggest.openpage", true);
pref("browser.urlbar.suggest.bookmark", true);
pref("browser.urlbar.update2.emptySearchBehavior", 1);
pref("browser.urlbar.maxRichResults", 12);

// ══ 7. Firefox 色の案内を出さない ═════════════════════
pref("browser.preferences.moreFromMozilla", false);
pref("browser.shell.didSkipDefaultBrowserCheckOnFirstRun", true);
pref("browser.privatebrowsing.promoEnabled", false);
pref("browser.promo.focus.enabled", false);
pref("browser.promo.pin.enabled", false);
pref("browser.contentblocking.report.show_mobile_app", false);
pref("browser.contentblocking.report.hide_vpn_banner", true);
pref("browser.contentblocking.report.vpn.enabled", false);
pref("identity.fxaccounts.enabled", false);                       // Firefox アカウント / Sync の導線を消す

// ══ 8. 超軽量化 (見た目はそのまま) ═══════════════════
// 描画・アニメーション
pref("general.smoothScroll", false);
pref("image.mem.decode_bytes_at_a_time", 32768);
pref("image.cache.size", 2097152);                                // デコード済み画像の保持上限 (2MB 台)
pref("memory.free_dirty_pages", true);                            // 解放したメモリを OS へすぐ返す
pref("javascript.options.mem.gc_incremental_slice_ms", 5);
pref("dom.webnotifications.enabled", false);
pref("permissions.default.desktop-notification", 2);
// セッション・履歴の保持量 (履歴自体は消さない)
pref("browser.sessionstore.max_tabs_undo", 5);
pref("browser.sessionstore.max_windows_undo", 1);
pref("browser.sessionstore.max_serialize_back", 5);
pref("browser.sessionstore.max_serialize_forward", 5);
// 使わない機能を止める
pref("extensions.formautofill.addresses.enabled", false);
pref("extensions.formautofill.creditCards.enabled", false);
pref("browser.formfill.enable", false);
pref("browser.safebrowsing.downloads.remote.enabled", false);     // ダウンロードのたびの Google 問い合わせ (ローカルの危険サイトリストは有効のまま)
pref("browser.search.update", false);
pref("extensions.update.enabled", false);
pref("extensions.systemAddon.update.enabled", false);
pref("app.update.auto", false);
pref("browser.urlbar.suggest.engines", false);
pref("browser.urlbar.suggest.searches", false);
pref("browser.urlbar.suggest.recentsearches", false);
pref("browser.contextual-services.enabled", false);
pref("browser.newtabpage.activity-stream.feeds.system.topstories", false);
pref("browser.newtabpage.activity-stream.feeds.recommendationprovider", false);
pref("browser.newtabpage.activity-stream.feeds.weatherfeed", false);
pref("browser.newtabpage.activity-stream.system.showWeather", false);
pref("browser.newtabpage.activity-stream.feeds.snippets", false);
pref("browser.newtabpage.activity-stream.discoverystream.enabled", false);
pref("browser.newtabpage.activity-stream.discoverystream.endpoints", "");
pref("extensions.webcompat-reporter.enabled", false);
pref("screenshots.browser.component.enabled", false);
pref("browser.translations.enable", false);
pref("browser.translations.automaticallyPopup", false);
pref("services.sync.engine.addons", false);
pref("dom.security.https_only_mode_ever_enabled", false);
pref("devtools.onboarding.telemetry.logged", true);
pref("browser.topsites.contile.enabled", false);
pref("browser.preonboarding.enabled", false);
