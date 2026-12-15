# Sourced by the run scripts: make sure the aoc-haskell image exists,
# asking before building it from the Dockerfile next to this file.

IMAGE=aoc-haskell
SCRIPT_DIR=$(cd "$(dirname "$0")" && pwd)

if ! docker image inspect "$IMAGE" >/dev/null 2>&1; then
    printf "Docker image '%s' not found. Build it from %s/Dockerfile? [y/N] " "$IMAGE" "$SCRIPT_DIR"
    read -r answer
    case "$answer" in
        [yY] | [yY][eE][sS])
            docker build -t "$IMAGE" "$SCRIPT_DIR" || exit 1
            ;;
        *)
            echo "Not building; exiting."
            exit 1
            ;;
    esac
fi
