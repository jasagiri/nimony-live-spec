# nimony-live-spec: デモ

[English](README.md) | 日本語

動いている [nimony](https://github.com/nim-lang/nimony) のプログラムを、feature ファイルに書いたとおりに動く版にだけ差し替える。

**nimony-live-spec はプロプライエタリで、このリポジトリには入っていない。** ここにあるのは動画のデモで、何を動かしたかを読めるように置いてある。デモは MIT License。道具が無いと動かせない。

## デモ

1 つの枠を、2 人のうちの 1 人に売る。ファイルは [examples/booking](examples/booking) にある。図と、実際に表示されたものを載せた[1 枚の解説](examples/booking/explained/README.ja.md)もある。

| ファイル | 中身 |
|---|---|
| `booking.feature` | 人が合意する内容を、ふつうの文章で書いたもの。始まりの状態、それぞれの操作で起きること、いつも成り立つこと、例が 3 つ |
| `booking.words` | その文章が、プログラムの何を指すか |
| `step1.nim` | 最初に動かすプログラム |
| `step2.nim` | 変更した版。支払い済みの人も手放せる |
| `step3.nim` | その変更をやめ、出力を 1 行足した版 |
| `session.txt` | 打ったコマンドと、その答え |

`step2.nim` でも、支払い済みの人が同時に 2 人になることは無く、3 つの例もすべて通る。それでも断られる。支払い済みの枠はそのまま残る、と feature ファイルに書いてあるため。

    booking.nim(1) Error: the program does something else than the feature file says when Ann gives up
    after: Ann holds, then Ann pays. The file says Ann has paid, in the program status[Ann] is Away

「Ann が押さえて支払った後に手放すと、プログラムは feature ファイルと違うことをする。ファイルでは Ann は支払い済み、プログラムでは `status[Ann]` が `Away`」という意味。

プログラムは元のまま動き続ける。`step3.nim` には差し替わり、枠は Ann のもののまま残る。

## 使い方

デモに出てくる範囲だけを書く。道具にできることは、ほかにもある。

**1. プログラムがしてよいことを書く。** feature ファイルは Gherkin で、文は自分の言葉で書く。何のためのシナリオかは、タグで示す。

| タグ | シナリオが言うこと |
|---|---|
| `@start` | 始まりの状態 |
| `@act` | 1 つの操作で起きること。`Given` にどんなときか、`Then` に何が変わるかを書く。変わらなければ `nothing changes` |
| `@always` | どの状態でも成り立つこと |
| 無し | 例 |

    @act
    Scenario: Pay
      Given somebody is holding
      When that user pays
      Then that user has paid

**2. 文がプログラムの何を指すかを書く。** 隣の `booking.words` に書く。

    {who} has paid      => {who} has status Paid
    {who} pays          => {who} does pay

文は日本語でも書ける。そのときは feature ファイルを `# language: ja` で始め、Gherkin の日本語のキーワードを使う。

    @act
    シナリオ: 支払い
      前提 ある人は仮押さえ中
      もし その人が支払う
      ならば その人は支払い済み

`booking.words` にはこう書く。

    {who}は支払い済み    => {who} has status Paid
    {who}が支払う        => {who} does pay

道具の答えは、まだ一部が英語で、その中に自分の書いた文が入る。ここにあるデモは英語版だけ。

**3. プログラムを書く。** `booking_rules.nim` を `include` し、操作ごとに proc を 1 つ置く。例を動かせるように、操作を引数で受け取る (`booking Ann hold Bob pay`)。`step1.nim` を参照。

**4. 動かし、変更し、差し替える。**

    live-spec run booking.feature booking.nim
    live-spec reload booking.feature booking.nim

`run` は、プログラムを確かめてから動かす。変更した後の `reload` は、古い版を動かしたまま新しい版を確かめる。終了コード 0 なら、新しい版が古い版の状態を引き継いで動いている。1 なら断られていて、理由が表示され、プログラムは元のまま動き続ける。

確かめるのは状態機械についてだけで、プログラムのほかの部分は見ない。また、feature ファイルが望みどおりの内容かどうかは、どんな道具にも分からない。人が読む必要がある。

## 何の上に作ったか

- 差し替えは、[nimony#3651](https://github.com/nim-lang/nimony/pull/3651) の `nifexec reload` が行う。#3651 のほうは、この道具を必要としない。
- 状態機械は、nimony のプラグイン [nimony-statemodel](https://github.com/jasagiri/nimony-statemodel) (MIT) が確かめる。プログラムは、隣に置いたディレクトリ `nimony-statemodel` からこれを `import` する。
- プログラムが `include` する `booking_rules.nim` は、nimony-live-spec が feature ファイルから書き出す。

## 商用利用

デモは MIT License なので、商用にも使える。nimony-live-spec そのものはプロプライエタリで、公開していない。商用ライセンスを検討しているが、まだ何も提供していない。価格も時期も決まっていない。

資金の提供を受け付けたい。助成は歓迎する。共同開発は、権利の取り決めに多くの時間を割けないので、受けられる場合は少ない。受託開発はしていない。

使いたい方、資金面で協力できる方は、動かしたまま変えたいのはどんなプログラムか、それが絶対にしてはいけないことは何かを、このリポジトリの issue で知らせてほしい。issue は公開なので、秘密の内容は書かないこと。
