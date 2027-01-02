"""Write an .srt file with captions timed to the words of a voice track.

Captions are one line long and never run past the end of a sentence.
"""

import argparse
import os
from pathlib import Path

import whisperx

SAMPLE_RATE = 16000
SENTENCE_ENDS = (".", "?", "!", "।")


def parse_args():
    parser = argparse.ArgumentParser(prog="./studio whisperx", description=__doc__.split("\n")[0])
    parser.add_argument("--input", required=True, help="Voice track or video")
    parser.add_argument("--out", required=True, type=Path, help="SRT file")
    parser.add_argument("--script", type=Path, help="Exact words spoken; skips transcription")
    parser.add_argument("--language", default="en", help="Two-letter code (default %(default)s)")
    parser.add_argument(
        "--line-width",
        type=int,
        default=22,
        help="Most characters per caption (default %(default)s)",
    )
    return parser.parse_args()


def transcribe(audio, language):
    model = whisperx.load_model(
        os.environ["WHISPER_MODEL"], "cpu", compute_type="int8", language=language
    )
    return model.transcribe(audio, language=language)["segments"]


def load_timing_model(language):
    if language != "hi":
        return whisperx.load_align_model(language, "cpu")
    model, metadata = whisperx.load_align_model(
        language, "cpu", model_name=os.environ["HINDI_TIMING_MODEL"]
    )
    # WhisperX takes <pad> as the silence symbol, but this model uses symbol 0.
    del metadata["dictionary"]["<pad>"]
    return model, metadata


def timed_words(segments):
    """Yield (text, start, end). Words without a time borrow the previous end."""
    clock = 0.0
    for segment in segments:
        for word in segment["words"]:
            start = word.get("start", clock)
            clock = word.get("end", start)
            yield word["word"].strip(), start, clock


def split_sentences(words):
    sentence = []
    for word in words:
        sentence.append(word)
        if word[0].endswith(SENTENCE_ENDS):
            yield sentence
            sentence = []
    if sentence:
        yield sentence


def fill_lines(sentence, width):
    lines = [[]]
    for word in sentence:
        if lines[-1] and len(" ".join(text for text, _, _ in [*lines[-1], word])) > width:
            lines.append([])
        lines[-1].append(word)
    return lines


def balance_lines(sentence, width):
    """Use as few lines as possible, then even out their lengths."""
    fewest = len(fill_lines(sentence, width))
    return next(
        lines
        for narrower in range(1, width + 1)
        if len(lines := fill_lines(sentence, narrower)) == fewest
    )


def timestamp(seconds):
    milliseconds = round(seconds * 1000)
    hours, rest = divmod(milliseconds, 3_600_000)
    minutes, rest = divmod(rest, 60_000)
    return f"{hours:02}:{minutes:02}:{rest // 1000:02},{rest % 1000:03}"


def main():
    args = parse_args()
    audio = whisperx.load_audio(args.input)
    if args.script:
        text = " ".join(args.script.read_text().split())
        segments = [{"text": text, "start": 0.0, "end": len(audio) / SAMPLE_RATE}]
    else:
        segments = transcribe(audio, args.language)
    model, metadata = load_timing_model(args.language)
    aligned = whisperx.align(segments, model, metadata, audio, "cpu")["segments"]

    captions = [
        line
        for sentence in split_sentences(timed_words(aligned))
        for line in balance_lines(sentence, args.line_width)
    ]
    blocks = [
        f"{number}\n{timestamp(words[0][1])} --> {timestamp(words[-1][2])}\n"
        + " ".join(text for text, _, _ in words)
        for number, words in enumerate(captions, start=1)
    ]
    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_text("\n\n".join(blocks) + "\n")
    print(args.out)


if __name__ == "__main__":
    main()
