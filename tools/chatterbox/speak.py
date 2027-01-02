"""Turn text into one WAV file with Chatterbox.

Each line of text is spoken separately, with a short pause between lines.
"""

import argparse
import os
from pathlib import Path

import mlx.core as mx
import numpy as np
from mlx_audio.tts.utils import load_model
from mlx_audio.utils import load_audio
from scipy.io import wavfile


def parse_args():
    parser = argparse.ArgumentParser(description=__doc__.split("\n")[0])
    source = parser.add_mutually_exclusive_group(required=True)
    source.add_argument("--text")
    source.add_argument("--script", type=Path, help="Text file, one sentence per line")
    parser.add_argument("--out", required=True, type=Path, help="WAV file")
    parser.add_argument("--voice", help="Recording of a voice you have permission to copy")
    parser.add_argument("--language", default="en", help="Two-letter code (default %(default)s)")
    parser.add_argument("--emotion", type=float, help="0 is calm, 1 is strong")
    parser.add_argument("--pause", type=float, default=0.3, help="Seconds between lines")
    parser.add_argument("--seed", type=int, default=1234)
    return parser.parse_args()


def main():
    args = parse_args()
    text = args.text or args.script.read_text()
    lines = [line.strip() for line in text.splitlines() if line.strip()]

    model = load_model(os.environ["CHATTERBOX_MODEL"])
    options = {"lang_code": args.language}
    if args.voice:
        options["ref_audio"] = load_audio(args.voice, sample_rate=model.sample_rate)
    if args.emotion is not None:
        options["exaggeration"] = args.emotion

    mx.random.seed(args.seed)
    pause = np.zeros(int(args.pause * model.sample_rate), dtype=np.float32)
    audio = []
    for line in lines:
        for result in model.generate(text=line, **options):
            audio.append(np.array(result.audio, dtype=np.float32).reshape(-1))
        audio.append(pause)

    args.out.parent.mkdir(parents=True, exist_ok=True)
    wavfile.write(args.out, model.sample_rate, np.concatenate(audio[:-1]))
    print(args.out)


if __name__ == "__main__":
    main()
