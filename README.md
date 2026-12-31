# copier-loop-template

テンプレートを「配る」だけでなく、導入先で見つけた改善を「戻す」ところまで回す、最小の例です。
[Copier](https://copier.readthedocs.io/) と [Renovate](https://docs.renovatebot.com/) で配り、開発エージェントと AI のゲートで戻します。

発表用に作ったもので、アプリも決まりも架空です。

```mermaid
flowchart LR
  A[導入先<br>app-a] -- 改善に気づく --> I[Issue]
  I -- 層を決める --> P[PR]
  P -- AI のゲート --> M[人がマージ]
  M -- 自動でタグ --> R[リリース]
  R -- Renovate --> B[導入先<br>app-b]
  R -- Renovate --> A
```

| リポジトリ | 役割 |
| --- | --- |
| copier-loop-template | テンプレート（ここ） |
| [copier-loop-app-a](https://github.com/fair917/copier-loop-app-a) | 導入先。注文の金額を計算する架空のアプリ |
| [copier-loop-app-b](https://github.com/fair917/copier-loop-app-b) | 導入先。在庫の評価額を計算する架空のアプリ |

## 配る

| やること | 場所 |
| --- | --- |
| 質問とモジュールの選択 | [copier.yml](copier.yml) |
| 配るファイル | [template/](template/) |
| マージされたらタグを付けてリリースする | [release.yml](.github/workflows/release.yml) |
| 新しいタグを見つけて、導入先に PR を作る | [renovate-app.yml](.github/workflows/renovate-app.yml) |

## 戻す

| やること | 場所 |
| --- | --- |
| 何を、どの層に戻すかの決まり | [docs/update-rules.md](docs/update-rules.md) |
| Issue の層を判定する。迷えば人に聞く | [scripts/triage.sh](scripts/triage.sh) |
| PR がある Issue に「PR対応中」を付ける | [issue-status.yml](.github/workflows/issue-status.yml) |
| PR をコンセプトに照らして、通すか止めるか決める | [scripts/ai-gate.sh](scripts/ai-gate.sh)、[docs/concepts/](docs/concepts/) |
| 前のバージョンから更新できるか確かめる | [scripts/test-template.sh](scripts/test-template.sh) |

## 試す

```sh
uvx copier copy https://github.com/fair917/copier-loop-template.git my-app
```

Copier の短縮形（`gh:fair917/copier-loop-template`）は使わないでください。回答ファイルにそのまま記録され、Renovate が更新を見つけられなくなります。

GitHub に置いたら、`scripts/setup-repo.sh <owner/repo>` で自動マージと必須チェックを設定します。

## この例の割り切り

秘密の値（トークンや API キー）を置かずに動くようにしたので、次の点は手作業が残ります。
実運用では、GitHub App のトークンを使うとまとめて解消できます。

| 手作業が残る点 | 理由 |
| --- | --- |
| 配布の PR の CI を、人が承認する | `GITHUB_TOKEN` で作った PR の CI は、承認されるまで動かない |
| `.github/workflows/` の更新は、手元で `copier update` する | `GITHUB_TOKEN` では、このフォルダを変更できない。拒否されても Renovate の実行は成功扱いになる |
| Renovate を手で起動する | 定期実行はコメントにしてある |
| AI のゲートを手元で実行する | GitHub 上で動かすには API キーが要る |
