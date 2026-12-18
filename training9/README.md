# Reproducing model 9

The app and both classroom replays work with the supplied weights. These procedures are for rebuilding experiments in a separate copy. Run Python 3.12 commands from the EEM305 root and MATLAB commands from its matlab directory. Read [Sources](../docs/Sources.md) before accessing recordings. Do not distribute downloaded patient recordings or cache directories.

## Participant evaluation

Complete the first PowerShell block of [training8](../training8/README.md). The scripts verify the participant order and may stop when the source changes.

~~~powershell
python training9/pick.py
python training9/control.py
python training9/inputs.py held
~~~

~~~matlab
addpath('../training9','-end')
for k=0:2
    heldPSG('held',k)
end
psgEvaluate('../training9/cache','held')
~~~

The original set included nine events and five controls with zero-valued microphone samples. The following supplementary run selects the first eligible nonempty intervals for those individuals. It preserves the initial results.

~~~powershell
python training9/repair.py
python training9/filled.py
~~~

~~~matlab
for k=0:2
    filledPSG('held',k)
end
filledEval('../training9/cache/repair','held')
~~~

Use the rawPSG loop in training8 for the earlier 50 people. In horla9_ CSV files baseline and old are the version 8 decision and score, while alarm and score refer to version 9. The event field is an automatic reference. Group summaries are snapshots of the distributed experiment. lock9.csv records SHA-256 values taken before the original test. English comments and messages change source hashes. MAT headers can include timestamps.

## Additional trees

Complete the data acquisition block and rawCore and rawOld in training8. Training needs no held records. Use the environment from training8/requirements.txt and a fresh cache.

~~~powershell
python training9/morepick.py
python training9/morecontrol.py
python training9/signals.py
python training9/cache.py
python training9/train.py
python training9/context.py
~~~

The training script generates twelve window and background combinations per usable example. It trains four auxiliary models. The live classifier uses the one estimating pre-normalization microphone level. Additional trees trained by context.py separate snoring from other sounds per split. Deployment and fold-specific models exclude their respective test recordings.

~~~matlab
addpath('../training9','-end')
for k=0:2
    extendBanks(k)
    contextBanks(k)
end
install9()
selfTest()
testModel()
externalTest()
additionalTest()
crossValidate()
~~~

install9 extends the existing rhythmModels.mat and rhythmData.mat files. If rebuilding older layers, complete model8 first. Run trainModel after install9 before testing in that case. To update the demo with a retrained model, run buildReplay in MATLAB and then `python demo/build.py` from the project root. Historical CSV tables are retained separately from live scores.
