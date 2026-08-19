#!/bin/bash

echo "Select product and version:"
echo "1) ei-6.6.0"
echo "2) mi-4.0.0"
echo "3) mi-4.1.0"
echo "4) mi-4.2.0 (default)"
echo "5) mi-4.3.0"
echo "6) mi-4.4.0"
echo "7) mi-4.5.0"
echo "8) mi-4.6.0"
read -p "Enter 1-8 [4]: " choice

case "$choice" in
    1) product="wso2ei-6.6.0" ;;
    2) product="wso2mi-4.0.0" ;;
    3) product="wso2mi-4.1.0" ;;
    4|"") product="wso2mi-4.2.0" ;;
    5) product="wso2mi-4.3.0" ;;
    6) product="wso2mi-4.4.0" ;;
    7) product="wso2mi-4.5.0" ;;
    8) product="wso2mi-4.6.0" ;;
    *) product="wso2mi-4.2.0" ;;
esac

# Export the variable so the calling script can use it
export product
