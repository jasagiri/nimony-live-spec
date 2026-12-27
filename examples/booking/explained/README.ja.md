# 誰も頼んでいないことをする版を、断れるか

> 想定読者: Nim を読めて、動画か題名だけを見た人。live reload のコードは読んでいない (聞いて確かめたのではなく、そう想定した)。省いたもの: 差し替えの内部のしくみ (PR の `doc/live_reload.md` にある)。目安: 3 分。

[English](README.md) · [動画 22](https://github.com/nim-lang/nimony/pull/3651#issuecomment-8109041263) · [ソース](https://github.com/jasagiri/nimony-live-spec/tree/main/examples/booking)

**断れる。ふつうの文で書いた仕様のファイルと、すべての状態で比べる。いつも成り立つべきことが守られていても、違いがあれば断る。**

## 一枚で

![上から下へ順に並べた手順と、途切れない 2 本の帯 (使っているコードと、データ)](figures/story.ja.svg)

左の帯はコードで、数字は「これから呼ぶと、どの段のコードに届くか」。右の帯はデータ。どちらも、上から下まで動き続ける 1 つのプロセスのもの。

| 変わるもの | 残るもの | なぜ残せるか |
|---|---|---|
| `serve` の表示だけ。step 2 の `expire` の変更は断られた | Ann に売れた枠 | 仕様のファイルは、それぞれの行いで何が変わり、ほかは何も変わらない、と書いてある。だから、どの場合にも答えがある |

## 順に見る

### 1. 枠は Ann に売れた

<!-- source: ../session.txt -->
```
$ live-spec run booking.feature booking.nim
> one: Ann Paid, Bob Away
```

### 2. 払った人も手放せる

<!-- source: ../session.txt -->
```
$ live-spec reload booking.feature booking.nim
'Nobody holds what is gone' answers 8 cases that no other rule speaks of
'Only a hold can end, a paid slot stays' answers 8 cases that no other rule speaks of
'Nobody pays without a hold' answers 8 cases that no other rule speaks of
theSlotIsSoldOnce: holds in 5 of 5 states
aFreeSlotHasNoHolder: holds in 1 of 5 states
3 examples pass
booking.nim(1) Error: the program does something else than the feature file says when Ann gives up after: Ann holds, then Ann pays. The file says Ann has paid, in the program status[Ann] is Away
exit code 1
> one: Ann Paid, Bob Away
```

変えたところ:

<!-- output: diff2 -->
```diff
<   if b.status[u] == Held:
>   if b.status[u] != Away:
```

### 3. その変更を外す

<!-- source: ../session.txt -->
```
$ live-spec reload booking.feature booking.nim
'Nobody holds what is gone' answers 8 cases that no other rule speaks of
'Only a hold can end, a paid slot stays' answers 8 cases that no other rule speaks of
'Nobody pays without a hold' answers 8 cases that no other rule speaks of
theSlotIsSoldOnce: holds in 5 of 5 states
aFreeSlotHasNoHolder: holds in 1 of 5 states
3 examples pass
30 cases are the same in the program and the feature file
exit code 0
> three: Ann Paid, Bob Away
> the slot is free: false
```

変えたところ:

<!-- output: diff3 -->
```diff
<   if b.status[u] != Away:
>   if b.status[u] == Held:
...
<   echo "one: Ann ", $booking.status[Ann], ", Bob ", $booking.status[Bob]
>   echo "three: Ann ", $booking.status[Ann], ", Bob ", $booking.status[Bob]
>   echo "the slot is free: ", booking.slotFree
```

## なぜ続けられるか

19 では、規則はプログラムの中にある。ここでは人が `booking.feature` に書き、その文がプログラムの何を指すかを `booking.words` に書く。step 2 でも、払った状態の人が同時に 2 人になることはなく、例も 3 つとも通る。しかしファイルには `Only a hold can end, a paid slot stays` (終わるのは仮押さえだけで、払った枠は残る) とある。返事には手順が出る。Ann が押さえ、払い、手放す。

## どこまでできるか

- 仕様のファイル自体がまちがっていることはある。道具は、1 つの文が何通りの場合を決めているかなどを示すところまで。
- 検査をする nimony-live-spec は非公開の製品なので、この例は読めるが、動かすことはできない。ここにあるファイルは MIT ライセンス。
- このページが引用しているのは `session.txt` で、時刻つきの収録ではない。

05 や 16 のような番号は、ほかの例を指す: [01〜14](https://github.com/jasagiri/nimony/tree/live-examples/examples/live)、[15〜22](https://github.com/nim-lang/nimony/pull/3651#issuecomment-8109041263)。

## 理解度チェック

1. step 2 でも例は 3 つとも通る。なぜ断られるのか。
<details><summary>答え</summary>払ったあとに手放す例が無いだけ。比べるのは例だけでなく、すべての状態。</details>

2. 払った枠を返せるようにしたいときは、何を変えるか。
<details><summary>答え</summary>先に仕様のファイル、次にプログラム。人が合意したのはファイルのほうだから。</details>

3. 19 の検査なら、step 2 を断ったか。
<details><summary>答え</summary>断らない。払った状態の人は同時に 1 人まで、という規則は守られているから。</details>

## 動かしてみる

非公開の nimony-live-spec が無いと動かない。ファイルは読むために置いてある: [examples/booking](https://github.com/jasagiri/nimony-live-spec/tree/main/examples/booking)。
