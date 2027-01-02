#!/usr/bin/env bash
# Final mix: join the clips, then add voice, music and captions.
set -euo pipefail

usage() {
  cat <<'TEXT'
Usage: ./studio ffmpeg --video FILE --out FILE.mp4 [options]

  --video FILE     Repeat to join clips in order; joined clips lose their own sound
  --voice FILE     Voice track
  --music FILE     Music or sound bed; ducks under the voice
  --captions FILE  .srt or .ass, burned into the picture
  --fit MODE       crop (default) fills the frame; pad keeps everything

Output: H.264 reel at the size, frame rate and loudness set in studio.env.
Without --voice or --music, a single video keeps its own sound.
TEXT
}

videos=() out="" voice="" music="" captions="" fit="crop"
while (($#)); do
  case "$1" in
    --video) videos+=("$2"); shift 2 ;;
    --out) out="$2"; shift 2 ;;
    --voice) voice="$2"; shift 2 ;;
    --music) music="$2"; shift 2 ;;
    --captions) captions="$2"; shift 2 ;;
    --fit) fit="$2"; shift 2 ;;
    -h | --help) usage; exit 0 ;;
    *) echo "Unknown option: $1" >&2; usage >&2; exit 2 ;;
  esac
done
[[ ${#videos[@]} -gt 0 && -n "$out" ]] || { usage >&2; exit 2; }

frame="$VIDEO_WIDTH:$VIDEO_HEIGHT"
case "$fit" in
  crop) clip="scale=$frame:force_original_aspect_ratio=increase:flags=lanczos,crop=$frame" ;;
  pad) clip="scale=$frame:force_original_aspect_ratio=decrease:flags=lanczos,pad=$frame:(ow-iw)/2:(oh-ih)/2" ;;
  *) echo "--fit must be crop or pad" >&2; exit 2 ;;
esac
clip+=",setsar=1,fps=$VIDEO_FPS"

# Bring every clip to the same size and frame rate, then join them.
inputs=() picture="" joined="" duration=0
for i in "${!videos[@]}"; do
  inputs+=(-i "${videos[$i]}")
  picture+="[$i:v]${clip}[clip$i];"
  joined+="[clip$i]"
  length="$(ffprobe -v error -select_streams v -show_entries stream=duration -of csv=p=0 "${videos[$i]}")"
  duration="$(bc <<<"$duration + $length")"
done
count="${#videos[@]}"
picture+="${joined}concat=n=$count"

# FFmpeg filters treat ':' and quotes in file names as syntax, so captions are
# read from a temporary folder under a plain name.
workdir="$(mktemp -d)"
trap 'rm -rf "$workdir"' EXIT
if [[ -n "$captions" ]]; then
  caption_copy="$workdir/captions.${captions##*.}"
  cp "$captions" "$caption_copy"
  picture+=",subtitles=$caption_copy"
  # Plain .srt files have no style. Keep them clear of the app buttons.
  if [[ "$captions" == *.srt ]]; then
    picture+=":force_style='FontSize=16,Bold=1,Outline=1.5,MarginV=72'"
  fi
fi

stereo="aresample=$AUDIO_RATE,aformat=channel_layouts=stereo"
master="apad,atrim=0:$duration,loudnorm=I=$AUDIO_LUFS:TP=-1.5:LRA=11,aresample=$AUDIO_RATE"

if [[ -n "$voice" && -n "$music" ]]; then
  inputs+=(-i "$voice" -stream_loop -1 -i "$music")
  audio="[$count:a]$stereo,apad,asplit[voice][key];[$((count + 1)):a]$stereo,volume=0.35[bed];"
  audio+="[bed][key]sidechaincompress=threshold=0.03:ratio=8:attack=20:release=300[ducked];"
  audio+="[voice][ducked]amix=inputs=2:duration=first:normalize=0,${master}[a]"
elif [[ -n "$voice" ]]; then
  inputs+=(-i "$voice")
  audio="[$count:a]$stereo,${master}[a]"
elif [[ -n "$music" ]]; then
  inputs+=(-stream_loop -1 -i "$music")
  audio="[$count:a]$stereo,${master}[a]"
elif ((count == 1)) && [[ -n "$(ffprobe -v error -select_streams a -show_entries stream=index -of csv=p=0 "${videos[0]}")" ]]; then
  audio="[0:a]$stereo,${master}[a]"
else
  inputs+=(-f lavfi -i "anullsrc=r=$AUDIO_RATE:cl=stereo")
  audio="[$count:a]atrim=0:${duration}[a]"
fi

mkdir -p "$(dirname "$out")"
ffmpeg -hide_banner -loglevel error -y "${inputs[@]}" \
  -filter_complex "${picture}[v];$audio" -map "[v]" -map "[a]" -t "$duration" \
  -c:v libx264 -preset slow -crf 18 -pix_fmt yuv420p \
  -color_primaries bt709 -color_trc bt709 -colorspace bt709 \
  -c:a aac -b:a 320k -ar "$AUDIO_RATE" -ac 2 -movflags +faststart "$out"
echo "$out"
