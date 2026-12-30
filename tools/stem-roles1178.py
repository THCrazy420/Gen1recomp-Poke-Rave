#!/usr/bin/env python3
"""Prepare a local role sidecar from explicitly chosen, time-aligned audio stems."""
import argparse
import contextlib
import hashlib
from pathlib import Path
import subprocess

import numpy as np

ROLES = ("lead", "voice", "bass", "drums", "other")
SAMPLES = 800  # 100 ms at 8 kHz, solely for the sidecar


def digest(path):
    h = hashlib.sha256()
    with path.open("rb") as fp:
        for block in iter(lambda: fp.read(65536), b""):
            h.update(block)
    return h.hexdigest()


@contextlib.contextmanager
def open_audio(path):
    # Explicit local paths only. Never accept playlists, pipes or URLs.
    if not path.is_file() or path.suffix.lower() not in {".wav", ".ogg", ".flac", ".mp3"}:
        raise ValueError(f"Expected local WAV/OGG/MP3/FLAC audio at {path}")
    decoder = subprocess.Popen(
        ["ffmpeg", "-v", "error", "-nostdin", "-protocol_whitelist", "file",
         "-format_whitelist", "wav,ogg,flac,mp3", "-i", str(path.resolve()),
         "-map", "0:a:0", "-threads", "1", "-ar", "8000", "-ac", "1",
         "-f", "f32le", "pipe:1"], stdout=subprocess.PIPE)
    try:
        yield decoder.stdout
        if decoder.wait():
            raise ValueError(f"Cannot decode {path}")
    finally:
        decoder.stdout.close()
        if decoder.poll() is None:
            decoder.kill()
            decoder.wait()


def project(blocks, roles):
    # Squared projection onto the isolated part bounds its contribution.
    # A loud stem that is unrelated or out of alignment gets no vote.
    mix = blocks[0]
    power = np.sum(mix ** 2, axis=1)
    weights = []
    for data in blocks[1:]:
        overlap = np.maximum(0, np.sum(mix * data, axis=1))
        norm = np.sum(data ** 2, axis=1)
        w = overlap ** 2 / np.maximum(1e-12, norm * power)
        weights.append(np.where((power > .0008) & (norm > .00008), w, 0.))
    weights = np.vstack(weights)
    winner = weights.argmax(axis=0)
    best = weights.max(axis=0)
    runner = np.partition(weights, -2, axis=0)[-2] if len(roles) > 1 else 0.
    decisive = (best >= .38) & (best - runner >= .12)
    out = np.zeros((len(power), 3), dtype=np.uint8)
    out[:, 2] = 79
    for i, role in enumerate(roles):
        mask = (winner == i) & decisive
        if not mask.any():
            continue
        frames = blocks[i+1][mask]
        # Spectral centre of the actual winning part, without naming notes.
        energy = abs(np.fft.rfft(frames * np.hanning(SAMPLES), axis=1)) ** 2
        center = (energy * np.arange(energy.shape[1])).sum(axis=1) / np.maximum(energy.sum(axis=1), 1e-10)
        out[mask, 0] = role
        out[mask, 1] = np.rint(255 * best[mask].clip(0, 1))
        out[mask, 2] = np.rint(79 + 12 * np.log2(center.clip(1, 400) / 40)).clip(49, 109)
    return out.tobytes()


def analyze(mix, stems):
    if not stems:
        raise ValueError("Select at least one aligned stem")
    if len(set([mix.resolve()] + [path.resolve() for path in stems.values()])) != len(stems)+1:
        raise ValueError("Choose distinct files for each role and the mix")
    key = digest(mix)
    if any(digest(p) == key for p in stems.values()):
        raise ValueError("A stem cannot be a byte copy of the mix")
    data = bytearray()
    roles = [ROLES.index(k)+1 for k in stems]
    with contextlib.ExitStack() as stack:
        streams = [stack.enter_context(open_audio(p)) for p in [mix, *stems.values()]]
        while True:
            block = [np.frombuffer(s.read(100 * SAMPLES * 4), '<f4') for s in streams]
            if max(map(len, block)) == 0:
                break
            if max(map(len, block)) - min(map(len, block)) > 160:
                raise ValueError("Render stems from sample zero to the end of the mix, including rests")
            count = min(map(len, block)) // SAMPLES
            if count:
                data.extend(project([x[:count*SAMPLES].reshape(count,SAMPLES) for x in block], roles))
            if len(data) > 216000:
                raise ValueError("Role sidecars support up to two hours")
    if digest(mix) != key:
        raise ValueError("Mix changed during analysis")
    if not any(data[::3]) or len(data) < 90:
        raise ValueError("Insufficient aligned foreground evidence")
    return key, b"PR1\n" + key.encode() + b"\n" + data


if __name__ == "__main__":
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("mix", type=Path, help="Exact full mix used in Player Music")
    parser.add_argument("--cache", type=Path, required=True, help="rave_fx mod cache directory")
    for role in ROLES:
        parser.add_argument("--" + role, type=Path, help="Aligned " + role + " stem")
    args = parser.parse_args()
    try:
        key, raw = analyze(args.mix, {k: vars(args)[k] for k in ROLES if vars(args)[k]})
        dest = args.cache / "custom_music" / "stems_v1" / (key + ".bin")
        dest.parent.mkdir(parents=True, exist_ok=True)
        with dest.open("xb") as f:
            f.write(raw)
        print(f"Wrote {len(raw)} bytes to {dest}")
    except (ValueError, OSError) as err:
        parser.error(str(err))
