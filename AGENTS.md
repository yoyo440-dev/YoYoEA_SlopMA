# Repository Guidelines (YoYoEA_SlopMA)

## CODEX
- 会話は日本語でお願いします。
- 現時点では専用メモはありませんが、重要なアクションは YoYoEA_Multi_Entry/Memo/memo.txt に併記し、将来的に本リポにも `Memo/` を作成予定です。

## プロジェクト構成
- EA 本体: `MQL4/Experts/YoYoEA_SlopMA.mq4`
- 比較用: `MQL4/Experts/YoYoEA_SlopMA_basic.mq4`
- その他の付帯ファイルは最小限に保ち、テスト用プリセットやログが必要になったら `presets/`, `docs/` ディレクトリを追加してください。

## コーディング規約
- 3 スペースインデント、CamelCase 関数、`Inp*`/`g_*`/`k*` 接頭辞は YoYoEA_Multi_Entry に準拠。
- セクション区切りは `//+------------------------------------------------------------------+` を利用。

## ビルド/テスト
- MetaEditor で個別にコンパイル、または `metaeditor.exe /portable /compile` を直接実行。
- Strategy Tester でパラメータを検証し、挙動や課題を `README` または YoYoEA_Multi_Entry の Memo に残してください。

## コミット
- 実験ログが多岐に渡るため、コミット件名には対象ファイルと目的を明示（例: `basic: adjust slope filter threshold`）。
- 不要になった仮コードは削除し、将来参照したい場合は `archive/` ディレクトリを作成して保管。
