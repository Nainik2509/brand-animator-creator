"""Generate one keyframe image through a running ComfyUI server."""

import argparse
import json
import os
import time
import urllib.error
import urllib.parse
import urllib.request
from pathlib import Path

SERVER = f"http://127.0.0.1:{os.environ['COMFYUI_PORT']}"
WORKFLOWS = Path(__file__).parent / "workflows"


def request(path, payload=None):
    body = json.dumps(payload).encode() if payload is not None else None
    headers = {"Content-Type": "application/json"}
    try:
        with urllib.request.urlopen(
            urllib.request.Request(SERVER + path, body, headers), timeout=60
        ) as response:
            return response.read()
    except urllib.error.HTTPError as error:
        raise SystemExit(f"ComfyUI rejected the workflow: {error.read().decode()}") from error
    except urllib.error.URLError as error:
        raise SystemExit("ComfyUI is not running. Start it: ./studio comfyui serve") from error


def load_workflow(name, values):
    """Replace every "{{key}}" string in the workflow with its value."""
    text = (WORKFLOWS / f"{name}.json").read_text()
    for key, value in values.items():
        text = text.replace(json.dumps(f"{{{{{key}}}}}"), json.dumps(value))
    return json.loads(text)


def wait_for_image(prompt_id):
    while True:
        job = json.loads(request(f"/history/{prompt_id}")).get(prompt_id)
        if job:
            for output in job["outputs"].values():
                if output.get("images"):
                    return output["images"][0]
            raise SystemExit(f"Generation failed: {json.dumps(job['status'])}")
        time.sleep(1)


def main():
    parser = argparse.ArgumentParser(prog="./studio comfyui image", description=__doc__)
    parser.add_argument("--prompt", required=True)
    parser.add_argument("--out", required=True, type=Path, help="PNG file")
    parser.add_argument("--model", choices=["flux", "sdxl"], default="flux")
    parser.add_argument("--size", default="704x1280", help="WIDTHxHEIGHT (default %(default)s)")
    parser.add_argument("--seed", type=int, default=1234)
    args = parser.parse_args()

    width, height = (int(side) for side in args.size.split("x"))
    workflow = load_workflow(
        args.model,
        {"prompt": args.prompt, "width": width, "height": height, "seed": args.seed},
    )
    prompt_id = json.loads(request("/prompt", {"prompt": workflow}))["prompt_id"]
    image = wait_for_image(prompt_id)

    args.out.parent.mkdir(parents=True, exist_ok=True)
    args.out.write_bytes(request(f"/view?{urllib.parse.urlencode(image)}"))
    print(args.out)


if __name__ == "__main__":
    main()
