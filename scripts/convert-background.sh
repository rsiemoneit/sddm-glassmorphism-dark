#!/bin/bash

# SDDM Theme - Background Video Converter
# Converts a video to optimal format for SDDM background
# Usage: ./convert-background.sh <input-video>

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Get script directory
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
THEME_DIR="$(dirname "$SCRIPT_DIR")"
OUTPUT_DIR="${THEME_DIR}/Assets"
OUTPUT_FILE="${OUTPUT_DIR}/background.mp4"
OUTPUT_IMAGE="${OUTPUT_DIR}/background.jpg"

# Check if input file is provided
if [ $# -eq 0 ]; then
    echo -e "${RED}Error: No input video specified${NC}"
    echo "Usage: $0 <input-video> [duration-in-seconds]"
    echo "Example: $0 ~/Videos/my-video.mp4"
    echo "Example: $0 ~/Videos/my-video.mp4 30  (process only first 30 seconds)"
    exit 1
fi

INPUT_FILE="$1"
MAX_DURATION="$2"  # Optional: maximum duration in seconds

# Check if input file exists
if [ ! -f "$INPUT_FILE" ]; then
    echo -e "${RED}Error: Input file not found: $INPUT_FILE${NC}"
    exit 1
fi

# Check if ffmpeg is installed
if ! command -v ffmpeg &> /dev/null; then
    echo -e "${RED}Error: ffmpeg is not installed${NC}"
    echo "Please install ffmpeg:"
    echo "  Arch: sudo pacman -S ffmpeg"
    echo "  Debian/Ubuntu: sudo apt install ffmpeg"
    echo "  Fedora: sudo dnf install ffmpeg"
    exit 1
fi

# Create Assets directory if it doesn't exist
mkdir -p "$OUTPUT_DIR"

# Check if output files exist and ask for confirmation
if [ -f "$OUTPUT_FILE" ] || [ -f "$OUTPUT_IMAGE" ]; then
    echo -e "${YELLOW}Warning: Output files already exist${NC}"
    [ -f "$OUTPUT_FILE" ] && echo "  - $OUTPUT_FILE"
    [ -f "$OUTPUT_IMAGE" ] && echo "  - $OUTPUT_IMAGE"
    read -p "Overwrite? (y/N): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        echo "Aborted."
        exit 0
    fi
    # Backup existing files
    if [ -f "$OUTPUT_FILE" ]; then
        BACKUP_FILE="${OUTPUT_FILE}.backup.$(date +%Y%m%d_%H%M%S)"
        echo "Creating backup: $BACKUP_FILE"
        mv "$OUTPUT_FILE" "$BACKUP_FILE"
    fi
    if [ -f "$OUTPUT_IMAGE" ]; then
        BACKUP_IMAGE="${OUTPUT_IMAGE}.backup.$(date +%Y%m%d_%H%M%S)"
        echo "Creating backup: $BACKUP_IMAGE"
        mv "$OUTPUT_IMAGE" "$BACKUP_IMAGE"
    fi
fi

echo -e "${GREEN}Converting video to SDDM background format...${NC}"
echo "Input:  $INPUT_FILE"
echo "Output: $OUTPUT_FILE"
echo ""

# Detect current monitor resolution
echo "Detecting monitor resolution..."
MONITOR_WIDTH=""
MONITOR_HEIGHT=""

# Try different methods to get monitor resolution
if command -v xrandr &> /dev/null && [ -n "$DISPLAY" ]; then
    # X11: Get primary monitor resolution
    RESOLUTION=$(xrandr --query | grep -E " connected primary" | head -1 | grep -oE '[0-9]+x[0-9]+' | head -1)
    if [ -n "$RESOLUTION" ]; then
        MONITOR_WIDTH=$(echo "$RESOLUTION" | cut -d'x' -f1)
        MONITOR_HEIGHT=$(echo "$RESOLUTION" | cut -d'x' -f2)
    fi
elif command -v wayland-randr &> /dev/null; then
    # Wayland: Try wayland-randr
    RESOLUTION=$(wayland-randr | grep -E "^\s+[0-9]+x[0-9]+" | head -1 | grep -oE '[0-9]+x[0-9]+' | head -1)
    if [ -n "$RESOLUTION" ]; then
        MONITOR_WIDTH=$(echo "$RESOLUTION" | cut -d'x' -f1)
        MONITOR_HEIGHT=$(echo "$RESOLUTION" | cut -d'x' -f2)
    fi
elif command -v wlr-randr &> /dev/null; then
    # Wayland: Try wlr-randr
    RESOLUTION=$(wlr-randr | grep -E "^\s+[0-9]+x[0-9]+" | head -1 | grep -oE '[0-9]+x[0-9]+' | head -1)
    if [ -n "$RESOLUTION" ]; then
        MONITOR_WIDTH=$(echo "$RESOLUTION" | cut -d'x' -f1)
        MONITOR_HEIGHT=$(echo "$RESOLUTION" | cut -d'x' -f2)
    fi
fi

# Fallback to 1920x1080 if detection failed
if [ -z "$MONITOR_WIDTH" ] || [ -z "$MONITOR_HEIGHT" ]; then
    echo -e "${YELLOW}Could not detect monitor resolution, using default 1920x1080${NC}"
    MONITOR_WIDTH=1920
    MONITOR_HEIGHT=1080
else
    echo -e "${GREEN}Detected monitor resolution: ${MONITOR_WIDTH}x${MONITOR_HEIGHT}${NC}"
fi

# Get input video resolution
INPUT_RESOLUTION=$(ffprobe -v error -select_streams v:0 -show_entries stream=width,height -of csv=s=x:p=0 "$INPUT_FILE" 2>/dev/null || echo "unknown")
echo "Input video resolution: $INPUT_RESOLUTION"

# Convert video with optimal settings for SDDM
# Settings optimized for:
# - High quality visual output
# - Reasonable file size
# - Good compatibility (H.264 codec)
# - Current monitor resolution (scaled if needed)
# - 30fps (smooth but not excessive)
# - High quality CRF (20 = excellent quality)

# Single-pass encoding with high quality settings
# Using CRF 20 for excellent quality with reasonable file size
# No audio track (silent video for SDDM background)
# Run with low priority (nice 19) to not block the system
echo ""
if [ -n "$MAX_DURATION" ]; then
    echo -e "${YELLOW}Processing only first ${MAX_DURATION} seconds of video${NC}"
fi
echo "Starting conversion (this may take a while)..."
echo ""

FFMPEG_CMD="nice -n 19 ffmpeg -i \"$INPUT_FILE\""
if [ -n "$MAX_DURATION" ]; then
    FFMPEG_CMD="$FFMPEG_CMD -t $MAX_DURATION"
fi
FFMPEG_CMD="$FFMPEG_CMD -c:v libx264 \
    -preset slow \
    -crf 20 \
    -vf \"scale=${MONITOR_WIDTH}:${MONITOR_HEIGHT}:force_original_aspect_ratio=decrease,pad=${MONITOR_WIDTH}:${MONITOR_HEIGHT}:(ow-iw)/2:(oh-ih)/2:black\" \
    -r 30 \
    -an \
    -movflags +faststart \
    -pix_fmt yuv420p \
    -y \
    \"$OUTPUT_FILE\""

eval "$FFMPEG_CMD" 2>&1 | grep -E "(Duration|frame|size|time)" || true

# Check if conversion was successful
if [ $? -eq 0 ] && [ -f "$OUTPUT_FILE" ]; then
    INPUT_SIZE=$(du -h "$INPUT_FILE" | cut -f1)
    OUTPUT_SIZE=$(du -h "$OUTPUT_FILE" | cut -f1)
    
    echo ""
    echo -e "${GREEN}✓ Video conversion successful!${NC}"
    echo "  Input size:  $INPUT_SIZE"
    echo "  Output size: $OUTPUT_SIZE"
    echo "  Output file: $OUTPUT_FILE"
    
    # Extract fallback image from video
    echo ""
    echo "Extracting fallback image from video..."
    
    # Determine effective duration (use MAX_DURATION if specified, otherwise full video)
    if [ -n "$MAX_DURATION" ]; then
        EFFECTIVE_DURATION="$MAX_DURATION"
    else
        EFFECTIVE_DURATION=$(ffprobe -v error -show_entries format=duration -of default=noprint_wrappers=1:nokey=1 "$INPUT_FILE" 2>/dev/null | head -1)
    fi
    
    if [ -n "$EFFECTIVE_DURATION" ] && [ "$EFFECTIVE_DURATION" != "N/A" ] && [ "$(echo "$EFFECTIVE_DURATION" | awk '{if ($1 > 1) print 1; else print 0}')" = "1" ]; then
        # Extract frame from middle of video (better representation)
        # Use awk for calculation (more portable than bc)
        SEEK_TIME=$(echo "$EFFECTIVE_DURATION" | awk '{printf "%.2f", $1/2}')
        EXTRACT_CMD="nice -n 19 ffmpeg -i \"$INPUT_FILE\""
        if [ -n "$MAX_DURATION" ]; then
            # If MAX_DURATION is set, make sure we don't seek beyond it
            if [ "$(echo "$SEEK_TIME <= $MAX_DURATION" | awk '{print ($1 <= $2)}')" = "1" ]; then
                EXTRACT_CMD="$EXTRACT_CMD -ss $SEEK_TIME"
            fi
        else
            EXTRACT_CMD="$EXTRACT_CMD -ss $SEEK_TIME"
        fi
        EXTRACT_CMD="$EXTRACT_CMD -vframes 1 \
            -vf \"scale=${MONITOR_WIDTH}:${MONITOR_HEIGHT}:force_original_aspect_ratio=decrease,pad=${MONITOR_WIDTH}:${MONITOR_HEIGHT}:(ow-iw)/2:(oh-ih)/2:black\" \
            -q:v 2 \
            -y \
            \"$OUTPUT_IMAGE\""
        eval "$EXTRACT_CMD" 2>/dev/null
    else
        # Extract first frame if duration is unknown or too short
        EXTRACT_CMD="nice -n 19 ffmpeg -i \"$INPUT_FILE\""
        if [ -n "$MAX_DURATION" ]; then
            EXTRACT_CMD="$EXTRACT_CMD -t $MAX_DURATION"
        fi
        EXTRACT_CMD="$EXTRACT_CMD -vframes 1 \
            -vf \"scale=${MONITOR_WIDTH}:${MONITOR_HEIGHT}:force_original_aspect_ratio=decrease,pad=${MONITOR_WIDTH}:${MONITOR_HEIGHT}:(ow-iw)/2:(oh-ih)/2:black\" \
            -q:v 2 \
            -y \
            \"$OUTPUT_IMAGE\""
        eval "$EXTRACT_CMD" 2>/dev/null
    fi
    
    if [ -f "$OUTPUT_IMAGE" ]; then
        IMAGE_SIZE=$(du -h "$OUTPUT_IMAGE" | cut -f1)
        echo -e "${GREEN}✓ Fallback image extracted!${NC}"
        echo "  Image size:  $IMAGE_SIZE"
        echo "  Output file: $OUTPUT_IMAGE"
    else
        echo -e "${YELLOW}⚠ Could not extract fallback image${NC}"
    fi
    
    echo ""
    echo -e "${GREEN}Your SDDM background files are ready!${NC}"
    echo "  Video: $OUTPUT_FILE"
    echo "  Image: $OUTPUT_IMAGE"
else
    echo ""
    echo -e "${RED}✗ Conversion failed${NC}"
    exit 1
fi
