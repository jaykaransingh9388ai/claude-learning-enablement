import json, re, subprocess, sys
N = 'narr'; tm = json.load(open('visual/timing.json')); segs = json.load(open(f'{N}/script.json')); durs = json.load(open(f'{N}/durations.json'))
TRIM, LAG, END = 0.40, 0.11, 185.2
starts = [s - LAG - TRIM for s in tm['starts']]
# 1. narration track
inputs, filt = [], []
for i, st in enumerate(starts):
    inputs += ['-i', f'{N}/seg{i:02d}.wav']; ms = int(round(st * 1000))
    filt.append(f'[{i}:a]aresample=48000,adelay={ms}|{ms}[a{i}]')
filt.append(''.join(f'[a{i}]' for i in range(len(starts))) + f'amix=inputs={len(starts)}:normalize=0:duration=longest,apad,atrim=0:{END-TRIM:.2f},loudnorm=I=-16:TP=-1.5:LRA=11[out]')
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', *inputs, '-filter_complex', ';'.join(filt), '-map', '[out]', '-ac', '1', '-ar', '48000', f'{N}/narration.wav'], check=True)
# 2. subtitles: split each segment into sentences, time by character share
def ts(t):
    h, r = divmod(t, 3600); m, s = divmod(r, 60); return f'{int(h):02d}:{int(m):02d}:{int(s):02d},{int(round((s-int(s))*1000))%1000:03d}'
cues = []
for st, d, sg in zip(starts, durs, segs):
    parts = [p for p in re.split(r'(?<=[.!?:])\s+(?=[A-Z])', sg['text']) if p]
    tot = sum(len(p) for p in parts); t = st
    for p in parts:
        dt = d * len(p) / tot; cues.append((t, t + dt, p.replace('A.I.', 'AI'))); t += dt
with open(f'{N}/walkthrough_narration.srt', 'w') as f:
    for k, (a, b, txt) in enumerate(cues, 1): f.write(f'{k}\n{ts(a)} --> {ts(b)}\n{txt}\n\n')
# 3. timed script table (for the document)
json.dump([{'start': round(s, 1), 'end': round(s + d, 1)} for s, d in zip(starts, durs)], open(f'{N}/times.json', 'w'))
# 4. final video: trimmed picture + narration + soft subtitle track
subprocess.run(['ffmpeg', '-y', '-loglevel', 'error', '-ss', f'{TRIM}', '-to', f'{END}', '-i', tm['video'], '-i', f'{N}/narration.wav', '-i', f'{N}/walkthrough_narration.srt',
  '-map', '0:v', '-map', '1:a', '-map', '2:s', '-c:v', 'libx264', '-preset', 'slow', '-crf', '22', '-pix_fmt', 'yuv420p', '-r', '30',
  '-c:a', 'aac', '-b:a', '128k', '-c:s', 'mov_text', '-metadata:s:s:0', 'language=eng', '-metadata:s:a:0', 'language=eng',
  '-movflags', '+faststart', '-t', f'{END-TRIM:.2f}', f'{N}/walkthrough_narrated.mp4'], check=True)
print('ok', len(cues), 'cues')
