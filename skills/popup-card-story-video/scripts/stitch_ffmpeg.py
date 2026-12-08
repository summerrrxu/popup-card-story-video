#!/usr/bin/env python3
"""
Cross-Platform Pop-Up Card Story Video Stitcher (Windows / Linux / macOS via ffmpeg)
Combines AI-generated scene clips (--clip) and/or approved pop-up card stills
(--still, Channel C Local 3D Flipbook Edition) into a uniform 16:9 H.264 24fps
MP4 with smooth vertical page-flip transitions (or clean cuts) and audio mixing.
"""

import argparse
import json
import os
import shutil
import subprocess
import sys
from pathlib import Path


class OrderedSourceAction(argparse.Action):
    def __init__(self, option_strings, dest, source_kind="clip", **kwargs):
        self.source_kind = source_kind
        super().__init__(option_strings, dest, **kwargs)

    def __call__(self, parser, namespace, values, option_string=None):
        items = getattr(namespace, self.dest, None)
        if items is None:
            items = []
        items.append((self.source_kind, values))
        setattr(namespace, self.dest, items)


def check_ffmpeg() -> None:
    if shutil.which("ffmpeg") is None or shutil.which("ffprobe") is None:
        sys.exit(
            "Error: ffmpeg and ffprobe must be installed and on PATH.\n"
            "  macOS:   brew install ffmpeg\n"
            "  Windows: winget install Gyan.FFmpeg\n"
            "  Linux:   sudo apt install ffmpeg"
        )


def parse_clip(raw: str) -> tuple[str, float, float]:
    # Support Windows drive letters (e.g. C:\path\clip.mp4:0.75)
    if os.path.exists(raw):
        return raw, 0.0, 0.0
    parts = raw.rsplit(":", 2)
    if len(parts) == 3 and os.path.exists(parts[0]):
        return parts[0], float(parts[1] or 0.0), float(parts[2] or 0.0)
    parts2 = raw.rsplit(":", 1)
    if len(parts2) == 2 and os.path.exists(parts2[0]):
        return parts2[0], float(parts2[1] or 0.0), 0.0
    return raw, 0.0, 0.0


def parse_still(raw: str) -> tuple[str, float]:
    if os.path.exists(raw):
        return raw, 4.0
    parts = raw.rsplit(":", 1)
    if len(parts) == 2 and os.path.exists(parts[0]):
        return parts[0], max(0.5, float(parts[1] or 4.0))
    return raw, 4.0


def probe_clip(path: str) -> tuple[float, bool]:
    cmd = [
        "ffprobe", "-v", "error", "-print_format", "json",
        "-show_format", "-show_streams", path
    ]
    res = subprocess.run(cmd, capture_output=True, text=True, check=True)
    info = json.loads(res.stdout)
    dur = float(info.get("format", {}).get("duration", 0.0))
    has_audio = any(s.get("codec_type") == "audio" for s in info.get("streams", []))
    return dur, has_audio


