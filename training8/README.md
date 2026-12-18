# Version 8 · Temporal features

The current application uses [version 9](../training9/README.md). These steps supply the earlier layers and reference experiments. Start with a separate project copy. Run Python 3.12 in the project root and MATLAB in the matlab directory. A few GB of disk space, Internet access, Signal Processing Toolbox and Audio Toolbox examples are needed for full reproduction.

## Acquire the two source groups

~~~powershell
python -m pip install -r training8/requirements.txt
python psg/subjects.py
python psg/pick.py
python psg/control.py
python psg/inputs.py
python training8/subjects.py
python training8/pick.py
python training8/control.py
python training8/inputs.py
~~~

The two subject scripts scan separate participant ranges and verify their ordering. Incomplete downloads or a modified archive can change that order. Repeating pick and control retains previous samples. Do not share the local caches.

## Compare the earlier cohorts

~~~matlab
addpath('../training8','-end')
for g = {'blind','next','final'}
    for k = 0:2
        rawPSG(g{1},k)
    end
    psgEvaluate('../training8/cache',g{1})
end
~~~

The groups contain 16, 14 and 20 people respectively. In the archived horla8_ files, baseline and old correspond to version 7. In the current horla9_ files these columns correspond to version 8. The event field holds the automatic reference. Original participant identifiers are excluded from results.

## Prepare raw features

Place ESC-50-master/audio, nahum and khan/Snoring Dataset/0 under training8. Both Nahum file series must be available. Keep the original file ordering and split assignments.

~~~matlab
addpath('../training8','-end')
rawCore()
rawOld()
~~~

## Rebuild the temporal layers if needed

The dev and train groups provide positive training data. Augmented examples are combined with environmental negatives. Each held-out ESC fold is excluded from its own training data.

~~~powershell
python training8/audio8.py
python training8/cnn.py
python training8/trees8.py
python training8/shape8.py
~~~

~~~matlab
for k=0:2
    fullBanks(k)
end
model8()
~~~

The model8 step prepares the base layers. Complete install9 and trainModel as described in [training9](../training9/README.md). The offline rhythmData.mat tables store cached window scores for fixed experiments. Live input always uses fresh PCM samples. See [psg](../psg/README.md) to rebuild the earlier tree ensembles.
