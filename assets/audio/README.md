# Sample prayer audio

`sample-prayer.wav` gives the browser demo one genuinely audible prayer. Example prayers otherwise
carry only a transcript and a duration, which `SimulatedPlaybackEngine` reads to decide how long to
"play" — the UI moves but nothing is heard. See `lib/shared/audio/device_audio.dart`.

## Provenance

Synthesised on a Windows machine from the text below, using the speech voice built into Windows
(`System.Speech.Synthesis.SpeechSynthesizer`, voice "Microsoft Zira Desktop", rate -2). No external
service, no downloaded voice model, and no recording of any real person. The words are original to
this project, so there is nothing to license.

> Heavenly Father, thank You for the gift of this day. Please guide our steps, give us patience, and
> help us care for one another. May Your peace be with everyone who needs comfort today. Amen.

## Format

16 kHz, 16-bit, mono PCM WAV — the same shape `MicRecorder` produces and the API accepts, and
playable without transcoding in Chrome and on Android. 17.07 s, 546 KB.

Kept as WAV rather than M4A because no encoder is available on the machine that generated it;
re-encoding to M4A later would cut it to roughly 40 KB and needs no code change, only a swap of
this file and the path in `pubspec.yaml`.
