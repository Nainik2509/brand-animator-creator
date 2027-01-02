"""Shared helpers: reel size, frame rate and export."""

import os

SIZE = (int(os.environ["VIDEO_WIDTH"]), int(os.environ["VIDEO_HEIGHT"]))
FPS = int(os.environ["VIDEO_FPS"])


def fill_frame(clip):
    """Scale the clip to cover the reel, then crop it to size from the centre."""
    clip = clip.resized(max(SIZE[0] / clip.w, SIZE[1] / clip.h))
    return clip.cropped(x_center=clip.w / 2, y_center=clip.h / 2, width=SIZE[0], height=SIZE[1])


def export(video, out):
    """Write a silent working copy. Sound is added in the final mix."""
    out.parent.mkdir(parents=True, exist_ok=True)
    video.write_videofile(
        out, fps=FPS, codec="libx264", audio=False, ffmpeg_params=["-crf", "16"], logger=None
    )
    print(out)
