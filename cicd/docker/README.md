# Docker

## Building

1) Create an access token at https://git.ece.iastate.edu/-/user_settings/personal_access_tokens with write_repository scope

2) Log in using the access token and your gitlab username
```
docker login git.ece.iastate.edu:5050
```

3) Build and push the image
```
docker build --platform linux/amd64 --push -t git.ece.iastate.edu:5050/isu-chip-fab/hardware/kicad:latest - < Dockerfile
```

## Using
Pull the image using `git.ece.iastate.edu:5050/isu-chip-fab/hardware/kicad:latest` as the image name