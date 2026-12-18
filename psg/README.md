# Version 7 · Foundational classifiers

See [the current sequence](../training9/README.md) for model 9. Use a working copy. Run Python from the project root and MATLAB from the matlab directory. Source downloads require Internet access and free space. Do not share the cache.

## Acquire the first cohort

~~~powershell
python -m pip install -r psg/requirements.txt
python psg/subjects.py
python psg/pick.py
python psg/control.py
python psg/inputs.py
~~~

The scripts request selected byte ranges from EDF files. The participant ordering is checked by hash. If the upstream archive changes, verify the source. Repeat the pick and control scripts after an interrupted download. Existing samples are retained. The input script fails if a required file is absent.

## Rebuild the earlier trees

Use the supplied file order and split assignments in results.csv and crossValidation.csv. Set escRoot to the ESC-50 root containing audio.

~~~matlab
addpath('../psg','-end')
for s=0:2
    psgBank('dev',s)
end
psgNeg(escRoot)
~~~

Run `python psg/train.py` at the project root, then run `model7` in MATLAB. It writes psgTrees.mat and an intermediate snoreModel.mat. Complete the version 8 and 9 steps before live use.
