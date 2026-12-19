# 湯けむりステイ

温泉宿や民宿を検索・予約する Rails アプリケーションです。

## 開発環境

- mise、Ruby 4.0.10、Bundler 4.1.2
- PostgreSQL 19
- libvips（Active Storage の画像変換用）

## 初回セットアップ

リポジトリのルートで実行します。PostgreSQL を起動し、接続ユーザーにデータベースを作成する権限があることを確認してください。

```fish
mise trust
mise install
mise exec -- bundle install
mise exec -- bin/rails db:prepare
```

PostgreSQL を既定の 5432 番以外で起動している場合は、`db:prepare` の前に接続先を指定します。たとえば 5433 番を使う場合は、Git 管理外の `mise.local.toml` に以下を記載し、`mise trust mise.local.toml` を実行します。

```toml
[env]
PGPORT = "5433"
```

## 起動と確認

```fish
mise exec -- bin/dev
```

Rails と Tailwind CSS の監視が起動します。[起動確認用のページ](http://localhost:3000/up) は Rails が正常に起動していると HTTP 200 を返します。DB 接続は別途確認します。

```fish
mise exec -- bin/rails runner 'puts ActiveRecord::Base.connection.current_database'
```

開発用 DB に接続できていれば `yukemuri_stay_development` と表示されます。
