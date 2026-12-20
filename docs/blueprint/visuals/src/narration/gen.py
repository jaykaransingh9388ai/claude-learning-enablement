import json, sys, soundfile as sf
from kokoro_onnx import Kokoro
k = Kokoro(sys.argv[1] + '/kokoro-v1.0.onnx', sys.argv[1] + '/voices-v1.0.bin')
voice = sys.argv[2]
segs = json.load(open('script.json'))
durs = []
for i, s in enumerate(segs):
    audio, sr = k.create(s['text'], voice=voice, speed=1.0, lang='en-us')
    sf.write(f'seg{i:02d}.wav', audio, sr)
    durs.append(round(len(audio) / sr, 3))
json.dump(durs, open('durations.json', 'w'))
print(voice, sr, durs, round(sum(durs), 1))
