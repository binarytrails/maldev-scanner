docker run --rm -it \
  --network=none \
  --read-only \
  --cap-drop=ALL \
  --security-opt=no-new-privileges \
  -v "$(pwd)/LOCAL_REPO_DIR:/scan/target:ro" \
  --entrypoint /bin/bash \
  maldev-scanner:latest
