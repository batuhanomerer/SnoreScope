# EEM305 · Signals and Systems
## SnoreScope — snoring detection from a microphone stream

**Objective.** Detect snoring in a continuous audio signal and return a single alarm decision to the phone. One decision rule covers both short and long events. The class demonstration uses a cough as a negative example and two snoring clips as positive examples.

**[Watch the project walkthrough on YouTube](https://youtu.be/qdYW-nyhbeE)** (4 min 45 s, English)

The dashboard analysis starts at 0:28 in the video. Pause the [interactive replay](https://batuhanomerer.github.io/SnoreScope/) at 10 seconds to find the same 243 Hz peak in the spectrum below.

![MATLAB dashboard with a 243 Hz peak at 10 seconds](MATLAB.png)

### System diagram

~~~text
Phone microphone → 16 kHz PCM → TCP → MATLAB rolling buffer
                                          ├─ Waveform, spectrum, STFT
                                          └─ 1 s windows, 400 ms hop
                                              ↓
                                  Log-mel and acoustic features
                                              ↓
                                    Adjacent-window decision
                                              ↓
Phone display ←────────────── SCORE or ALARM plus session ID
      └─ On alarm, stop capture → play sound and vibrate
                      ↓
              Silence → wait 4 s → restart
~~~

### 1. Sampling and timing

The sample rate is 16,000 samples/s. The Nyquist frequency is 8 kHz. The dashboard displays the lower 4 kHz to make low-frequency detail legible. Each 100 ms packet contains 1,600 signed 16-bit samples. The audio payload is 32,000 bytes/s before headers.

Ten packets fill the first classifier window. A hop of 6,400 samples implies an overlap of 9,600 samples or 60%. The earliest two-window decision is at 1.4 s. Wall-clock delay also includes capture, communication and computation. The display keeps two seconds of waveform history. Only the latest second goes to the classifier.

### 2. Reading the panels

**Waveform.** The vertical axis is the signed sample divided by 32,768. Its limits adapt to the signal. Compare loudness using the one-second RMS value in dBFS. For normalized samples x[n], RMS = √(Σ x[n]² / N). A ratio of 0.1 relative to full scale is −20 dBFS. The cough illustrates why amplitude alone gives unreliable alarm decisions.

**Frequency spectrum.** Multiply one second by a periodic Hann window w[n] = 0.5 − 0.5 cos(2πn/N). Compute the 16,000-point FFT. The bin spacing is 1 Hz. Divide magnitudes by Σw[n] and double interior positive-frequency bins. The vertical scale is 20 log₁₀ of this amplitude with a display floor of −100 dBFS. The displayed peak excludes DC. Shading from 50 to 500 Hz is a reference for comparing clips. It is not a trigger.

**Spectrogram.** Slide a 640-sample Hann window by 160 samples and compute a 1,024-point FFT per frame. Each column spans 40 ms of audio, the hop is 10 ms and bin spacing is 15.625 Hz. Two seconds contain 197 complete frames. Zero padding samples the spectrum more densely without increasing the underlying frequency resolution. The color scale uses the same amplitude normalization as the FFT. A bright horizontal ridge indicates energy that persists at a particular frequency.

**Decision history.** A step indicates the instant a new score is available. The threshold is 90/100. A score of 100 means the rule saturated. It is not a statement of certainty. The live dashboard uses a rolling 20-second axis. The browser displays the full 17-second example with later decisions dimmed. In the replay, the first detection is 0.6 s after the first snore clip begins because the stream already contains earlier windows.

### 3. Features and scoring

1. Remove the mean. A 25 ms frame advanced by 10 ms produces 96 frames over the first 975 ms. Apply a 512-point FFT, 64 mel bands between 125 and 7,500 Hz and a log transform with offset 0.001. YAMNet produces a 1,024-component embedding. The linear-frequency STFT on screen is a separate teaching view.
2. A second representation uses 97 frames of 32 ms and 128 bands. Subtract 90% of the 15th smallest amplitude in each band and clip at zero. Keep frames above 3% of peak energy. The mean, 90th percentile, standard deviation and mean absolute change yield 512 acoustic features.
3. The general and noise-augmented logistic classifiers share the YAMNet embedding. A third classifier compares standardized acoustic features with training references. Additional tree ensembles and a temporal convolutional network check envelope shape, motion and low-frequency evidence.
4. Model 9 also estimates recording level and acoustic context from short-band dynamics and a one-second spectrum. For each pair of adjacent windows, the decision function combines maxima and minima across the 13 inputs. Weak evidence can suppress a previous candidate. Strong temporal agreement can recover one. The final rule is in [detectSnoring.m](../matlab/detectSnoring.m).

### 4. Demonstration and evaluation

At 10.0 s, the supplied MATLAB replay gives a peak of 243 Hz and RMS of −27.8 dBFS. Revisit the first second to compare the cough. At 12 s the third recording starts with a white-noise background. The last example uses another source, so this is a classroom illustration rather than a controlled measurement of the effect of noise.

A digital mixture at a specified SNR uses y = x + αv, where α = ‖x‖₂ / (‖v‖₂ × 10^(SNR/20)). Classification sensitivity is detected marked events divided by all marked events. The control alarm fraction is the number of controls with at least one alarm divided by all controls. [Results and limitations](Results.md) separate the older fixed tests from the new-participant evaluation.

### 5. TCP protocol

Each packet starts with a one-byte opcode and a four-byte big-endian session ID. Only opcode 3 carries 3,200 additional bytes of little-endian PCM. The receiver reassembles partial reads. Responses are LF-terminated ASCII lines. Session IDs prevent stale replies from triggering a new session.

| Code | Phone action | Server action |
|---:|---|---|
| 1 | Handshake | HORLA1 |
| 2 | New capture session | Clear buffers |
| 3 | Audio packet | SCORE or ALARM, session ID and integer score |
| 4 | Stop | Discard further audio for that session |
| 5 | Alarm active | Suspend analysis |
| 6 | Keepalive | PONG |
| 7 | Alarm silenced | Show cooldown |

### 6. Reproducing the tests

Run commands from the matlab folder in the full project. The fixed test functions write CSV files. Use a separate copy for training.

| MATLAB command | Purpose |
|---|---|
| classDemo | Replay cached scores and compute the dashboard views. |
| buildReplay | Regenerate replay.mat from the three WAV sources. |
| testClips | Print the first alarm and peak score for each isolated clip. |
| selfTest | Check silence, single-window rejection, alarm feedback, weak evidence and the three samples. |
| testModel, externalTest, additionalTest | Evaluate the supplied model on cached features. |
| crossValidate | Refit logistic heads in five folds and use the corresponding saved trees. |
| extraTests | Evaluate eight local Audio Toolbox examples if present. |
| trainModel | Refit the current model using cached features and trained temporal components. |

For a local TCP test, run `tcpServer(45058,true,120,'127.0.0.1')` in one MATLAB session and `testConnection` in another. The expected sequence is no alarm, alarm, no alarm. The test uses the loopback interface only.

For raw-data experiments, obtain the archives in [Sources](Sources.md). ESC-50 must contain audio and meta folders. Preserve source ordering and fold assignments. Follow [training9](../training9/README.md) when rebuilding the tree ensembles.

```matlab
escRoot = uigetdir(pwd,'ESC-50');
khanRoot = uigetdir(pwd,'Khan Snoring Dataset');
nahumRoot = uigetdir(pwd,'Female and Male Snoring');
if ~isequal(escRoot,0) && ~isequal(khanRoot,0) && ~isequal(nahumRoot,0)
    collectData(escRoot);
    prepareShortSets(khanRoot,nahumRoot);
    prepareProfiles(escRoot,nahumRoot);
    prepareRobust(escRoot);
    trainModel();
    testModel();
    externalTest();
    crossValidate(escRoot);
    stressTest(escRoot,nahumRoot);
    backgroundTest(escRoot,nahumRoot);
    roomTest(escRoot);
    roomTest(escRoot,'speech');
end
```


### Presentation questions

**Why FFT and STFT?** The FFT summarizes a second. The STFT locates short bursts within that interval.

**Why use TCP?** Ordered delivery simplifies reconstruction. The receiver still needs explicit packet lengths.

**What would raising the threshold change?** For fixed scores it can only retain or reduce alarms. It may remove genuine events along with false alerts.

**What should a follow-up study measure?** Use consented, manually annotated overnight recordings from different devices and rooms. Hold out participants. Report event sensitivity, alarm latency and false alarms per hour of non-snoring audio.
