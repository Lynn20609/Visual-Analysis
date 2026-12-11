"""Extract frame-level visual features for one landscape condition."""

import csv
from concurrent.futures import ThreadPoolExecutor
from pathlib import Path

import cv2
import numpy as np
from scipy.fft import fft2, fftshift
from skimage.feature import graycomatrix, graycoprops
from tqdm import tqdm

# Set the folder containing the extracted frames for one condition.
FRAME_DIR = Path("frames/mountain")
OUTPUT_CSV = FRAME_DIR / "low_level_visual_features.csv"

GLCM_PROPERTIES = ["contrast", "dissimilarity", "homogeneity", "energy", "correlation"]


def process_image(file_path):
    image = cv2.imread(str(file_path))
    if image is None:
        print(f"Could not read {file_path.name}; skipping.")
        return None

    gray = cv2.cvtColor(image, cv2.COLOR_BGR2GRAY)
    hsv = cv2.cvtColor(image, cv2.COLOR_BGR2HSV)
    hue, saturation, value = cv2.mean(hsv)[:3]

    # Shannon entropy of the 256-bin grayscale histogram (bits).
    hist = cv2.calcHist([gray], [0], None, [256], [0, 256])
    hist /= hist.sum()
    entropy = -np.sum(hist * np.log2(hist + np.finfo(float).eps))

    # Mean magnitude of the 2D Fourier spectrum, including the DC component.
    spectrum = fftshift(fft2(gray))
    spatial_frequency = np.abs(spectrum).sum() / gray.size

    # Number of edge pixels detected by Canny at thresholds 10 and 20.
    edge_count = np.count_nonzero(cv2.Canny(gray, 10, 20))

    # Grayscale co-occurrence matrix for horizontal neighbors one pixel apart.
    glcm = graycomatrix(gray, distances=[1], angles=[0], levels=256,
                        symmetric=True, normed=True)
    texture = [graycoprops(glcm, prop)[0, 0] for prop in GLCM_PROPERTIES]
    return [file_path.name, hue, saturation, value, entropy, spatial_frequency,
            edge_count, *texture]


def main():
    extensions = {".png", ".jpg", ".jpeg"}
    frames = sorted(p for p in FRAME_DIR.iterdir() if p.is_file() and p.suffix.lower() in extensions)
    if not frames:
        raise FileNotFoundError(f"No image frames found in {FRAME_DIR}")

    with ThreadPoolExecutor() as pool:
        rows = list(tqdm(pool.map(process_image, frames), total=len(frames), desc="Frames"))

    # Raw frame-level values, before normalization across conditions.
    with OUTPUT_CSV.open("w", newline="", encoding="utf-8") as file:
        writer = csv.writer(file)
        writer.writerow(["image", "Hue", "Saturation", "Value", "entropy",
                         "spatial_frequency", "edge_count", *GLCM_PROPERTIES])
        writer.writerows(row for row in rows if row is not None)
    print(f"Saved {OUTPUT_CSV}")


if __name__ == "__main__":
    main()
