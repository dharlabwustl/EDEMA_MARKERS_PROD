#!/usr/bin/env bash
set -euo pipefail

if (( $# != 3 )); then
    echo "Usage: bash $0 ORIGINAL_NIFTI MASK_NIFTI OUTPUT_DIRECTORY" >&2
    exit 2
fi

script_dir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
python3 - "$script_dir" "$@" <<'PY'
import sys
from pathlib import Path
from tempfile import TemporaryDirectory

utility_dir, original, mask_file, output_directory = sys.argv[1:]
mask = Path(mask_file)
for path in (Path(original), mask):
    if not path.is_file():
        sys.exit(f"ERROR: File does not exist: {path}")
extension = next((ext for ext in (".nii.gz", ".nii") if mask.name.endswith(ext)), None)
if extension is None:
    sys.exit("ERROR: Mask filename must end in .nii or .nii.gz.")

sys.path.insert(0, utility_dir)
from utilities_simple_trimmed import match_and_flip_to_original_xy

output = Path(output_directory)
output.mkdir(parents=True, exist_ok=True)
destination = output / f"{mask.name[:-len(extension)]}_native_xy{extension}"
with TemporaryDirectory(dir=output) as staging:
    saved = match_and_flip_to_original_xy(original, str(mask), staging)
    Path(saved).replace(destination)
print(destination)
PY
