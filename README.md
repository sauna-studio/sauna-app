# sauna-app

利用者向けの SwiftUI アプリです。iPhone と iPad の iOS / iPadOS 27.2 以上を対象にしています。Xcode で [App/SaunaStudio.xcodeproj](App/SaunaStudio.xcodeproj) を開き、共有 scheme `SaunaStudio` と Simulator を選んで実行してください。

## ご利用ガイド

4つのプランの料金単位と、日帰り・宿泊時の予約の組み合わせをオフラインで確認できます。狭い画面では一覧から詳細に進み、広い画面では一覧と詳細を並べます。システムの外観に応じて Vintage と Pumpkin を切り替えます。[ADR 0004](https://github.com/sauna-studio/sauna-docs/blob/main/docs/adr/0004-design-and-platforms.md) の基本色を使い、文字には背景に合わせた別の色を用意しています。川辺の風景は SwiftUI で描いています。

`SaunaAppleSession` をローカルパッケージとして参照しています。ガイドはセッションの復元、外部通信、価格の計算、在庫の取得を行いません。業務データの正本は Sauna API / PostgreSQL です。Passkey と Associated Domains は [#2](https://github.com/sauna-studio/sauna-app/issues/2)、予約・決済・チャットは [#3](https://github.com/sauna-studio/sauna-app/issues/3) で扱います。

## Session contract

セッショントークンはiOSの`WhenUnlockedThisDeviceOnly` Keychainへ保存し、環境・customer/staff・アプリnamespaceで分離します。CSRFはメモリだけに保持します。復元したトークンは未検証であり、ユーザー情報・施設権限を生成しません。API再照合前に認証済みと表示してはいけません。

[保存契約](docs/session-contract.md)と[固定APIクライアント・生成手順](docs/native-session-client.md)を参照してください。SwiftPMのmacOS 27.0対応はKeychainを含まないホスト検証用であり、macOS製品を提供するものではありません。

## Verification

CI は Xcode 27.2 と iOS 27.2 の専用 Simulator で検証します。ローカルでは Xcode 27.2 以上、Swift 6.4 と互換性のあるインストール済みの iOS 27.2 以上の runtime を使ってください。

```sh
python3 scripts/test_simulator_selection.py
python3 scripts/validate_swift_policy.py
python3 scripts/validate_openapi.py --verify-upstream
swift package --force-resolved-versions --allow-writing-to-package-directory generate-code-from-openapi --target SaunaAppleSession
git diff --exit-code -- Sources/SaunaAppleSession/GeneratedSources
test -z "$(git ls-files --others --exclude-standard -- Sources/SaunaAppleSession/GeneratedSources)"
swift build --force-resolved-versions
swift test --force-resolved-versions
python3 scripts/test_simulator.py --suite both
```

iOS 27.3 が入っている環境では、最後のコマンドの代わりに次の2つを順に実行します。同じ DerivedData を使うため、同時には実行しません。

```sh
python3 scripts/test_simulator.py --runtime 27.3 --family iPhone --suite both
python3 scripts/test_simulator.py --runtime 27.3 --family iPad --suite app
```

`--suite session`（既定）は Keychain 契約、`--suite app` はアプリの単体試験と画面遷移、`--suite both` は同じ専用端末で両方を検証します。ホスト試験は fake persistence だけを使います。Simulator スクリプトは一時端末を作成し、検証後にその端末だけを削除します。証明書、秘密鍵、Team を使わない ad-hoc 署名です。端末が見つからない場合は失敗とし、通常の試験では runtime をダウンロードしません。

`SaunaStudioApp.swift` には明暗のプレビューがあります。両端末で各ガイドを開き、戻る操作、文字の拡大、画面幅を変えた際の選択状態を確認してください。

[AGENTS.md](AGENTS.md)と[CONTRIBUTING.md](CONTRIBUTING.md)に従い、独立Review / Security ReviewとGitHub Codexレビューを満たしてからマージします。

## Apple dependency / compiler foundation

指定libraryの事前catalogと自前Swift6 compiler policyを追加しています。[依存・利用範囲・検証手順](docs/dependency-catalog.md)を参照してください。catalogの解決とruntime利用を区別し、未実装の画面・認証機能を完成扱いにしません。
