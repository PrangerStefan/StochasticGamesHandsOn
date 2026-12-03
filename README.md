# Tempest hands-on: gridworld on the command line

Tempest runs in a Docker container (Tempest is already built, nothing to compile).
You write the model files with your usual editor on your own machine and run `tempest` in the container.

## 1. Before the session

Install Docker, then (about 1.3 GB):

    docker pull ghcr.io/prangerstefan/tempest-hands-on:latest-amd64
    git clone https://github.com/PrangerStefan/StochasticGamesHandsOn.git
    cd StochasticGamesHandsOn

(or download the repository as a zip from GitHub and unpack it)

## 2. Start a shell in the container

Linux / macOS (Terminal), from the repository folder:

    docker run --rm -it --user "$(id -u):$(id -g)" -e HOME=/tmp \
      -v "$(pwd)/workspace:/workspace" ghcr.io/prangerstefan/tempest-hands-on:latest-amd64 bash

Windows (PowerShell), from the repository folder:

    docker run --rm -it -v "${PWD}/workspace:/workspace" ghcr.io/prangerstefan/tempest-hands-on:latest-amd64 bash

Apple Silicon Macs: the image is for Intel/AMD (amd64) and runs under emulation, so it is slower. Add
`--platform linux/amd64` right after `docker run`.

You are now in `/workspace`, the `workspace/` folder of this repository. Files you edit there on your
machine are immediately visible in the container. `exit` leaves the container.

## 3. The map

    x= 1 2 3 4 5 6 7 8 9 0 1 2 3 4 5 6 7 8
    y= 1  . . . . . . S S . . . . . . . S S .
    y= 2  . . . . . . S S . . . . . . . S S S
    y= 3  S S V V S S V V . . # # . . . V V S
    y= 4  S S V V S S V V . . # # . . . V V G
    y= 5  . . V V . . V V . . # # . . . V V S
    y= 6  . . V V . . V V . . # # . . . V V S
    y= 7  . . S S . . S S . . S S . . . S S S
    y= 8  A . S S . . S S . . S S . . . S S S
    y= 9  S S V V . . # # . . V V S S # # . .
    y=10  S S V V . . # # . . V V S S # # . .
    y=11  S S V V . . # # S S V V . . # # . .
    y=12  S S V V . . # # S S V V . . # # . .
    y=13  . . S S W . . . . . S S . . . . . .
    y=14  . . S S . . . . . . S S . . . . . .
    A agent (start), W guard (start), G goal, V lava, S slippery, # wall, . floor

`workspace/grid_block.prism` describes this map with PRISM formulas (do not edit it). Copy of it:
`workspace/my_model.prism`, edit that one. It contains the map only. The model type (`mdp` or `smg`),
the modules, the players and the rewards are yours to write.

## 4. Exercises

Run a query in the container like this:

    tempest --prism my_model.prism --prop 'Pmax=? [ !"lava" U "goal" ]'

The line `Result (for initial states): ...` is the answer.

1. **Agent on floor.** An MDP with one module for the agent that moves North/East/South/West (use the
   `blocked...` formulas) and stops in terminal states. Slippery tiles behave like floor.
   Query: `Pmax=? [ !"lava" U "goal" ]`
2. **Slippery tiles.** On slippery tiles the move goes forward with probability 0.7 and to the left, right
   and backwards with 0.1 each. Predict the value, then run it.
3. **A guard.** Turn it into a stochastic game (`smg`) with two players: `ego` (the agent) and `env` (a guard
   starting at W that moves like the agent). Ego moves, then the guard moves. The agent is caught if both are in
   the same cell: add a formula `caught`, a label `"caught"` and put it into `terminal`.
   Query: `<<ego>> Pmax=? [ !("lava" | "caught") U "goal" ]`
4. **A faulty guard.** After ego's move a coin decides: with probability q = 0.2 the guard moves in a random
   direction, otherwise as the adversary. Same query as in 3. Vary q.

`tempest --help` lists all options.

## 5. Playground: the communication protocol

`workspace/protocol/` has the faulty communication protocol from the slides in four versions. Play with them
(change the probabilities, the retry budget `N`, add or remove actions) and compare the answers.

| file | model | query | answer |
|---|---|---|---|
| `protocol_mc.prism` | Markov chain | `P=? [ F "delivered" ]` | 18/19 |
| `protocol_mdp.prism` | MDP (the sender chooses `slow` or `fast`) | `Pmax=? [ F "delivered" ]` | 18/19 |
| | | `R{"cost"}min=? [ F "done" ]` | 1 |
| `protocol.prism` | stochastic game, the environment decides in `LOST` | `<<ego>> Pmax=? [ F "delivered" ]` | 9/10 |
| `protocol_counter.prism` | the same with a retry budget `N` (second module `Counter`) | `<<ego>> Pmax=? [ F "delivered" ]` | 9/10 |

    cd protocol
    tempest --prism protocol.prism --prop '<<ego>> Pmax=? [ F "delivered" ]'
    tempest --prism protocol_counter.prism --buildfull      # prints the number of states and transitions

Things to try: why is the answer 9/10 in the game but 18/19 in the MDP? What happens to the answer when `N` grows?
How many states does `protocol_counter.prism` have for `N = 2`, `5`, `10`?

## Problems

- Files you create in the container end up owned by root on Linux if you leave out `--user ...`.
- "docker: permission denied" on Linux: add yourself to the `docker` group or use `sudo`.
