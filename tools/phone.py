#!/usr/bin/env python3
"""Half a minute of a build for the owner's phone, cut from the PC's films of it.

    python3 tools/phone.py crypt 1075 \\
        66-next-crypt-1-film.mp4@16-28 "New: his steps are as long as a man's" \\
        66-next-crypt-1-film.mp4@30-46 "A fight like any other"

What is new comes first, then an ordinary moment. Each part is a film, its seconds, and the words that stand
in the picture for its first three seconds. It writes <project>/rivet/games/films/crypt-1075.mp4, and beside it
crypt-1075.jpg, a picture every two seconds: look at it before you send the film.

The film is wide, as the game is played on a phone too. It has the game's sound as it was, and is under 20 MB.
It is refused when a part is of another build, silent or black, when the picture stands still, and when it is
shorter than 20 or longer than 35 seconds. Nothing is written then.
"""
import re
import shutil
import subprocess
import sys
import tempfile
from pathlib import Path

PROJECT = Path("/mnt/project-files")
GAMES = PROJECT / "rivet/games"
MACHINE = PROJECT / "rivet/overhaul/trials/play-machine"
FONT = "/usr/share/fonts/truetype/dejavu/DejaVuSans-Bold.ttf"
WIDEST, RATE = 1920, 30
LEAST, MOST, MEGABYTES = 20, 35, 20


def said(*command):
    """What a program said on both its outputs. It ends us when the program fails."""
    ran = subprocess.run([str(part) for part in command], capture_output=True, text=True)
    if ran.returncode != 0:
        sys.exit(f"{command[0]} failed:\n{ran.stderr[-1500:]}")
    return ran.stdout + ran.stderr


def found(name):
    """A film by its path, or by its name among the PC's results, moved away or not."""
    for path in (Path(name), PROJECT / name):
        if path.is_file():
            return path
    for path in (MACHINE / "done").glob(f"*/{name}"):
        return path
    sys.exit(f"There is no film {name}, neither at the top of {PROJECT} nor in {MACHINE / 'done'}.")


def place_of(film):
    """The place that a film's request names: the request whose name the film's begins with."""
    asked = [path for folder in ("queue", "done", "wave-1") for path in (MACHINE / folder).glob("**/*.md")
             if film.name.startswith(path.stem + "-")]
    if not asked:
        return None
    text = max(asked, key=lambda path: len(path.stem)).read_text()
    place = re.search(r"^Place:\s*(\S+)", text, re.M)
    return Path(place[1]).name if place else None


def facts(film):
    """How wide and high a film is, how long, and whether it has sound."""
    told = said("ffprobe", "-v", "error", "-show_entries", "stream=codec_type,width,height:format=duration",
                "-of", "default=nw=1", film)
    number = {key: float(value) for key, value in re.findall(r"(width|height|duration)=([\d.]+)", told)}
    return int(number["width"]), int(number["height"]), number["duration"], "codec_type=audio" in told


