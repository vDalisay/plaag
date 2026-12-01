"""Generate a seamless 1024 px paper height field with oriented pulp fibres."""
from pathlib import Path
import numpy as np
from PIL import Image


def paper():
    rng = np.random.default_rng(1847)
    noise = rng.standard_normal((1024, 1024))
    spectrum = np.fft.rfft2(noise)
    y = np.fft.fftfreq(1024)[:, None]
    x = np.fft.rfftfreq(1024)

    def layer(length, width, skew):
        kernel = np.exp(-18 * (((x + skew * y) * length) ** 2 + (y * width) ** 2))
        field = np.fft.irfft2(spectrum * kernel, s=noise.shape)
        return (field - field.mean()) / field.std()

    fibres = layer(4, .7, .22) + .65 * layer(1, 5, -.32)
    field = .36 * fibres + .10 * layer(6, 6, 0) + .055 * layer(27, 25, 0) + .51 * noise
    pixels = np.clip(142 + 64 * field - 18 * np.maximum(-field, 0) ** 2, 0, 255)
    Image.fromarray(pixels.astype("uint8")).save(Path(__file__).resolve().parents[1] / "Assets/ink/textures/paper.png")


if __name__ == "__main__":
    paper()
