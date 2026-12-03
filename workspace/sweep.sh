#!/bin/bash
# Sweep the slip probability. Run inside the container:  ./sweep.sh my_gridworld.prism
# Replaces "0.8 :" by p and "0.1 :" by (1-p)/2 in a copy of the model (sweep.prism) and checks it.
model=${1:-my_gridworld.prism}
for p in 0.5 0.6 0.7 0.8 0.9 1.0; do
  q=$(awk "BEGIN{print (1-$p)/2}")
  sed -e "s/0\.8 :/$p :/" -e "s/0\.1 :/$q :/g" "$model" > sweep.prism
  echo -n "forward probability $p:  "
  tempest --prism sweep.prism --prop 'Pmax=? [ !"lava" U "goal" ]' | grep '^Result'
done
