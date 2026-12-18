# Sources and licenses

## Recordings

Karol J. Piczak, *ESC: Dataset for Environmental Sound Classification*, ACM Multimedia, 2015. [ESC-50 repository](https://github.com/karolpiczak/ESC-50) · [License and recording credits](ESC50-LICENSE.txt) · [CC BY-NC 3.0](https://creativecommons.org/licenses/by-nc/3.0/). The project is intended for noncommercial educational use.

The three WAV files in matlab/samples are unmodified five-second ESC-50 files. The replay converts the clips to 16 kHz mono, inserts silence between clips, adds white noise to the third clip and quantizes the signal to signed 16-bit PCM. The Android alarm is synthesized from sinusoidal tones.

| File | Original recording | Contributor | License |
|---|---|---|---|
| 1-19111-A-24.wav | [cough1.aiff](https://freesound.org/people/Fratz/sounds/19111/) | Fratz | CC BY |
| 1-20545-A-28.wav | [snore.wav](https://freesound.org/people/sirplus/sounds/20545/) | sirplus | CC0 |
| 5-233312-A-28.wav | [Man Snoring](https://freesound.org/people/trentbh/sounds/233312/) | trentbh | CC0 |


## Models and software

- [YAMNet](https://github.com/tensorflow/models/tree/master/research/audioset/yamnet), TensorFlow Authors / Google. [Weights](https://storage.googleapis.com/audioset/yamnet.h5) and [class map](https://github.com/tensorflow/models/blob/master/research/audioset/yamnet/yamnet_class_map.csv) under [Apache 2.0](Apache-2.0.txt). The MATLAB port changes tensor order and folds normalization into convolution weights. The binary decision model was trained separately.
- Gradle Wrapper 8.9, Gradle Inc., [Apache 2.0](https://github.com/gradle/gradle/blob/v8.9.0/LICENSE). The APK includes the [Kotlin standard library](https://github.com/JetBrains/kotlin/blob/v2.0.21/license/LICENSE.txt).
- Training uses [NumPy](https://numpy.org/), [SciPy](https://scipy.org/), [PyTorch](https://pytorch.org/) and [XGBoost](https://github.com/dmlc/xgboost). Inference uses the exported weights in MATLAB. Optional Audio Toolbox examples are read from a local installation and are not redistributed.

## Training and validation data

- T. H. Khan, [Snoring Dataset](https://www.kaggle.com/datasets/tareqkhanemu/snoring) and [related article](https://doi.org/10.3390/electronics8090987). Derived features are in support.mat.
- Oran Nahum, [Female and Male Snoring](https://www.kaggle.com/datasets/orannahum/female-and-male-snoring). Derived features are in external.mat and acousticData.mat. Neither Kaggle archive is bundled.
- G. Korompili et al., [PSG-Audio](https://www.nature.com/articles/s41597-021-00977-w), Scientific Data, 2021. Selected V3 EDF and RML intervals were obtained from the [partial mirror](https://huggingface.co/datasets/dust-systems/psg-audio). No raw patient audio or original participant identifiers are included. The snoring markers are automatic. The absence of a marker does not rule out audible snoring.
