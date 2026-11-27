from pathlib import PurePosixPath


def draw_title(data):
    cwd = data["tab"].active_wd
    return PurePosixPath(cwd).name or data["title"]
