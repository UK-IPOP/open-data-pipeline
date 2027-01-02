#! /bin/bash

set -euo pipefail

# This script prepares the data release.

mkdir -p assets

# echo "Creating zip of reports..."
# recurisve, verbose, highly compressed
# zip -rv9 assets/reports.zip reports/*.html

echo "Creating zip of data sets..."
# Only zip generated source output directories defined in config.json
# (matches analyze.py: data/<source.name.replace(" ", "_")>), skipping
# checked-in input directories such as data/pima_county/ and data/spatial/.
source_names=$(jq -er '.sources[].name | gsub(" "; "_")' config.json)
while IFS= read -r source_name; do
    folder="data/${source_name}/"
    if [ -d "$folder" ]; then
        echo "Processing $folder ..."
        zip -rv9 "assets/${source_name}.zip" "$folder"
    else
        echo "Warning: expected output directory $folder not found, skipping" >&2
    fi
done <<< "$source_names"

echo "Copying spatial join form csv files to assets"
cp data/*_wide_form.csv assets/

echo "Copying extracted drug output csv file to assets"
cp data/drug_output.csv assets/

