FROM kicad/kicad:8.0.1

ENV IBOM_VERSION=v2.9.0

USER root

# Install curl
RUN apt update && apt install curl && apt-get clean autoclean; \
    apt-get autoremove -y; \
    rm -rf /var/lib/apt/lists/*


# Install the Interactive HTML Bom plugin
RUN curl -L https://github.com/openscopeproject/InteractiveHtmlBom/releases/download/$IBOM_VERSION/InteractiveHtmlBom.zip > InteractiveHtmlBom.zip && \
unzip InteractiveHtmlBom.zip && \
mkdir -p ~/.local/share/kicad/$(kicad-cli -v | cut -f 1,2 -d .)/3rdparty/plugins && \
mv InteractiveHtmlBom ~/.local/share/kicad/$(kicad-cli -v | cut -f 1,2 -d .)/3rdparty/plugins/org_openscopeproject_InteractiveHtmlBom && \
rm InteractiveHtmlBom.zip

# Install the missing bom generation python scripts
RUN mkdir -p /usr/share/kicad/plugins/ && \
curl -L https://gitlab.com/kicad/code/kicad/-/raw/$(kicad-cli -v)/eeschema/python_scripts/bom_csv_grouped_by_value.py?ref_type=tags > bom_csv_grouped_by_value.py && \
curl -L https://gitlab.com/kicad/code/kicad/-/raw/$(kicad-cli -v)/eeschema/python_scripts/kicad_netlist_reader.py?ref_type=tags > kicad_netlist_reader.py && \
curl -L https://gitlab.com/kicad/code/kicad/-/raw/$(kicad-cli -v)/eeschema/python_scripts/kicad_utils.py?ref_type=tags > kicad_utils.py


USER kicad