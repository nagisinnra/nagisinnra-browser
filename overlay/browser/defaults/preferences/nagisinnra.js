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
pref("browser.tabs.firefox-view", false);
pref("browser.tabs.tabmanager.enabled", false);

// ══ 2. 新規タブを即時表示 ═════════════════════════════
// 重い about:newtab を使わず、空白ページ (about:blank) を userContent.css で装飾する。
// アドレスバーには自動でフォーカスが入る。
pref("browser.newtabpage.enabled", false);
pref("browser.newtabpage.activity-stream.feeds.topsites", false);
pref("browser.newtabpage.activity-stream.feeds.section.topstories", false);
pref("browser.newtabpage.activity-stream.feeds.section.highlights", false);
pref("browser.newtabpage.activity-stream.feeds.asrouterfeed", false);
pref("browser.newtabpage.activity-stream.showSponsored", false);
pref("browser.newtabpage.activity-stream.showSponsoredTopSites", false);
pref("browser.newtabpage.activity-stream.feeds.telemetry", false);
pref("browser.newtabpage.activity-stream.telemetry", false);
pref("dom.ipc.processPrelaunch.enabled", true);                   // 空のプロセスを先に用意 (新規タブ/ページ遷移が速い)

// ══ 3. メモリを抑える ═════════════════════════════════
pref("dom.ipc.processCount", 4);                                  // 既定 8
pref("fission.webContentIsolationStrategy", 2);                   // 重要サイトだけ分離 (0=分離なし 1=全分離[既定] 2=重要サイトのみ)
pref("browser.tabs.unloadOnLowMemory", true);
pref("browser.tabs.min_inactive_duration_before_unload", 600000); // 10分
pref("browser.sessionhistory.max_total_viewers", 3);              // 戻る/進むキャッシュ(bfcache)
pref("browser.cache.memory.capacity", 65536);                     // KB
pref("browser.cache.disk.capacity", 102400);                      // KB
pref("browser.sessionstore.interval", 60000);
pref("browser.pagethumbnails.capturing_disabled", true);

// ══ 4. タブ切替の応答性 ═══════════════════════════════
pref("browser.tabs.remote.warmup.enabled", true);                 // 切替先のタブを先に温める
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
