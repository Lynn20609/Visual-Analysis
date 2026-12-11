# Visual Analysis

This repository contains the code used to quantify visual characteristics of landscape scenes and examine their associations with post-exposure mental health and awe-related spiritual health. The Python code extracts features from image frames, and the R scripts analyze prepared participant-level data.

## Visual feature extraction

Run the Python script and notebook from the repository root, or set their input folders to absolute paths. Both examples use `frames/mountain`. Run each file separately for each landscape condition.

| File | What it does | Output |
| --- | --- | --- |
| [Low-level feature extraction](Visual%20analysis/Low_level_visual_characteristics.py) | Computes mean hue, saturation, and value, plus grayscale entropy, Fourier-spectrum magnitude, Canny edge count, and gray-level co-occurrence texture measures. | `low_level_visual_features.csv`, with one row per readable frame. |
| [High-level feature extraction](Visual%20analysis/High_level_visual_characteristics.ipynb) | Uses text prompts and Lang-SAM to segment visible elements such as vegetation, rocks, water, and sky. | `segmentation_results.csv`, with one row per frame and prompt. |

For low-level features, install NumPy, SciPy, OpenCV, scikit-image, and tqdm. Set `FRAME_DIR` in the script and run it from your terminal.

```sh
python "Visual analysis/Low_level_visual_characteristics.py"
```

For high-level features, use Jupyter with Lang-SAM v0.2.3, Pillow, and tqdm. Set `folder_path` and `text_prompts` in the notebook, then run all cells in order. For each frame and prompt, coverage is the sum of the predicted instance-mask areas divided by the frame area, expressed as a percentage. An overlapping pixel contributes once per mask that contains it. Both CSVs are written to their input frame folders.

## Statistical analysis

Start R in the repository root and load the corresponding study data into the R session before sourcing each script. Results are printed to the R console.

- [Regression analysis](Data%20analysis/regressions_analysis.R) runs the models for Tables 3–4 and the supplementary slope comparisons. Install the R package `car`, load `low_level_regression` with one row per participant, and run `source("Data analysis/regressions_analysis.R")`.
- [Mediation analysis](Data%20analysis/mediation_analysis.R) runs the analyses for Tables 5–6 and Figures 5–6. Install the R package `mediation`, place the PROCESS 4.3.1 R script in the working directory as `process.R`, and load `linear_regression_visual`. Set `x_name` to the focal visual characteristic and run `source("Data analysis/mediation_analysis.R")` once per characteristic. The script uses PROCESS Model 4 and 10,000 bootstrap resamples.

To reproduce the study results, supply the extracted frames, prepared participant-level datasets, and PROCESS script separately. The R scripts take prepared data in memory.
