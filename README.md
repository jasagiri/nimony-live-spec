# nimony-live-spec: a demo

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

`step2.nim` still sells the slot at most once, and all three examples pass. It is refused, because
the feature file says that a paid slot stays:

    booking.nim(1) Error: the program does something else than the feature file says when Ann gives up
    after: Ann holds, then Ann pays. The file says Ann has paid, in the program status[Ann] is Away

The program runs on as it was. `step3.nim` takes over, and Ann still has the slot.

## What it is built on

- The reload is `nifexec reload` of [nimony#3651](https://github.com/nim-lang/nimony/pull/3651), which
  does not need this tool.
- The state machine is checked by [nimony-statemodel](https://github.com/jasagiri/nimony-statemodel)
  (MIT), a nimony plugin. The programs import it from a directory `nimony-statemodel` beside them.
- `booking_rules.nim`, which the programs include, is written by nimony-live-spec from the feature file.
