#!/bin/bash
choice=$(echo -e "󰍃 Logout\n󰜉 Restart\n󰐥 Shutdown" | wofi --dmenu --prompt "Power")
case $choice in
    "󰍃 Logout")   hyprctl dispatch exit ;;
    "󰜉 Restart")  sudo reboot ;;
    "󰐥 Shutdown") sudo shutdown now ;;
esac
