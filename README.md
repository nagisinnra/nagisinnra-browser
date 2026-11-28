# Nagisinnra Browser (凪)

Firefox (Gecko) ベースの Linux / Windows 向けブラウザ。Apple 風のミニマル UI + 軽量設定。

## インストール (.deb)

```bash
./scripts/make-deb.sh            # 公式Firefoxを取得 → dist/nagisinnra-browser_0.1.0_amd64.deb
sudo apt install ./dist/nagisinnra-browser_0.1.0_amd64.deb
nagisinnra
```
- `/opt/nagisinnra` に配置、`/usr/bin/nagisinnra` を提供。メニューにも登録される
- 専用プロファイル `~/.local/share/nagisinnra/profile` で動作 (通常の Firefox とは別)
- バージョン指定: `VERSION=0.2.0 ./scripts/make-deb.sh` / ESR: `CHANNEL=firefox-esr-latest-ssl ./scripts/make-deb.sh`
- 自動更新は無効 (`DisableAppUpdate`)。更新は deb を作り直して `apt install`
- deb が不要なら `./scripts/make-dist.sh` → tar.xz + `install.sh` (ユーザー領域)

## インストール (Windows .exe)

Linux / WSL 上でビルドします (Windows 上の PowerShell 単体では動きません)。
```bash
sudo apt install curl p7zip-full nsis zip
./scripts/make-win.sh
# → dist/win/Nagisinnra-Setup-0.1.0.exe       インストーラー (ユーザー領域・管理者権限不要)
# → dist/win/Nagisinnra-win64-portable-0.1.0.zip   ポータブル版 (プロファイルも同じフォルダ)
```
- 公式 Windows 版 Firefox のインストーラーから本体を取り出し、`overlay/` を重ねて `Nagisinnra.exe` (ランチャー) を追加
- 「既定のアプリ」にも登録される。アンインストールしてもプロファイル (`%LOCALAPPDATA%\Nagisinnra\profile`) は残る
- ローカルに環境を作らず、GitHub Actions でも作れる: `.github/workflows/build.yml` (手動実行 or `v*` タグ) が .deb と .exe/.zip を成果物として出力
- 署名なしのため、初回は SmartScreen の警告が出る。回避するにはコード署名証明書が必要
- タスクバー/ウィンドウのアイコンは Firefox のまま (差し替えには改変ビルドが必要)

## 計測
```bash
./scripts/bench.sh /opt/nagisinnra /usr/bin/firefox   # 起動→描画の秒数と常駐メモリを比較
```

## 軽量化の中身 (`overlay/browser/defaults/preferences/nagisinnra.js`)

| 目的 | 施策 | トレードオフ |
|---|---|---|
| 起動 | セッション復元は「クリックされたタブだけ読む」、起動時リージョン問い合わせ・各種プロモ停止、クラッシュレポーター/更新機構を削除 | — |
| 新規タブ | `about:newtab` をやめ、装飾した `about:blank` を使用 (読み込むものが無く即時)。アドレスバーに自動フォーカス。空プロセスを先に用意 | 新規タブにサイト一覧は出ない |
| メモリ | コンテンツプロセス 8→4、サイト分離を「重要サイトのみ」(`fission.webContentIsolationStrategy=2`)、bfcache・キャッシュ上限、Auto Tab Discard で放置タブを休止 | サイト分離を弱めるため、完全分離よりセキュリティ余裕は減る |
| タブ切替 | 切替先タブの事前ウォームアップ、ホバープレビュー・装飾アニメ停止 | — |
| バックグラウンド | テレメトリ/Normandy/実験、先読み・投機接続、キャプティブポータル検出、Web Push 常駐、検索サジェスト、リーダー解析、サムネイル、AI機能を停止。自動再生ブロック | 通知(Push)は届かない、自動再生はブロック、ログイン必須の Wi-Fi 検出なし |

`about:config` で個別に戻せる。

## 構成
```
overlay/distribution/policies.json            ポリシー (uBlock Origin / Auto Tab Discard を導入)
overlay/browser/defaults/preferences/*.js     軽量化プリファレンス
overlay/browser/defaults/profile/chrome/      userChrome.css (枠) / userContent.css (新規タブ)
packaging/                                    ランチャー, アイコン, install.sh
scripts/make-dist.sh | make-deb.sh | make-win.sh | bench.sh
packaging/windows/                            NSIS (ランチャー / インストーラー)
.github/workflows/build.yml                   CI (deb + exe)
source-build/                                 ソースビルド用 (名前まで Nagisinnra にする場合 / 未検証)
```

## 注意
- userChrome.css は Firefox の内部セレクタに依存。大型アップデートで崩れたら調整
- Auto Tab Discard の拡張ID `{c2c003ee-bd69-42a2-b0e9-6f34222cb046}` は未検証。導入されない場合は `policies.json` の該当ID を確認
- `fission.*` / `browser.ml.*` など一部の設定名は Firefox のバージョンで変わることがある (無い場合は無視される)
- 内部名は "Firefox" のまま。公開配布するなら `source-build/` で改名し、自作アイコンを使うこと (Mozilla の商標)
