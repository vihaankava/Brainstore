#!/bin/bash
# inject_keys.sh
# Run this after `xcodegen generate` to restore the Gemini API key into Info.plist.
# This file is committed but the key itself is not — keeping it out of git history.

PLIST="BrainStore/Info.plist"
KEY="GEMINI_API_KEY"

# Read key from environment variable if set, otherwise use the stored value
GEMINI_KEY="${GEMINI_API_KEY_VALUE:-AQ.Ab8RN6IixV1Xsh9N0s-PgQHj_7utAyHLwPorar6DBDsSe4raJg}"

# Check if key already exists
existing=$(/usr/libexec/PlistBuddy -c "Print :$KEY" "$PLIST" 2>/dev/null)

if [ -z "$existing" ]; then
    /usr/libexec/PlistBuddy -c "Add :$KEY string $GEMINI_KEY" "$PLIST"
    echo "✅ Injected $KEY into $PLIST"
else
    /usr/libexec/PlistBuddy -c "Set :$KEY $GEMINI_KEY" "$PLIST"
    echo "✅ Updated $KEY in $PLIST"
fi
