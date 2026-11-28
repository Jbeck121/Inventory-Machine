# Demo Package

This folder holds what the presentation needs. It holds no personal
photos. The pipeline creates those at run time.

| Path | Holds |
|---|---|
| `qr/location_label.png` | One printed label: 62 x 29 mm, a QR code plus the location name |
| `qr/label_sheet.png` | US Letter sheet with every location label on it, print at 100% |
| `erd/ER_Diagram_COSC_640.svg` | Entity-Relationship Diagram for the slides |
| `queries.sql` | The SQL shown during the demo |
| `../../README.md` | Project overview |
| `../../SETUP.md` | Install and run steps |
| `../../plan.md` | Design document |

## What the demo shows

The demo runs the pipeline on a small photo set. It then opens the web
app and runs SQL queries against the result. Each step shows a part of
the system that a flat spreadsheet cannot do.

## Before the demo

1. Pull the models. `Ollama_Setup.md` covers this. The pipeline needs
   `minicpm-v4.5` and `qwen3-embedding:0.6b`. The fallback model
   `minicpm-v4.6` is optional. Pull it only if `minicpm-v4.5` does not
   fit in your GPU memory.
2. Install the package and create `config.ini`. See `SETUP.md`,
   sections 2 and 3.
3. Confirm the test suite passes:

   ```sh
   pytest tests/
   ```

## Run the demo

### 1. Put photos in the input folder

Make one subfolder per location. The folder path becomes the location
name.

```text
inventory_input/
    demo_shelf_a/   10 photos
    demo_drawer_b/  10 photos
    demo_bin_c/     10 photos
```

The folder names above are made up for the demo. The photos are not in
this repository. Use your own photos, or use
`web_ui_test_scripts/seed_test_data.py` to load fake rows without
photos.

### 2. Run the pipeline

```sh
python -m inventory_machine.pipeline
```

The pipeline prints a summary. The run that built this demo set took
about 75 seconds for 29 photos on a 12 GB GPU:

```text
{'processed': 29, 'failed': 1, 'skipped': 0, 'cluster_count': 4, 'label_count': 3, 'run_id': 1}
```

One photo failed. It is corrupt at the source; see "One known bad
input" below. After that photo was replaced, a second run stored the
replacement and skipped everything else:

```text
{'processed': 1, 'failed': 0, 'skipped': 29, 'cluster_count': 2, 'label_count': 3, 'run_id': 2}
```

Run the pipeline again yourself. It skips every photo that it already
stored. This shows the deduplication check.

### 3. Open the web app

```sh
python web-ui/app.py
```

Open `http://localhost:5050`.

### 4. Show these pages, in this order

1. **Home page.** Lists all items with tags and confidence.
2. **Search.** Type `moss`. The list narrows to the matching items.
3. **Filter by location.** Pick one demo location. The list shows only
   that location.
4. **Filter by cluster.** Pick one cluster. The list shows only that
   group.
5. **Location page.** Click a location link, or open the URL inside a
   QR label (`/location/<id>`).
6. **Item page.** Click one item to show its full record.
7. **Scan page.** Open `/scan`. The browser camera reads a printed
   label and opens its location page.

### 5. Run the queries

```sh
sqlite3 inventory.db < demo/queries.sql
```

Each query prints a different report. The header comment in that file
says what each query shows.

### 6. Print the labels

`qr/label_sheet.png` is ready to print at 100% scale. Cut along the
label edges. Each label goes on the container that the location names.

## Measured result of the current demo set

These numbers come from the 30-photo run in this repository. Your run
will differ.

| Measure | Value |
|---|---|
| Items | 30 |
| Images | 30 |
| Tags | 193 |
| Item-tag links | 340 |
| Locations | 3 |
| Clusters | 2 (`Forest Elements` 28, `Automotive and Aviation` 2) |
| QR labels | 3, one per location |
| Confidence range | 0.791 to 0.875, all flagged `ok` |

## Limits of this demo set

State these points if a reviewer asks. The data set is small, and the
photos are similar to each other.

- **One large cluster.** HDBSCAN puts 28 of 30 items in one cluster.
  The photos are all outdoor nature shots, so this result is correct
  for the data. A mixed photo set makes the cluster report stronger.
- **No low-confidence items.** Every score is above the 0.5 threshold.
  The `confidence=low` filter shows nothing with this set.
- **Cluster counts change between runs.** The pipeline rebuilds the
  clusters from all items on each run. A cluster count from one run is
  not a stable figure.
- **Locations are invented.** The folder names `demo_shelf_a`,
  `demo_drawer_b`, and `demo_bin_c` mark storage places that exist only
  for this demo.

## One known bad input

One photo in the source set, `20190216_103536.jpg`, is corrupt. The
image library reports `broken data stream when reading image file`. The
pipeline logs the error and continues. It does not stop the run.
