# SnoreScope
**EEM305 · Signals and Systems**  
Real-time snoring detection with Android and MATLAB · Model 9

**[Watch the SnoreScope walkthrough on YouTube](https://youtu.be/qdYW-nyhbeE)** (4 min 45 s, English)

Can a loud cough fool the detector? Follow the signal from the Android microphone to MATLAB, then see how the alarm decision holds up in background noise.

**[Launch the interactive demo](https://batuhanomerer.github.io/SnoreScope/)** — Press Play to start. No installation or sign-in required.

[![Interactive replay of the classroom recording](docs/Dashboard.png)](https://batuhanomerer.github.io/SnoreScope/)

## Try the 17-second demonstration

Open [Demo.html](Demo.html) in a recent desktop browser or play [Demo.mp4](Demo.mp4) in a slide deck. The following controls are for the interactive version. The first view is paused during a snore. Press **Play** to start at zero, or choose a chapter and then press Play. Turn on sound to hear the source clips. Use the time slider to inspect the FFT or spectrogram at any instant. The demo runs locally without a server or microphone.

| Time | Input | What to watch |
|---|---|---|
| 0–5 s | Cough | A strong transient appears without an alarm. |
| 6–11 s | Snoring | The first alarm occurs at 6.6 s. Compare the waveform and low-frequency peaks. |
| 12–17 s | A different snore with 15 dB white noise | Compare the spectral floor with the previous example. |

One second of silence separates the clips. Both replays continue past the decision so the class can inspect the signal. The phone pauses recording when it receives a live alarm. The demo displays a score on a 0–100 scale. It is a decision statistic, not a calibrated probability.

For the same demonstration in MATLAB, open **StartDemo.bat** or run `classDemo` from the **matlab** folder. The MATLAB replay is silent. Select **Pause**, **Resume** or **Replay**. Close its window to finish.

## Use the phone

1. Extract the ZIP to a new folder. Open **StartLive.bat** on Windows or run `main` from the **matlab** directory. Wait for the dashboard.
2. Install **SnoreScope.apk** on Android 8 or later. It is a debug-signed course build that updates the previous Horla installation. Its internal package ID and network handshake are unchanged.
3. Connect both devices to a trusted Wi-Fi network. Enter the computer's Wi-Fi IPv4 address and TCP port **5050** in SnoreScope. Select **Connect**, then **Start listening**. Grant microphone access.
4. Keep the phone unlocked with the app in the foreground. The computer displays the waveform, FFT, spectrogram and decision history. The phone sounds and vibrates when the detector sends ALARM.
5. Select **Silence alarm** to resume after four seconds. Select **Stop listening** to stop. Leaving the app closes the stream. Close the MATLAB window to stop the server.

Audio travels as unencrypted PCM on the local network. Use recordings or a consenting speaker. The live application keeps only temporary audio buffers. It does not write a recording to disk. Use a moderate alarm volume for the presentation.

## Requirements and troubleshooting

The project was tested with MATLAB R2025b on Windows. The receiver uses MATLAB with Java enabled. The prepared replays need no model download. Signal Processing Toolbox provides resampling for WAV tests and replay generation. Several optional tests use Audio Toolbox sample files. Python is needed only for optional training or rebuilding the browser demo.

If the phone cannot connect, check the computer's Wi-Fi address with `ipconfig`. Avoid guest networks with client isolation. Allow MATLAB on the trusted private network and match both port fields. Use `main(5051)` if the default port is busy. The receiver accepts one client. The app retries after a dropped connection.

## Course materials

- [Signals and systems report](docs/Report.md) explains sampling, windowing, FFT, STFT, classification and TCP framing.
- [Experiment results](docs/Results.md) reports all 29 new participants and the earlier cohorts. The 95% sensitivity goal was not reached.
- [Source credits and licenses](docs/Sources.md) cover the clips, model weights and supporting data.
- [Training instructions](training9/README.md) give the full reconstruction sequence.

Open **android** in Android Studio to modify the client. The build uses JDK 17, Android SDK 35, Build Tools 35.0.0 and Gradle 8.9. From that directory on Windows run `gradlew.bat assembleDebug lintDebug`. The output is `app/build/outputs/apk/debug/app-debug.apk`. A locally generated signing key may differ from the supplied build.

This course project demonstrates signal analysis. It is unsuitable for medical diagnosis or unattended monitoring.
