# YoYoEA_SlopMA
YoYoEA_SlopMA はスロープ系インジケータを用いた実験的な MT4 エキスパートアドバイザーです。複数バリエーション（`YoYoEA_SlopMA.mq4`, `YoYoEA_SlopMA_basic.mq4`）を使い分け、検証用に保守します。

## ディレクトリ構成
- `MQL4/Experts/YoYoEA_SlopMA.mq4` : 拡張版ロジック
- `MQL4/Experts/YoYoEA_SlopMA_basic.mq4` : 最小構成の比較用ロジック
- `AGENTS.md` : 作業ルール
- `README.md` : 本ファイル

## ビルド手順
1. MetaEditor で各 MQ4 を開き、`Ctrl+F7` でコンパイル。
2. もしくは `metaeditor.exe /portable /compile:"<path>\YoYoEA_SlopMA*.mq4" /log:"<log>"` を直接実行。
3. 生成された EX4 を MT4 の `MQL4/Experts` へ配置し、Strategy Tester で挙動確認してください。

## テストメモ
- テスター設定（スプレッド/期間/モデル）が異なる場合は `README` か `AGENTS` に追記してください。
- 実験結果や気付きは将来的に `Memo/` を追加し整理する予定です。
