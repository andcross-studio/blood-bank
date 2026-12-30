# Contributing

- **Lose nothing first.** A change to `clerk.blood` or an engine needs a test that fails without it. If a run finds a fault, keep its seed as a test.
- Before you send a change:

  ```sh
  ./test.sh                                             # everything: worlds, crashes and damage from seeds, the example, the linter
  blood test --engine native --release -k "a frame allocates"
  ```

- One failing world again: `blood test --engine native --release --seed N -k "in any world"`.
- **Under 1,500 lines** without tests, the example and the rig. A change that adds a mechanism removes one. A fifth thing for a screen to call means the design is wrong.
- `bank` stays at `caps: []`: the time, the engine and the network come from outside. That is what makes a run repeatable.
- A new engine passes `bank.proof` as it is. If a promise has to bend for it, the promise was wrong: change it for all.
- A change to how `bank.files` writes raises `FORMAT`, and reads the one before.
