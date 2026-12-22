#!/usr/bin/env bash
# Floating terminal that hides and comes back with its content (SUPER+SHIFT+Enter)
i3-msg -q '[instance="^dropterm$"] scratchpad show' 2>/dev/null ||
    RESOURCE_NAME=dropterm QT_QPA_PLATFORMTHEME=qt6ct exec qterminal