def main() -> None:
    parser = argparse.ArgumentParser(
        description="Stitch pop-up card story video clips and/or Channel C flipbook stills via ffmpeg."
    )
    parser.add_argument("--output", "-o", required=True, help="Output .mp4 file path")
    parser.add_argument(
        "--clip", "-c", dest="sources", action=OrderedSourceAction, source_kind="clip",
        help="Input video clip path, optionally :trimStart or :trimStart:trimEnd (repeatable)"
    )
    parser.add_argument(
        "--still", "-s", dest="sources", action=OrderedSourceAction, source_kind="still",
        help="Input approved pop-up card still image, optionally :durationSec (default 4.0s, repeatable; Channel C)"
    )
    parser.add_argument(
        "--still-zoom", type=float, default=0.035,
        help="Subtle centered breathing zoom for --still pages, 0.0..0.08 (default: 0.035)"
    )
    parser.add_argument("--transition", choices=["flip", "cut"], default="flip")
    parser.add_argument("--transition-sec", type=float, default=0.75, help="Transition duration in seconds")
    parser.add_argument("--audio-mode", choices=["original", "bgm", "silent"], default="original")
    parser.add_argument("--bgm", default="", help="BGM audio/video file when --audio-mode bgm")
    parser.add_argument("--width", type=int, default=1280)
    parser.add_argument("--height", type=int, default=720)
    parser.add_argument("--fps", type=int, default=24)
    args = parser.parse_args()

    if not args.sources:
        sys.exit("Error: at least one --clip or --still is required.")

    check_ffmpeg()
    if args.audio_mode == "bgm" and not args.bgm:
        sys.exit("Error: --bgm is required when --audio-mode bgm.")

    still_zoom = max(0.0, min(0.08, args.still_zoom))

    # meta item: (kind, path, trim_start, eff_dur, has_audio)
    meta: list[tuple[str, str, float, float, bool]] = []
    for kind, raw in args.sources:
        if kind == "clip":
            p, t_start, t_end = parse_clip(raw)
            if not os.path.exists(p):
                sys.exit(f"Error: clip not found: {p}")
            full_dur, has_audio = probe_clip(p)
            eff_end = t_end if t_end > 0 else full_dur
            eff_dur = max(0.2, eff_end - t_start)
            meta.append(("clip", p, t_start, eff_dur, has_audio))
        else:
            p, dur = parse_still(raw)
            if not os.path.exists(p):
                sys.exit(f"Error: still image not found: {p}")
            meta.append(("still", p, 0.0, dur, False))

    any_clip_audio = any(m[4] for m in meta)
    effective_audio_mode = args.audio_mode
    if effective_audio_mode == "original" and not any_clip_audio:
        effective_audio_mode = "silent"

    cmd = ["ffmpeg", "-y"]
    for kind, p, t_start, eff_dur, _ in meta:
        if kind == "clip":
            if t_start > 0:
                cmd += ["-ss", f"{t_start:.3f}"]
            cmd += ["-t", f"{eff_dur:.3f}", "-i", p]
        else:
            cmd += ["-loop", "1", "-t", f"{eff_dur:.3f}", "-i", p]

    bgm_input_idx = None
    if effective_audio_mode == "bgm":
        bgm_input_idx = len(meta)
        cmd += ["-stream_loop", "-1", "-i", args.bgm]

    filters = []
    n = len(meta)
    for i, (kind, _, _, eff_dur, has_audio) in enumerate(meta):
        if kind == "still":
            frames = max(1, int(round(eff_dur * args.fps)))
            # Subtle centered breathing zoom ONLY (no horizontal Ken Burns pan)
            hi_w = args.width * 2
            hi_h = args.height * 2
            step = still_zoom / max(1, frames - 1)
            filters.append(
                f"[{i}:v]scale={hi_w}:{hi_h}:force_original_aspect_ratio=increase,"
                f"crop={hi_w}:{hi_h},"
                f"zoompan=z='min(1+{still_zoom:.4f},1+{step:.6f}*on)':"
                f"x='iw/2-(iw/zoom/2)':y='ih/2-(ih/zoom/2)':"
                f"d={frames}:s={args.width}x{args.height}:fps={args.fps},"
                f"format=yuv420p,setpts=PTS-STARTPTS[v{i}]"
            )
        else:
            filters.append(
                f"[{i}:v]scale={args.width}:{args.height}:force_original_aspect_ratio=decrease,"
                f"pad={args.width}:{args.height}:(ow-iw)/2:(oh-ih)/2,fps={args.fps},format=yuv420p,"
                f"setpts=PTS-STARTPTS[v{i}]"
            )

        if effective_audio_mode == "original":
            if has_audio:
                filters.append(
                    f"[{i}:a]aformat=sample_fmts=fltp:sample_rates=44100:channel_layouts=stereo,"
                    f"asetpts=PTS-STARTPTS[a{i}]"
                )
            else:
                filters.append(
                    f"anullsrc=r=44100:cl=stereo,atrim=duration={eff_dur:.3f}[a{i}]"
                )

    t_sec = args.transition_sec if args.transition == "flip" else 0.0
    if n == 1:
        v_out = "[v0]"
        total_dur = meta[0][3]
        a_out = "[a0]" if effective_audio_mode == "original" else None
    elif t_sec > 0:
        cur_v = "[v0]"
        cur_dur = meta[0][3]
        for i in range(1, n):
            offset = max(0.0, cur_dur - t_sec)
            next_v = f"[vx{i}]"
            filters.append(
                f"{cur_v}[v{i}]xfade=transition=slidedown:duration={t_sec:.3f}:offset={offset:.3f}{next_v}"
            )
            cur_v = next_v
            cur_dur = offset + meta[i][3]
        v_out = cur_v
        total_dur = cur_dur

        a_out = None
        if effective_audio_mode == "original":
            cur_a = "[a0]"
            for i in range(1, n):
                next_a = f"[ax{i}]"
                filters.append(
                    f"{cur_a}[a{i}]acrossfade=d={t_sec:.3f}:c1=tri:c2=tri{next_a}"
                )
                cur_a = next_a
            a_out = cur_a
    else:
        v_inputs = "".join(f"[v{i}]" for i in range(n))
        filters.append(f"{v_inputs}concat=n={n}:v=1:a=0[vcat]")
        v_out = "[vcat]"
        total_dur = sum(m[3] for m in meta)
        a_out = None
        if effective_audio_mode == "original":
            a_inputs = "".join(f"[a{i}]" for i in range(n))
            filters.append(f"{a_inputs}concat=n={n}:v=0:a=1[acat]")
            a_out = "[acat]"

    if effective_audio_mode == "bgm" and bgm_input_idx is not None:
        fade_out_start = max(0.0, total_dur - 1.5)
        filters.append(
            f"[{bgm_input_idx}:a]atrim=duration={total_dur:.3f},"
            f"afade=t=out:st={fade_out_start:.3f}:d=1.5[abgm]"
        )
        a_out = "[abgm]"
    elif effective_audio_mode == "original" and a_out is not None:
        fade_out_start = max(0.0, total_dur - 1.2)
        filters.append(f"{a_out}afade=t=out:st={fade_out_start:.3f}:d=1.2[afinal]")
        a_out = "[afinal]"

    Path(args.output).parent.mkdir(parents=True, exist_ok=True)
    cmd += ["-filter_complex", ";".join(filters), "-map", v_out]
    if a_out is not None:
        cmd += ["-map", a_out, "-c:a", "aac", "-b:a", "192k"]
    else:
        cmd += ["-an"]
    cmd += [
        "-c:v", "libx264", "-preset", "medium", "-crf", "18",
        "-pix_fmt", "yuv420p", "-movflags", "+faststart", args.output
    ]

    subprocess.run(cmd, check=True)
    print(f"SUCCESS: {args.output} ({total_dur:.2f}s, transition={args.transition}, audio={effective_audio_mode})")


if __name__ == "__main__":
    main()
