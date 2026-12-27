# Can a version be refused because it does something nobody asked for?

> Written for: someone who can read Nim and has seen the video, or only its title, but has not read the code of the live reload (assumed, not asked). Left out: how a reload works inside, which is in `doc/live_reload.md` of the pull request. Time: 3 minutes.

[日本語](README.ja.md) · [Video 22](https://github.com/nim-lang/nimony/pull/3651#issuecomment-8109041263) · [Source](https://github.com/jasagiri/nimony-live-spec/tree/main/examples/booking)

**Yes. The program is compared with a feature file in plain sentences, in every state. A difference is refused, even if everything that must always hold still holds.**

## On one page

![The steps from top to bottom, beside two lanes that never break: the code in use and the data](figures/story.en.svg)

The left lane is the code: the number is the step whose code new calls reach. The right lane is the data. Both belong to one process, which runs from top to bottom.

| What changes | What stays | Why it can stay |
|---|---|---|
| Only what `serve` prints. The change to `expire` in step 2 is refused | The slot, sold to Ann | The feature file says what each act does and that everything else changes nothing. So there is an answer for every case |

## Step by step

### 1. The slot is sold to Ann

<!-- source: ../session.txt -->
```
$ live-spec run booking.feature booking.nim
> one: Ann Paid, Bob Away
```

### 2. Who has paid can give up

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

What was changed:

<!-- output: diff2 -->
```diff
<   if b.status[u] == Held:
>   if b.status[u] != Away:
```

### 3. Without that change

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

What was changed:

<!-- output: diff3 -->
```diff
<   if b.status[u] != Away:
>   if b.status[u] == Held:
...
<   echo "one: Ann ", $booking.status[Ann], ", Bob ", $booking.status[Bob]
>   echo "three: Ann ", $booking.status[Ann], ", Bob ", $booking.status[Bob]
>   echo "the slot is free: ", booking.slotFree
```

## Why it goes on

In 19 the rules are in the program. Here a person writes them in `booking.feature`, and `booking.words` says what the sentences mean to the program. In step 2 there is still never more than one user who has paid, and all three examples pass. But the file says `Only a hold can end, a paid slot stays`. The answer names the steps: Ann holds, Ann pays, Ann gives up.

## Where it ends

- The feature file itself can be wrong. The tool shows what it says, for instance how many cases a sentence decides.
- nimony-live-spec, which does the check, is proprietary, so you can read this demo but not run it. The files here are under the MIT license.
- This page quotes `session.txt`, not a recording with times.

Numbers such as 05 or 16 are other examples: [01 to 14](https://github.com/jasagiri/nimony/tree/live-examples/examples/live), [15 to 22](https://github.com/nim-lang/nimony/pull/3651#issuecomment-8109041263).

## Check yourself

1. The three examples pass with step 2. Why is it refused?
<details><summary>Answer</summary>None of them lets somebody give up after paying. The comparison goes through every state, not only through the examples.</details>

2. You want people to be able to give a paid slot back. What do you change?
<details><summary>Answer</summary>The feature file first, then the program. The file is what a person has agreed to.</details>

3. Would the check of 19 have refused step 2?
<details><summary>Answer</summary>No. There is never more than one user who has paid, and that is the only rule there.</details>

## Run it

It cannot be run without nimony-live-spec, which is proprietary. The files are there to be read: [examples/booking](https://github.com/jasagiri/nimony-live-spec/tree/main/examples/booking).
