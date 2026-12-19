#!/usr/bin/env bash

# Check if playerctl can find Spotify
if ! playerctl --player=spotify status &> /dev/null; then
    echo ""
    exit 0
fi

# Fetch metadata
STATUS=$(playerctl --player=spotify status)
ARTIST=$(playerctl --player=spotify metadata artist)
TITLE=$(playerctl --player=spotify metadata title)

# Format the output depending on playback status
if [ "$STATUS" = "Playing" ]; then
    echo "  $TITLE - $ARTIST"
elif [ "$STATUS" = "Paused" ]; then
    echo "  (Paused) $TITLE - $ARTIST"
else
    echo ""
fi

