# Tempest hands-on: gridworld on the command line

Tempest runs in a Docker container (Tempest and tempestpy are already built, nothing to compile).
You edit the model files with your usual editor on your own machine; you run `tempest` in the container.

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

You are now in `/workspace`, which is the `workspace/` folder of this repository. Files you edit there
on your machine are immediately visible in the container, and vice versa. `exit` leaves the container.

## 3. The model and the queries

    x=  1 2 3 4 5 6 7
    y=1   W . . V V V .        A agent (start), W guard (start), S slippery, V lava, G goal, . floor
    y=2   . . A S S S G
    y=3   . . . V V V .

Open `workspace/my_gridworld.prism` in your editor and read it (`models/ex0_mdp.prism` is an untouched copy).
In the container:

    tempest --prism my_gridworld.prism --prop 'Pmax=? [ !"lava" U "goal" ]'
    tempest --prism my_gridworld.prism --prop 'R{"steps"}min=? [ F "goal" ]'

The first is the maximal probability of reaching the goal without touching lava (answer 1), the second the
minimal expected number of steps (answer 4). The line `Result (for initial states): ...` is the answer.

## 4. Exercises

1. Make the slippery tiles probabilistic. In `my_gridworld.prism` split the agent's commands on slippery tiles:
   with probability 0.8 the move does what it says, with 0.1 each it slips to one of the two sides. Predict the
   value of the first query, then run it again.
2. Change one thing at a time (move the start, make a tile slippery or not, move the lava, change 0.8/0.1/0.1)
   and predict the new value before you run it.
3. Sweep the forward probability (needs the 0.8 : / 0.1 : form from exercise 1):

       ./sweep.sh my_gridworld.prism

`tempest --help` lists all options.

## Problems

- Files you create in the container end up owned by root on Linux if you leave out `--user ...`.
- "docker: permission denied" on Linux: add yourself to the `docker` group or use `sudo`.
