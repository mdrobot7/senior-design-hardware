FROM alpine:edge

ENV IBOM_VERSION=v2.9.0

# Install Kicad
RUN apk add curl git zip kicad py3-wxpython

# Install the Interactive HTML Bom plugin
RUN curl -L https://github.com/openscopeproject/InteractiveHtmlBom/releases/download/$IBOM_VERSION/InteractiveHtmlBom.zip > InteractiveHtmlBom.zip && \
unzip InteractiveHtmlBom.zip && \
mkdir -p ~/.local/share/kicad/$(kicad-cli -v | cut -f 1,2 -d .)/3rdparty/plugins && \
mv InteractiveHtmlBom ~/.local/share/kicad/$(kicad-cli -v | cut -f 1,2 -d .)/3rdparty/plugins/org_openscopeproject_InteractiveHtmlBom