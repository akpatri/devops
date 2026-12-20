#!/bin/bash

while true
do
    echo "=========================="
    echo "       MAIN MENU"
    echo "=========================="
    echo "1. Display Date"
    echo "2. Display Calendar"
    echo "3. Display Current Directory"
    echo "4. List Files"
    echo "5. Display Logged-in User"
    echo "6. Check Disk Space"
    echo "7. Exit"
    echo "=========================="

    read -p "Enter your choice: " choice

    case $choice in
        1)
            echo "Current Date and Time:"
            date
            ;;
        2)
            echo "Calendar:"
            cal
            ;;
        3)
            echo "Current Directory:"
            pwd
            ;;
        4)
            echo "Files and Directories:"
            ls -l
            ;;
        5)
            echo "Logged-in User:"
            whoami
            ;;
        6)
            echo "Disk Space:"
            df -h
            ;;
        7)
            echo "Exiting Program..."
            exit 0
            ;;
        *)
            echo "Invalid Choice! Please try again."
            ;;
    esac

    echo ""
done