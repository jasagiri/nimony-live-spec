# Video 22: a program may only do what its feature file says

Video 22 in [the comment on nimony#3651](https://github.com/nim-lang/nimony/pull/3651#issuecomment-8109041263).

[Explained on one page](explained/README.md), with a figure and what was printed in the demo ([Japanese](explained/README.ja.md)); `explained/dist/` has it as HTML.

| File | In the video |
|---|---|
| `booking.feature` | What a person agrees to, in plain sentences |
| `booking.words` | What these sentences mean to the program |
| `step1.nim` | The program as it is started: the slot is sold to Ann |
| `step2.nim` | Somebody who has paid can give up, too: refused, as the feature file says that a paid slot stays |
| `step3.nim` | Without that change: takes over |
| `session.txt` | The commands and their answers |

It cannot be run without nimony-live-spec, which is proprietary: see [the README](../../README.md).
