# Model 9 · Evaluation on new participants

**The 95% sensitivity goal was not met.** With usable microphone audio, the four noisy conditions reached 88.28–91.72% sensitivity. Between 26.21% and 30.34% of unmarked control clips triggered alarms. The model detected two more short speech examples and missed one additional short mixed-noise example compared with model 8. Long-event counts were unchanged.

## Interpreting the comparison

Earlier = model 8. Current = model 9. Each person contributes five marked events and five consecutive five-second controls from one sleep interval. A clip counts once if any adjacent-window decision triggers. The original and replacement runs use the same 29 people. Do not pool them.

Nine marked files and five controls in the original test contained only zeros on both audio channels. A detector that rejects silence cannot exceed 136/145 (93.79%) on that set. Because the added noise was scaled relative to signal power, those files also remained silent after mixing.

A separate follow-up replaced only these 14 files. For three participants, the first nonzero eligible events at least ten seconds from existing selections were used. For one other participant, the first eligible 25-second interval with microphone data in each fifth was used. All other 276 PCM clips and alarm decisions matched in each condition. The model was unchanged. At least 138 detections out of 145 are required for 95%. The short and long speech conditions are 8 and 7 detections short. The corresponding mixed conditions are 10 and 5 short.


### Independent test

| Background | Length | Earlier detections | Current detections | Earlier controls | Current controls |
|---|---:|---:|---:|---:|---:|
| Speech | 1 s | 119/145 | 121/145 (83.45%) | 41/145 | 40/145 (27.59%) |
| Speech | 5 s | 122/145 | 122/145 (84.14%) | 48/145 | 44/145 (30.34%) |
| Mixed | 1 s | 120/145 | 119/145 (82.07%) | 42/145 | 41/145 (28.28%) |
| Mixed | 5 s | 124/145 | 124/145 (85.52%) | 41/145 | 38/145 (26.21%) |
| Ambient | 1 s | 121/145 | 121/145 (83.45%) | 40/145 | 38/145 (26.21%) |
| Ambient | 5 s | 127/145 | 127/145 (87.59%) | 46/145 | 43/145 (29.66%) |

### Same participants with silent files replaced

| Background | Length | Earlier detections | Current detections | Earlier controls | Current controls |
|---|---:|---:|---:|---:|---:|
| Speech | 1 s | 128/145 | 130/145 (89.66%) | 41/145 | 40/145 (27.59%) |
| Speech | 5 s | 131/145 | 131/145 (90.34%) | 48/145 | 44/145 (30.34%) |
| Mixed | 1 s | 129/145 | 128/145 (88.28%) | 42/145 | 41/145 (28.28%) |
| Mixed | 5 s | 133/145 | 133/145 (91.72%) | 41/145 | 38/145 (26.21%) |
| Ambient | 1 s | 130/145 | 130/145 (89.66%) | 40/145 | 38/145 (26.21%) |
| Ambient | 5 s | 136/145 | 136/145 (93.79%) | 46/145 | 43/145 (29.66%) |

### Previous 20 participants

| Background | Length | Earlier detections | Current detections | Earlier controls | Current controls |
|---|---:|---:|---:|---:|---:|
| Speech | 1 s | 86/100 | 89/100 (89.00%) | 27/100 | 25/100 (25.00%) |
| Speech | 5 s | 91/100 | 92/100 (92.00%) | 30/100 | 26/100 (26.00%) |
| Mixed | 1 s | 84/100 | 88/100 (88.00%) | 26/100 | 25/100 (25.00%) |
| Mixed | 5 s | 86/100 | 89/100 (89.00%) | 30/100 | 26/100 (26.00%) |
| Ambient | 1 s | 85/100 | 88/100 (88.00%) | 27/100 | 25/100 (25.00%) |
| Ambient | 5 s | 92/100 | 92/100 (92.00%) | 30/100 | 26/100 (26.00%) |

### Previous 14 participants

| Background | Length | Earlier detections | Current detections | Earlier controls | Current controls |
|---|---:|---:|---:|---:|---:|
| Speech | 1 s | 63/70 | 64/70 (91.43%) | 17/70 | 17/70 (24.29%) |
| Speech | 5 s | 65/70 | 65/70 (92.86%) | 16/70 | 14/70 (20.00%) |
| Mixed | 1 s | 63/70 | 65/70 (92.86%) | 14/70 | 14/70 (20.00%) |
| Mixed | 5 s | 64/70 | 65/70 (92.86%) | 18/70 | 16/70 (22.86%) |
| Ambient | 1 s | 62/70 | 62/70 (88.57%) | 15/70 | 15/70 (21.43%) |
| Ambient | 5 s | 66/70 | 66/70 (94.29%) | 16/70 | 14/70 (20.00%) |

### Previous 16 participants

| Background | Length | Earlier detections | Current detections | Earlier controls | Current controls |
|---|---:|---:|---:|---:|---:|
| Speech | 1 s | 75/80 | 75/80 (93.75%) | 19/80 | 18/80 (22.50%) |
| Speech | 5 s | 78/80 | 78/80 (97.50%) | 26/80 | 22/80 (27.50%) |
| Mixed | 1 s | 76/80 | 76/80 (95.00%) | 23/80 | 23/80 (28.75%) |
| Mixed | 5 s | 78/80 | 78/80 (97.50%) | 25/80 | 22/80 (27.50%) |
| Ambient | 1 s | 73/80 | 73/80 (91.25%) | 20/80 | 20/80 (25.00%) |
| Ambient | 5 s | 77/80 | 77/80 (96.25%) | 26/80 | 23/80 (28.75%) |

## Scope and uncertainty

- The reference consists of automatic PSG-Audio Nasal/Snore markers. Controls are unmarked sleep intervals. Audible snoring may occur in them. A control alarm is a proxy for a false positive. These fractions cannot be converted into alarms per night.
- Long tests use a five-second window centered on an event. Short tests use the one-second interval with the highest tracheal signal energy and 400 ms of silence on each side. Both come from the same event. The classifier receives only microphone audio.
- Speech is a digital Rainbow mixture at +15 dB SNR. Mixed noise combines speech, street and washing machine recordings at +15 dB. Ambient retains the original background. Device acoustics were not measured.
- Thresholds were selected with the earlier 50 participants. The new 29 were held back. The original participant bootstrap resampled 29 people with replacement 20,000 times, retaining all paired observations per person. The short mixed control difference of −0.69 percentage points has a percentile interval of −2.76 to +1.38. Small differences may not generalize.
- The [24 regression checks](../matlab/comparison9.csv) lost no previously detected positive clips and showed no increase in measured false alarms. The short speech count improved from 289 to 290 out of 300. The other 23 counts stayed constant.
- The English client passed a debug build and lint. Local TCP testing detected nine positive trials and rejected six controls. A JVM client harness checked alarm, mute, cooldown and restart. There was no physical overnight phone trial.

## Data files

[Original](../matlab/horla9_held.csv) · [Replacements](../matlab/horla9_filled.csv) · [Group totals](../matlab/horla9_summary.csv) · [Per-person counts](../matlab/horla9_people.csv) · [Bootstrap intervals](../matlab/horla9_intervals.csv)

The numeric weights are unchanged. Historical SHA-256 entries in training9/lock9.csv refer to the original experiment before the source comments and messages were translated.
