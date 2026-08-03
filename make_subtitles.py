# Audio to Subtitles converter

from pathlib import Path
import whisper
from whisper.utils import get_writer

# run next 3 lines once

# import nltk
# nltk.download("punkt")  # download tokenizer models
# nltk.download("punkt_tab")


path_audio = "joined.m4a"
language = "ru"
output_format = "srt"

# list of models to run
# to my surprise, medium produce better result than large on audiobooks (en) and lectures (ru)
models = [
    # "tiny",
    # "base",
    # "small",
    "medium",
    # "large",
]


def audio_to_text(path_audio):
    """
    Convert audio to subtitles.
    (generate multipe .srt files if multiple models selected to run)
    """

    for m in models:
        print(f"\nUse model: {m}\n--------")
        model = whisper.load_model(m)

        path_txt = str(Path(path_audio).with_suffix(f".model-{m}.txt"))
        print(f"\n{path_audio} => {path_txt}")

        result = model.transcribe(
            path_audio, language=language, fp16=False, verbose=True
        )

        writer = get_writer(output_format, output_dir=".")
        writer(
            result,
            path_txt,  # pyright: ignore
            {"max_line_width": None, "max_line_count": None, "highlight_words": False},
        )


audio_to_text(path_audio)
