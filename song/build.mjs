#!/usr/bin/env node
// Synthesise the film's song from code.   node song/build.mjs   ->  song/song.wav  (48 kHz, about 10 minutes)
// Everything is computed: a glottal-pulse voice through a 44-tube vocal tract, a synthesised band, effects and the
// mix. The code is the audio department of the original film (github.com/ChetasLua/noroi-iwai), unchanged;
// events.json holds the picture-event timings that film's sound effects were placed on.
import { execFileSync } from 'node:child_process';
import fs from 'node:fs'; import path from 'node:path'; import { fileURLToPath } from 'node:url';
const here = path.dirname(fileURLToPath(import.meta.url)), P = (...a) => path.join(here, ...a);
const run = (...a) => { console.log('> node', a.join(' ')); execFileSync(process.execPath, a, { cwd: here, stdio: 'inherit' }); };
fs.mkdirSync(P('out'), { recursive: true });
fs.copyFileSync(P('events.json'), P('out/events.json'));
const t0 = Date.now();
run('audio/voice.mjs', '--all', '4');
run('audio/voice_v1/voice.mjs', '--all', '1');
fs.mkdirSync(P('out/stems_old_voice'), { recursive: true });
fs.copyFileSync(P('out/stems_v1_rebuild/vox_choir.wav'), P('out/stems_old_voice/vox_choir.wav'));
run('audio/band.mjs', 'all');
console.log('waiting 21 s: the mixer refuses stems younger than 20 s (a guard against mixing half-written files)');
Atomics.wait(new Int32Array(new SharedArrayBuffer(4)), 0, 0, 21000);
run('audio/mix.mjs');
fs.copyFileSync(P('out/soundtrack.wav'), P('song.wav'));
console.log(`song/song.wav written in ${((Date.now() - t0) / 60000).toFixed(1)} min`);
