KICAD_VERSION=8.0.1
IBOM_VERSION=v2.9.0

set -e

PACKAGE_NAME=outputs_archive
PACKAGE_VERSION=latest

git config --global --add safe.directory $(pwd)

# Generate a SHA-256 hash of the project source files
hash_project() {
  # https://stackoverflow.com/a/56918477/6048075
  git ls-files "$1" | xargs sha256sum | sha256sum | cut -d" " -f1
}


# Download the package contents from the last job, if available
(python3 -c "from urllib.request import urlretrieve;urlretrieve(f'https://git.ece.iastate.edu/api/v4/projects/$CI_PROJECT_ID/packages/generic/$PACKAGE_NAME/$PACKAGE_VERSION/Outputs.zip?job_token=$CI_JOB_TOKEN', 'Outputs.zip')" && unzip Outputs.zip) >/dev/null 2>/dev/null || echo "Prior version not found"

# Delete old outputs for this ref
OUTPUT_DIR="Outputs/$CI_COMMIT_REF_NAME"
rm -rf "$OUTPUT_DIR"
mkdir -p "$OUTPUT_DIR"

# Find all project directories which contain a .kicad_pro file
PROJECTS=$(find . -name "*.kicad_pro" -and ! -name "Template.kicad_pro" -exec dirname {} \;)


if [ -d Outputs ]; then
  
  # Remove project versions from deleted branches and tags
  VALID_REFS="$(git ls-remote --refs 2>/dev/null | cut -f 2 | cut -f 3 -d /)"

  IFS=$'\n'
  for i in $(ls -1 Outputs); do
    if [ -d Outputs/"$i" ] && ! (echo "$VALID_REFS" | grep "$(basename "$i")") >/dev/null; then
      echo "Deleting $i"
      rm -rf Outputs/"$i"
    fi
  done
  unset IFS


  # Fetch hashes of all existing project versions
  PROJECT_HASHES=$(find Outputs -name "project_hash" -exec cat {} \;)


  # Remove projects for which the hash already exists. We do not need to regenerate those.
  echo "Existing hashes: $PROJECT_HASHES"

  IFS=$'\n'
  for i in $PROJECTS; do
    PROJECT_HASH=$(hash_project "$i")
  
    echo "Checking hash of $i = $PROJECT_HASH"
    # If the hash already exists, remove that project from the list
    if (echo "$PROJECT_HASHES" | grep $PROJECT_HASH >/dev/null); then
      echo "Hashes same"
      PROJECTS="$(echo "$PROJECTS" | grep -v "$i" || echo -n)"
    fi
  done
  unset IFS
fi



if [ "x$PROJECTS" = "x" ]; then
  echo "No projects to generate. Done."
  python3 cicd/generate_index.py
  mv Outputs public
  exit 0
else
  echo "Projects to generate: " $PROJECTS
fi





# Grab some missing dependencies

# Grab Kicad scripts missing in docker container
python3 -c "from urllib.request import urlretrieve; urlretrieve('https://gitlab.com/kicad/code/kicad/-/raw/$KICAD_VERSION/eeschema/python_scripts/bom_csv_grouped_by_value.py?ref_type=tags', 'bom_csv_grouped_by_value.py')"
python3 -c "from urllib.request import urlretrieve; urlretrieve('https://gitlab.com/kicad/code/kicad/-/raw/$KICAD_VERSION/eeschema/python_scripts/kicad_netlist_reader.py?ref_type=tags', 'kicad_netlist_reader.py')"
python3 -c "from urllib.request import urlretrieve; urlretrieve('https://gitlab.com/kicad/code/kicad/-/raw/$KICAD_VERSION/eeschema/python_scripts/kicad_utils.py?ref_type=tags', 'kicad_utils.py')"

# Grab HTML BOM plugin
python3 -c "from urllib.request import urlretrieve; urlretrieve('https://github.com/openscopeproject/InteractiveHtmlBom/releases/download/$IBOM_VERSION/InteractiveHtmlBom.zip', 'InteractiveHtmlBom.zip')"
rm -rf plugins
mkdir -p plugins
unzip InteractiveHtmlBom.zip >/dev/null
mv InteractiveHtmlBom plugins/org_openscopeproject_InteractiveHtmlBom/

export KICAD_PLUGINS=$(pwd)
export KICAD_THIRDPARTY=$(pwd)


# Generate all outputs
IFS=$'\n'
for i in $PROJECTS; do
  echo -e "\n\n****** GENERATING OUTPUTS FOR $i ******\n\n"
  
  # Generate the project hash before creating the Outputs folder
  HASH=$(hash_project "$i")
  
  ./generate_outputs.sh "$i"
  echo $HASH > "$i/Outputs/project_hash"
  
  rm "$i/Outputs/$(basename "$i")-bom.xml"
  cp "$i/README.md" "$i/Outputs/"
  
  zip -r "$i/Outputs/$(basename "$i")-src.zip" "$i" -x "$i/Outputs/" "$i/Outputs/*" "$i/Gerbers/" "$i/Gerbers/*" @
  ls Outputs
  ls Outputs/master
  echo cp -R "$i/Outputs" "$OUTPUT_DIR/$(basename "$i")"
  cp -R "$i/Outputs" "$OUTPUT_DIR/$(basename "$i")"
done
unset IFS

python3 cicd/generate_index.py

# Archive the Outputs folder
zip -r Outputs.zip Outputs

# Move the Outputs folder to public for Gitlab pages
mv Outputs public

# Upload Outputs, deleting old versions if needed
python3 <<EOF
import json
from urllib.request import urlopen, urlretrieve, Request

def delete_if_exists():
  with urlopen('https://git.ece.iastate.edu/api/v4/projects/$CI_PROJECT_ID/packages?job_token=$CI_JOB_TOKEN&package_name=$PACKAGE_NAME') as f:
    raw = str(f.read(), encoding='utf-8')
    print(raw)
    if raw == '[]':
      return

    id = json.loads(raw)[0]['id']
    
  # Delete the package
  with urlopen(Request(f'https://git.ece.iastate.edu/api/v4/projects/$CI_PROJECT_ID/packages/{id}?job_token=$CI_JOB_TOKEN', method='DELETE')) as f:
    print(f.read())

delete_if_exists()

# Upload the new package
with open('Outputs.zip', 'rb') as f:
  data = f.read()

with urlopen(Request(f'https://git.ece.iastate.edu/api/v4/projects/$CI_PROJECT_ID/packages/generic/$PACKAGE_NAME/$PACKAGE_VERSION/Outputs.zip?job_token=$CI_JOB_TOKEN', data=data, method='PUT')) as f:
  print(f.read())
EOF