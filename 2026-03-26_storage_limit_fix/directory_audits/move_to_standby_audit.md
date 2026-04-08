# Storage Audit: `/n/groups/datta/tim_sainburg/projects/move_to_standby/`

**Date:** 2026-03-25
**Total size:** 5.3 TiB
**Owner:** Tim Sainburg (tis697, left lab recently)
**Context:** Folder is titled `move_to_standby` suggesting it was staged for archival, but lab members held off because Tim may still be finishing a preprint.

---

## Directory Structure

| Subdirectory | Size | Last Modified |
|---|---|---|
| `23-02-24-chronic-pipeline/` | 5.3 TB | Jan 2024 |
| `greg_analysis_3_22/` | 26 MB | Apr 2022 |

---

## Data Types Present

| Data Type | Size | Format | Description |
|---|---|---|---|
| Spike-sorted electrophysiology | **4.3 TB** | Binary ephys + Kilosort3/2.5 outputs | Cambridge Neurotech probes, 30kHz sampling |
| 2D/3D pose keypoints | **523 GB** | HDF5 (.h5) | MMPose predictions from 5 camera views, reconstructed into 3D |
| Video frame metadata | **108 GB** | CSV | Per-camera timestamp files for 5-camera sync (triplicated across 3 alignment versions) |
| Multi-camera calibration videos | **94 GB** | JPG frames | Calibration frames from 5 FLIR cameras |
| Keypoint-MoSeq outputs | **53 GB** | NPZ, PCA models, PDFs | Unsupervised behavioral syllable clustering |
| Pose model training data | **~180 GB** | JARVIS/DLC/SLEAP labeled datasets + images | Training data for keypoint detection networks |
| Camera calibration parameters | **~2 GB** | YAML | Intrinsic/extrinsic camera matrices |
| Ephys-video alignment | **28 MB** | Metadata | Cross-modal synchronization |

**Note:** Raw behavior videos are NOT in this folder. The pipeline references video stored elsewhere (path includes `starling_rec_backup`).

---

## Projects

### Project 1: Chronic Multi-Modal Recording Pipeline (5.3 TB)

**What it is:** A complete pipeline for simultaneous multi-camera 3D pose tracking + chronic electrophysiology in freely-behaving mice in a home cage.

**Animals:** 4 mice recorded April-August 2023:
- MUS_2304_00 (primary subject, 50+ recording sessions)
- MUS_2307_00
- MUS_2307_01
- MUS_2308_00

**Hardware:** 5 synchronized FLIR Blackfly cameras (60 fps), Cambridge Neurotech ASSY-236-P-1 probes (64-channel), ultrasonic microphones, Fed3 feeders, Arduino/RPi control stack.

**Processing pipeline:**
```
Raw Video (stored externally)
  -> MMPose 2D keypoint inference (523 GB output)
  -> Calibrated 3D reconstruction
  -> Keypoint-MoSeq dimensionality reduction + behavioral syllable clustering (53 GB)

Raw Ephys
  -> SpikeInterface preprocessing
  -> Kilosort3/2.5 spike sorting (4.3 TB output)
  -> Cross-modal alignment with behavior video
```

**Last activity:** Scripts and notebooks show active work through early 2024 (January-April 2024).

### Project 2: Greg's Piriform Cortex Analysis (26 MB)

**What it is:** Analysis of someone named Greg's electrophysiology recordings from piriform cortex using Neuropixels probes, plus validation with synthetic MEArec data from someone named Alessio.

**Analysis:** Spike extraction -> localization -> drift correction -> nearest-neighbor graphs -> UMAP -> clustering.

**Raw data stored elsewhere:** `/n/groups/datta/tim_sainburg/datasets/guitchounts_2_22/`

**Last activity:** April 2022. Clearly older, likely completed work.

---

## Scientific Purpose Assessment

**This appears to be a methods/pipeline development project, not a hypothesis-driven experiment.** Key evidence:

- **No genotype comparisons.** All animals appear to be standard C57 mice (some BALB/c used only for training pose models). No Cre lines, knockouts, transgenics, or genetic manipulations.
- **No drug or manipulation conditions.** No references to optogenetics, DREADDs, CNO, saline/vehicle controls, or any pharmacological manipulation.
- **No group structure.** The 4 animals are not organized into experimental vs. control groups. They appear to be successive iterations of the same recording setup.
- **The README describes hardware and methods** (camera specs, probe types, acquisition software), not a scientific question.
- **The Keypoint-MoSeq analysis** (the main analytical endpoint) fits 100 behavioral syllable states from continuous pose data — consistent with a methods demonstration.
- **Paired spike sorting across days** ("merge units over days") — consistent with demonstrating chronic recording stability.

**Best guess:** This supports a preprint about a new chronic recording platform that combines multi-camera 3D pose tracking with chronic electrophysiology, demonstrating the pipeline's ability to capture neural-behavioral correlations during naturalistic behavior over days/weeks. The contribution would be the method itself.

---

## Recommendation

If Tim's preprint involves a **new chronic recording method** or **combining Keypoint-MoSeq with chronic electrophysiology**, this is almost certainly the supporting data. If his preprint is about a specific biological finding (e.g., a particular circuit or behavior), this data alone likely doesn't support that — there are no experimental manipulations here, and a separate analysis project would be expected.

The `greg_analysis_3_22/` folder (26 MB) is old and small — safe to archive regardless.

The bulk of the 5.3 TB is **processed/derived data** (spike sorting outputs, keypoint predictions), not irreplaceable raw recordings. The raw videos appear to be stored elsewhere. In principle, the processed data could be regenerated from raw data if the pipeline code is preserved, though this would require substantial compute time.
