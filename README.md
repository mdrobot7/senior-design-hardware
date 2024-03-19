# ISU Chip Fab Hardware Projects

Generated Outputs: https://git-pages.ece.iastate.edu/isu-chip-fab/hardware/

These are all made using KiCAD 7+.

## Creating a new project

DO NOT OPEN the template project in KiCAD or commit updates to it.

Instead, duplicate the Template folder and rename the folder 
and the Template.* files inside to the new project name.

Delete this file in the new project and open it.

Note: The "meta" key has been deleted in kicad_pro file which will be put back on save.


## Generating Outputs

Output generation is configured on CICD. Every commit, new outputs are generated (if possible).
The latest branch and tags are saved and available at https://git-pages.ece.iastate.edu/isu-chip-fab/hardware/

If you wish to generate these locally, the preferred method of generating output files is the `generate_outputs.sh` shell script. Use a `sh`-compatible terminal (Git Bash should work on Windows), and run `./generate_outputs.sh SevenSegPmod`. This will generate all the files listed below. You will need to install the Interactive HTML Bom plugin:

1) Get to the project window, you may need to close the SCH and PCB files
2) Open the `Plugin and Content Manager` tool
3) Find the `Interactive HTML Bom` plugin and install it

---

If you wish to do any of this manually via the GUI:

### Generating Gerber files

1) Open the PCB file, and click `File > Fabrication Outputs > Gerbers`.
2) Make sure the `Output Directory` is `Gerber/`
3) With the defaults selected, click Plot
4) Click `Generate Drill Files...`
5) With the defaults selected, click `Generate Drill File` and `Generate Map File`
6) Find the Gerber folder and create a Zip archive of its contents

### Generating PDF schematics

1) Open the SCH file, and click `File > Plot`
2) With the defaults selected, click `Plot All Pages`

### Generating HTML BOM

1) Get to the project window, you may need to close the SCH and PCB files
2) Open the `Plugin and Content Manager` tool
3) Find the `Interactive HTML Bom` plugin and install it

4) Open the PCB file and click the bright green HTML BOM icon in the toolbar.
It should open an `InteractiveHtmlBom` dialog.
5) The defaults will be loaded from `ibom.config.ini`, so just click `Generate BOM`.

### Generating CSV BOM and importing into Digikey

1) Open the SCH file and click the `.bom` generator icon in the toolbar
2) Select `bom_csv_grouped_by_value` and click `Generate`. If the text box says `Success`, close the window.
3) Open [https://www.digikey.com/ordering/shoppingcart](https://www.digikey.com/ordering/shoppingcart), and click Upload a File at the bottom. Select the generated csv file.
4) Select the Quantity, Digikey, and Manufacturer part number columns, and ensure the first record row is correct.
5) Click Add to cart


### Final Outputs

For a final project, there should be a: .csv, .html, .pdf, and .zip file generated as above. Make sure these stay up-to-date.