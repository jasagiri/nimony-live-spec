## One slot, two users. The rules are not written here: they come from booking.feature.
{.feature: "assumeSync".}   # one thread
import std / [syncio, cmdline, os]
import "nimony-statemodel/src/nim_statemodel/marks"

type
  Users = enum
    Ann, Bob
  Status = enum
    Away, Held, Paid
  Booking {.plugin: "nimony-statemodel/plugins/nimony/statechart".} = object
    status: array[Users, Status]
    slotFree: bool = true

include "booking_rules.nim"

proc initBooking(): Booking =
  result = Booking(status: [Away, Away], slotFree: true)

proc hold(b: var Booking; u: Users) =
  if b.slotFree and b.status[u] == Away:
    b.status[u] = Held
    b.slotFree = false

proc expire(b: var Booking; u: Users) =
  if b.status[u] == Held:
    b.status[u] = Away
    b.slotFree = true

proc pay(b: var Booking; u: Users) =
  if b.status[u] == Held: b.status[u] = Paid

var booking = initBooking()

# How the Scenarios drive it: `booking Ann hold Bob pay` does this and prints the state.
proc act(who, what: string) =
  var u = Ann
  case who
  of "Ann": u = Ann
  of "Bob": u = Bob
  else: quit "nobody is called " & who
  case what
  of "hold": hold booking, u
  of "expire": expire booking, u
  of "pay": pay booking, u
  else: quit "nobody can " & what

proc acts() =
  var i = 1
  while i + 1 <= paramCount():
    act paramStr(i), paramStr(i + 1)
    i = i + 2
  for u in Users: echo "status[", $u, "] ", $booking.status[u]
  echo "slotFree ", booking.slotFree

# Without arguments it is the service that runs on and on.
proc serve() =
  hold booking, Ann
  expire booking, Bob
  hold booking, Bob
  pay booking, Ann
  echo "three: Ann ", $booking.status[Ann], ", Bob ", $booking.status[Bob]
  echo "the slot is free: ", booking.slotFree
  flushFile stdout

if paramCount() > 0: acts()
else:
  while true:
    serve()
    sleep 700
