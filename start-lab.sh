#!/bin/bash

BASE_DIR="$PWD/scenarios"

echo "=============================================="
echo "          SELECT A LAB CATEGORY               "
echo "=============================================="
echo "1) CKA (sachin-cka)"
echo "2) Docker (scenarios-docker)"
echo "3) Examples (scenario-examples)"
read -p "Choose category [1-3]: " CAT

case "$CAT" in
1)
    SCENARIOS_DIR="$BASE_DIR/sachin-cka/CKA"
    TITLE="CKA"
    ;;
2)
    SCENARIOS_DIR="$BASE_DIR/scenarios-docker"
    TITLE="DOCKER"
    ;;
3)
    SCENARIOS_DIR="$BASE_DIR/scenario-examples"
    TITLE="EXAMPLES"
    ;;
*)
    echo "Invalid choice."
    exit 1
    ;;
esac

if [ ! -d "$SCENARIOS_DIR" ]; then
    echo "Directory not found: $SCENARIOS_DIR"
    exit 1
fi

# Only list subdirectories that contain index.json (skips .git, assets, etc.)
SCENARIOS=()
for dir in "$SCENARIOS_DIR"/*/; do
    [ -f "${dir}index.json" ] && SCENARIOS+=("$(basename "$dir")")
done

if [ ${#SCENARIOS[@]} -eq 0 ]; then
    echo "No valid scenarios found in $SCENARIOS_DIR"
    exit 1
fi

echo "=============================================="
echo "       SELECT A $TITLE SCENARIO TO RUN        "
echo "=============================================="

PS3="Select a number: "
select SCENARIO in "${SCENARIOS[@]}"; do
    if [ -n "$SCENARIO" ]; then
        echo -e "\nStopping any previous running scenario..."
        docker stop $(docker ps -q --filter "name=lc-bk") 2>/dev/null

        echo -e "Starting: $SCENARIO ...\n"
        backend/bin/backend_run.sh "$SCENARIOS_DIR" "$SCENARIO/index.json"
        break
    else
        echo "Invalid selection. Please enter a valid number."
    fi
done
