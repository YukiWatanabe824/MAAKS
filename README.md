# MAAKS
![logo](https://github.com/YukiWatanabe824/MAAKS/assets/69577164/57a50068-5c89-406d-bca2-fc52f633329c)

## 概要
MAAKS(マークス)は、サイクリング中の事故を減らための道路上の自転車事故やトラブルを共有するサービスです。

ユーザーは 地図上で他のユーザーが投稿した事故の情報やレポートを確認することができ、サイクリングルート設定時・走行時の危険予測が可能です。

属コミュニティ化していた「危ないスポットの情報」をコミュニティの枠を超えて確認できるようになることで、より安全で楽しいライドに役立ちます。

## URL
```
https://maaks.jp/
```

## 使い方
### 1. スポットを閲覧する
<img width="70%" alt="readme_show_spot" src="https://github.com/YukiWatanabe824/MAAKS/assets/69577164/8aaff52f-ae60-4b44-a9fc-66eba489ae42">

### 2. ログインする(Googleアカウントでログイン可能)
<img width="70%" alt="readme_login" src="https://github.com/YukiWatanabe824/MAAKS/assets/69577164/d3237146-e471-4a8f-a7f7-b77a7914c77a">

### 3. スポットを登録する
<img width="70%" alt="readme_create_spot" src="https://github.com/YukiWatanabe824/MAAKS/assets/69577164/3f7d60b0-0a54-47ef-bc4e-b45988721b68">

## 開発環境
- Ruby 3.3.0
- Ruby on Rails 7.1.3
- Hotwire
- Node.js 18.12.1
- yarn 1.22.19

## 開発環境立ち上げ
```
$ git clone https://github.com/YukiWatanabe824/MAAKS.git
$ cd maaks
$ node .yarn/releases/yarn-1.22.19.cjs install --frozen-lockfile
$ bin/setup

$ bin/dev
```

## credentials.yml.enc

| credential | 説明 |
|---|---|
| google.client_id | GoogleクライアントID |
| google.client_secret | Googleクライアント シークレット |
| mapbox.access_token | MapBoxアクセストークン |
| mapbox.style | MapBoxスタイル情報 |

## Lint/Test
### Lint
```
$ rubocop
$ yarn run lint:eslint
$ yarn run lint:prettier
```

### Test
```
$ bundle exec rspec
```

## 運用再開に向けた確認

- CIはpush・main向けPR・手動実行でLintとRSpecを実行します。
- 運用再開の準備中はGitHub Actionsからの自動デプロイを無効にしています。
- `test/`には移行前のMinitestが残っていますが、現在のCIの検証対象は`spec/`です。
- ローカル実行にはPostgreSQL、libvips、ブラウザテスト用のChromeが必要です。
- JavaScript依存のインストールは `node .yarn/releases/yarn-1.22.19.cjs install --frozen-lockfile` を使えます。
- master.keyなしでも起動できます。Googleログイン・地図機能には、下記の環境変数または復号可能なcredentialsが必要です。鍵・秘密情報をGitに追加しないでください。
- 地図表示・投稿の確認には有効なMapbox設定も必要です。

### 2026-11-28 初回確認結果（鍵なし対応前）

- 最終コミットは2024-07-14の `cefe9db`。直前はRSpec移行とCIのブラウザテスト調整。
- Ruby 3.3.0 / Bundler 2.4.10で `bundle install` 成功。
- `html2slim` の依存 `hpricot` がネイティブ拡張のコンパイルに失敗したため、アプリ内に参照のない開発用変換ツールをGemfileから削除。
- Apple Silicon用のプラットフォームをlockfileに追加。その他のgemのバージョンは維持。
- RuboCop（43ファイル）、ESLint、Prettierは成功。JavaScriptの今回の実行環境はNode 24.3.0で、CI指定の18.12.1では未確認。
- Rails runnerは `config/initializers/devise.rb:275` のGoogle設定参照で `NoMethodError`。この作業環境にはmaster.key / RAILS_MASTER_KEYがない。
- RSpecは同じ初期化エラーからロードに失敗し、0 examples・8 errors。テスト本体の合否は未判定。
- GitHub上のCI・デプロイは未実行。変更はローカルのみ。

このPCではPostgreSQL 14とlibvipsを導入し、PostgreSQLの127.0.0.1:55432での起動を確認しました。検証後は停止しています。
次の手順でDB準備と検証を実行できます。

```sh
/opt/homebrew/opt/postgresql@14/bin/pg_ctl -D /opt/homebrew/var/postgresql@14 -l /opt/homebrew/var/postgresql@14/server.log -o '-h 127.0.0.1 -p 55432' start
DATABASE_URL=postgres://127.0.0.1:55432/MAAKS_development bin/rails db:prepare
RAILS_ENV=test DATABASE_URL=postgres://127.0.0.1:55432/MAAKS_test bin/rails db:prepare
RAILS_ENV=test DATABASE_URL=postgres://127.0.0.1:55432/MAAKS_test bin/rails assets:precompile
DATABASE_URL=postgres://127.0.0.1:55432/MAAKS_test bundle exec rspec
DATABASE_URL=postgres://127.0.0.1:55432/MAAKS_development bin/dev
```

地図・実際のGoogleログインの検証には外部サービスの再設定が必要です。既存バージョンでの再現を先に行っており、運用再開前のランタイム・依存ライブラリの更新確認は別途必要です。

### 鍵を紛失した環境での設定

既存の `config/credentials.yml.enc` は保存しています。新しい鍵で既存の暗号化設定を復号することはできません。Google・Mapboxの管理画面で開発用設定を用意し、起動するシェルに以下の環境変数を設定してください。アプリは `.env` を自動読込しません。

| 環境変数 | 用途 |
|---|---|
| `GOOGLE_CLIENT_ID` | Google OAuthクライアントID |
| `GOOGLE_CLIENT_SECRET` | Google OAuthクライアントシークレット |
| `MAPBOX_ACCESS_TOKEN` | ブラウザ公開用Mapboxアクセストークン |
| `MAPBOX_STYLE` | MapboxスタイルURL |

環境変数を優先し、未設定の場合は既存credentialsを参照します。設定なしでもトップページは開けますが、地図は未設定メッセージになり、実際のGoogleログイン・住所検索は利用できません。認証を迂回する開発用ログインは追加していません。

基本のモデル・リクエストテストは外部サービス設定なしで実行できます。

```sh
DATABASE_URL=postgres://127.0.0.1:55432/MAAKS_test bundle exec rspec spec/models spec/requests
```

地図を操作する既存のsystem specはMapboxと外部配信のJavaScriptに依存するため、外部設定なしでの全件成功はまだできません。

### 鍵なし対応後の検証結果

- 開発・テストDB準備とテスト用アセット生成に成功。
- Rails runner起動成功。開発サーバーの `GET /` はHTTP 200（地図未設定メッセージあり）。確認用サーバーは終了済み。
- モデル・リクエストテスト：9 examples, 0 failures。トップページがMapbox設定なしで表示できる回帰テストを追加。
- 全RSpec：58 examples, 49 failures。system specで地図要素不足とSeleniumの `invalid argument: * is not a valid URL`（後処理）などを確認。ブラウザ互換性・外部サービス依存の整理は未完了。全件成功とは扱わない。
- RuboCop（44ファイル）・ESLint・Prettier成功。
- CIから復号鍵への依存を除去。ただしsystem specの課題が残るため、現状のCIの全件成功は未達。
- 今回の検証用PostgreSQLは停止済み。再実行時は上記の起動コマンドを実行。