def main():
    if len(sys.argv) < 5 or len(sys.argv) % 2 == 0:
        sys.exit(__doc__)
    game, version = sys.argv[1:3]
    build = f"{game}-{version}.rbxl"
    if not (GAMES / build).is_file():
        sys.exit(f"There is no build {GAMES / build}.")

    wrong, parts = [], []
    for asked, words in zip(sys.argv[3::2], sys.argv[4::2]):
        cut = re.fullmatch(r"(.+)@([\d.]+)-([\d.]+)", asked)
        if not cut:
            sys.exit(f"{asked}: a part is written film.mp4@16-28, with its first and last second.")
        film, first, last = found(cut[1]), float(cut[2]), float(cut[3])
        width, height, long, sound = facts(film)
        place = place_of(film)
        if place is None:
            print(f"{film.name}: no request names its place, so see to it yourself that it shows {build}.")
        elif place != build:
            wrong.append(f"{film.name} shows {place}, not {build}.")
        if not first < last <= long + 0.1:
            sys.exit(f"{asked}: the film has {long:.1f} seconds.")
        if not sound:
            wrong.append(f"{film.name} has no sound.")
        if width < 1280 or height < 600:
            print(f"{film.name} is only {width} by {height}: it will look soft.")
        parts.append((film, first, last - first, words, width, height, sound))

    whole = sum(part[2] for part in parts)
    if not LEAST <= whole <= MOST:
        wrong.append(f"It has {whole:.0f} seconds. It should have about 30: from {LEAST} to {MOST}.")
    if wrong:
        sys.exit("\n".join(wrong))

    wide = min(WIDEST, max(part[4] for part in parts)) // 2 * 2
    high = max(round(part[5] * wide / part[4]) for part in parts) // 2 * 2
    with tempfile.TemporaryDirectory() as kept:
        kept = Path(kept)
        command, steps = ["ffmpeg", "-y", "-hide_banner"], []
        for at, (film, first, long, words, *_) in enumerate(parts):
            command += ["-ss", first, "-t", long, "-i", film]
            (kept / f"{at}.txt").write_text(words)
            steps.append(
                f"[{at}:v]fps={RATE},scale={wide}:{high}:force_original_aspect_ratio=decrease:flags=lanczos,"
                f"pad={wide}:{high}:-1:-1,setsar=1,drawtext=fontfile={FONT}:textfile={kept}/{at}.txt:"
                f"expansion=none:fontsize={wide // 42}:fontcolor=white:box=1:boxcolor=black@0.6:boxborderw={wide // 100}:"
                f"x=(w-tw)/2:y=h*0.8:enable='lt(t,3)',format=yuv420p[v{at}];"
                f"[{at}:a]aresample=48000,aformat=channel_layouts=stereo,apad,atrim=0:{long},"
                f"afade=t=in:d=0.03,afade=t=out:st={long - 0.03}:d=0.03[a{at}]")
        joined = "".join(f"[v{at}][a{at}]" for at in range(len(parts)))
        steps.append(f"{joined}concat=n={len(parts)}:v=1:a=1[v][a]")
        film = kept / "film.mp4"
        # 4 Mbit a second at most: 35 seconds are 18 MB. A phone plays H.264 in yuv420p, and faststart lets it
        # begin before the whole file is there.
        said(*command, "-filter_complex", ";".join(steps), "-map", "[v]", "-map", "[a]",
             "-c:v", "libx264", "-preset", "medium", "-crf", 20, "-maxrate", "4M", "-bufsize", "8M",
             "-c:a", "aac", "-b:a", "160k", "-movflags", "+faststart", film)

        begun = 0
        for part in parts:
            # Asked of each part, so that a loud one doesn't hide a silent one.
            told = said("ffmpeg", "-hide_banner", "-ss", begun, "-t", part[2], "-i", film, "-vf",
                        "scale=640:-2,blackdetect=d=0.5:pix_th=0.06,freezedetect=n=0.0005:d=2",
                        "-af", "volumedetect", "-f", "null", "-")
            where = f"{part[0].name} from second {part[1]:g}"
            loudest = float(re.search(r"max_volume: (-?[\d.]+|-inf) dB", told)[1])
            if loudest < -50:
                wrong.append(f"{where}: one hears nothing, its loudest sound is {loudest:g} dB.")
            for black in re.findall(r"black_start:([\d.]+)", told):
                wrong.append(f"{where}: it is black after {float(black):.1f} seconds.")
            for still in re.findall(r"freeze_start: ([\d.]+)", told):
                wrong.append(f"{where}: the picture stands still after {float(still):.1f} seconds.")
            begun += part[2]
        size = film.stat().st_size / 1e6
        if size >= MEGABYTES:
            wrong.append(f"It has {size:.1f} MB, and a phone's file may have {MEGABYTES}.")
        if wrong:
            sys.exit("\n".join(wrong))

        across = 4
        down = -(-int(whole / 2) // across)
        said("ffmpeg", "-y", "-i", film, "-vf", f"fps=1/2,scale=640:-2,tile={across}x{down}", "-frames:v", 1,
             "-q:v", 3, kept / "seen.jpg")
        into = GAMES / "films"
        into.mkdir(exist_ok=True)
        shutil.copyfile(film, into / f"{game}-{version}.mp4")
        shutil.copyfile(kept / "seen.jpg", into / f"{game}-{version}.jpg")
    print(f"{into / f'{game}-{version}.mp4'}: {whole:.0f} seconds, {wide} by {high}, {size:.1f} MB")
    print(f"Look at {into / f'{game}-{version}.jpg'} before it goes out.")


if __name__ == "__main__":
    main()
