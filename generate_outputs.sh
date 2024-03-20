#!/bin/sh

# VARIABLES:
# KICAD_CLI - path to kicad-cli
# KICAD_PLUGINS - path to kicad builtin eeschema plugins (contains bom_csv_grouped_by_value.py)
# KICAD_THIRDPARTY - path to kicad thirdparty folder (contains plugins/org_openscopeproject_InteractiveHtmlBom)

# Must have Interactive HTML Bom plugin installed

set -e

PROJECT_DIR="$1"
if [ "x$PROJECT_DIR" = "x" ]; then
  echo "Usage: $0 <project_dir>"
  exit 1
fi

OUTPUT_DIR="$PROJECT_DIR/Outputs"
GERBER_DIR="$PROJECT_DIR/Gerbers"
rm -rf "$OUTPUT_DIR" "$GERBER_DIR"
mkdir -p "$OUTPUT_DIR" "$GERBER_DIR"

FILE_PREFIX="$PROJECT_DIR/$(basename "$PROJECT_DIR")"
OUTPUT_PREFIX="$OUTPUT_DIR/$(basename "$PROJECT_DIR")"





if [ "x$KICAD_CLI" = "x" ] || ! "$KICAD_CLI" -v 2>/dev/null >/dev/null; then
  KICAD_CLI=kicad-cli

  if ! "$KICAD_CLI" -v 2>/dev/null >/dev/null; then
    KICAD_CLI=/Applications/kicad/KiCad.app/Contents/MacOS/kicad-cli

    if ! "$KICAD_CLI" -v 2>/dev/null >/dev/null; then
      KICAD_CLI=windows-path-to-kicad-cli

      if ! "$KICAD_CLI" -v 2>/dev/null >/dev/null; then
        echo "Error: Could not find kicad-cli."
        echo "Please set KICAD_CLI variable to the path to the kicad-cli executable"
        exit 1
      fi
    fi
  fi
fi

# 7.0 or 8.0
KICAD_VERSION=$("$KICAD_CLI" -v | cut -f 1,2 -d .)



echo $KICAD_PLUGINS
if [ "x$KICAD_PLUGINS" = "x" ] || [ ! -f "$KICAD_PLUGINS/bom_csv_grouped_by_value.py" ]; then
  KICAD_PLUGINS=/Applications/KiCad/KiCad.app/Contents/SharedSupport/plugins
  
  if [ ! -f "$KICAD_PLUGINS/bom_csv_grouped_by_value.py" ]; then
    KICAD_PLUGINS=/usr/share/kicad/plugins
  
    if [ ! -f "$KICAD_PLUGINS/bom_csv_grouped_by_value.py" ]; then
      echo "Error: Could not find the KiCad plugin dir with bom_csv_grouped_by_value.py."
      echo "Please set KICAD_PLUGINS variable to the path to the kicad builtin plugins"
      exit 1
    fi
  fi
fi

BOM_CSV_PY="$KICAD_PLUGINS/bom_csv_grouped_by_value.py"




if [ "x$KICAD_THIRDPARTY" = "x" ] || [ ! -d "$KICAD_THIRDPARTY/plugins/org_openscopeproject_InteractiveHtmlBom" ]; then
  KICAD_THIRDPARTY=~/Documents/KiCad/$KICAD_VERSION/3rdparty
  
  if [ ! -d "$KICAD_THIRDPARTY/plugins/org_openscopeproject_InteractiveHtmlBom" ]; then
    KICAD_THIRDPARTY=~/.local/share/kicad/$KICAD_VERSION/3rdparty
  
    if [ ! -d "$KICAD_THIRDPARTY/plugins/org_openscopeproject_InteractiveHtmlBom" ]; then
      echo "Error: Could not find the KiCad thirdparty folder with plugins/org_openscopeproject_InteractiveHtmlBom."
      echo "Please ensure the Interactive HTML Bom plugin is installed or"
      echo "set KICAD_THIRDPARTY variable to the path to the kicad 3rdparty folder"
      exit 1
    fi
  fi
fi

IBOM_PY="$KICAD_THIRDPARTY/plugins/org_openscopeproject_InteractiveHtmlBom/generate_interactive_bom.py"




if [ "x$KICAD_PYTHON" = "x" ] || ! $KICAD_PYTHON -c "import pcbnew" 2>/dev/null; then
  KICAD_PYTHON=python3

  if ! $KICAD_PYTHON -c "import pcbnew" 2>/dev/null; then
    KICAD_PYTHON=/Applications/KiCad/KiCad.app/Contents/Frameworks/Python.framework/Versions/Current/bin/python3

    if ! $KICAD_PYTHON -c "import pcbnew" 2>/dev/null; then
      KICAD_PYTHON=windows-path-to-kicad-python

      if ! $KICAD_PYTHON -c "import pcbnew" 2>/dev/null; then
        echo "Error: Could not find a python with kicad libraries."
        echo "Please set KICAD_PYTHON variable to the path to the kicad python executable"
        exit 1
      fi
    fi
  fi
fi

echo "---- CONFIGURATION ----"
echo ""
echo "Found kicad-cli at $KICAD_CLI"
echo "Found BOM generation python script at $BOM_CSV_PY"
echo "Found HTML BOM generation python script at $IBOM_PY"
echo "Found kicad python at $KICAD_PYTHON"
echo "Exporting project at $PROJECT_DIR"
echo "File prefix is $FILE_PREFIX"
echo ""
echo "----"
echo ""


# Generate PDF Schematic
"$KICAD_CLI" sch export pdf "$FILE_PREFIX.kicad_sch" -o "$OUTPUT_PREFIX-sch.pdf"

# Generate XML BOM
"$KICAD_CLI" sch export python-bom "$FILE_PREFIX.kicad_sch" -o "$OUTPUT_PREFIX-bom.xml"

# Generate CSV BOM for Digikey
export INTERACTIVE_HTML_BOM_NO_DISPLAY=1
"$KICAD_PYTHON" "$BOM_CSV_PY" "$OUTPUT_PREFIX-bom.xml" "$(pwd)/$OUTPUT_PREFIX-bom.csv"

# Generate HTML BOM
"$KICAD_PYTHON" "$IBOM_PY" "$FILE_PREFIX.kicad_pcb" --no-browser --checkboxes Placed --dest-dir "Outputs" --name-format "%f-bom" --include-nets  --include-tracks --extra-data-file "$OUTPUT_PREFIX-bom.xml" --highlight-pin1 selected --show-fields "Value,Digikey" --group-fields "Value,Digikey"

# Generate Gerber files
"$KICAD_CLI" pcb export gerbers "$FILE_PREFIX.kicad_pcb" -o "$GERBER_DIR/" --no-protel-ext -l "F.Cu,B.Cu,B.Paste,F.Paste,B.SilkS,F.SilkS,B.Mask,F.Mask,Edge.Cuts"

# Generate Drill files
"$KICAD_CLI" pcb export drill "$FILE_PREFIX.kicad_pcb" -o "$GERBER_DIR/" --excellon-separate-th --generate-map --map-format gerberx2

# Compress Gerber files
zip -r - "$GERBER_DIR" > "$OUTPUT_PREFIX-gerbers.zip" 2>/dev/null

# Generate 3D model wrl
"$KICAD_CLI" pcb export vrml "$FILE_PREFIX.kicad_pcb" -o "$OUTPUT_PREFIX-model.wrl"

# Generate PCB Layout PDF
"$KICAD_CLI" pcb export pdf "$FILE_PREFIX.kicad_pcb" -o "$OUTPUT_PREFIX-pcb.pdf" -l "F.Cu,B.Cu"