# nimony-live-spec: a demo

English | [日本語](README.ja.md)

A running [nimony](https://github.com/nim-lang/nimony) program is replaced only by a version that does
what its feature file says.

**nimony-live-spec is proprietary and not in this repository.** Here is the demo of the video, so that
you can read what was run. The demo is under the MIT license. It cannot be run without the tool.

## The demo

One slot is sold to one of two users. The files are in [examples/booking](examples/booking):

| | |
|---|---|
| `booking.feature` | what a person agrees to, in plain sentences: how it begins, what each act does, what always holds, and three examples |
| `booking.words` | what these sentences mean to the program |
| `step1.nim` | the program that is started |
| `step2.nim` | a change: somebody who has paid can give up, too |
| `step3.nim` | without that change, and with one more line of output |
| `session.txt` | the commands and their answers |

With `step2.nim` there is still never more than one person who has paid, and all three examples pass. It is refused, because
the feature file says that a paid slot stays:

    booking.nim(1) Error: the program does something else than the feature file says when Ann gives up
    after: Ann holds, then Ann pays. The file says Ann has paid, in the program status[Ann] is Away

The program runs on as it was. `step3.nim` takes over, and Ann still has the slot.

## How it is used

Only what the demo shows; the tool can do more.

**1. Write down what the program may do.** The feature file is Gherkin, in sentences of your own. A tag
says what a Scenario is for:

| tag | the Scenario says |
|---|---|
| `@start` | how everything begins |
| `@act` | what one act does: `Given` when, `Then` what changes, or `nothing changes` |
| `@always` | what holds in every state |
| none | an example |

    @act
    Scenario: Pay
      Given somebody is holding
      When that user pays
      Then that user has paid

**2. Say what the sentences mean to the program,** in `booking.words` beside it:

    {who} has paid      => {who} has status Paid
    {who} pays          => {who} does pay

The sentences can be Japanese, too. The feature file then begins with `# language: ja` and has the
Japanese keywords of Gherkin:

    @act
    シナリオ: 支払い
      前提 ある人は仮押さえ中
      もし その人が支払う
      ならば その人は支払い済み

and in `booking.words`:

    {who}は支払い済み    => {who} has status Paid
    {who}が支払う        => {who} does pay

What the tool answers is still partly English, with your sentences in it. The demo here is in English only.

**3. Write the program.** It includes `booking_rules.nim`, has a proc for each act, and takes acts as
arguments, so that the examples can be run: `booking Ann hold Bob pay`. See `step1.nim`.

**4. Start it, change it, replace it:**

    live-spec run booking.feature booking.nim
    live-spec reload booking.feature booking.nim

`run` checks the program and starts it. After a change, `reload` checks the new version while the old one
runs on. Exit code 0: the new version has taken over, with the state of the old one. Exit code 1: it was
refused, the reason is printed, and the program runs on as it was.

The rules are about the state machine, not about the rest of the program. And no tool can tell whether
the feature file says what you want: a person has to read it.

## What it is built on

- The reload is `nifexec reload` of [nimony#3651](https://github.com/nim-lang/nimony/pull/3651), which
  does not need this tool.
- The state machine is checked by [nimony-statemodel](https://github.com/jasagiri/nimony-statemodel)
  (MIT), a nimony plugin. The programs import it from a directory `nimony-statemodel` beside them.
- `booking_rules.nim`, which the programs include, is written by nimony-live-spec from the feature file.

## Commercial use

The demo is under the MIT license, which allows commercial use. nimony-live-spec itself is proprietary
and not published. We are considering commercial licenses for it. Nothing is on offer yet: there is no
price and no date.

We are open to funding for it. Grants are welcome. Joint development is possible in a few cases only,
because we have little time to negotiate rights. We do not do contract work.

If you would use it or help to fund it, please open an issue here and say what kind of program you want
to change while it runs, and what it must never do. Issues are public, so leave out what is confidential.
