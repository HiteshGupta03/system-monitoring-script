#!/bin/bash

#############################################
#        System Monitoring Script
#############################################

# Thresholds
DISK_THRESHOLD=80
CPU_THRESHOLD=80
MEMORY_THRESHOLD=80

LOG_FILE="monitor.log"

#############################################
# Collect System Information
#############################################

DATE=$(date)
HOSTNAME=$(hostname)

# Disk Usage (%)
DISK_USAGE=$(df -h / | awk 'NR==2 {print $5}')
DISK_USAGE=${DISK_USAGE%\%}

# Memory Usage (%)
MEMORY_USAGE=$(free | awk '/Mem:/ {printf("%.0f"), $3/$2 * 100}')

# CPU Usage (%)
CPU_USAGE=$(top -bn1 | awk '/Cpu/ {print int($2+$4)}')

#############################################
# Functions
#############################################

show_header() {
    echo "==========================================="
    echo "       SYSTEM MONITOR REPORT"
    echo "==========================================="
}

show_system_info() {
    echo "Date      : $DATE"
    echo "Hostname  : $HOSTNAME"
    echo
    echo "System Uptime:"
    uptime
}

show_cpu() {
    echo
    echo "CPU Usage:"
    echo "${CPU_USAGE}%"
}

show_memory() {
    echo
    echo "Memory Usage:"
    free -h
    echo "Memory Utilization: ${MEMORY_USAGE}%"
}

show_disk() {
    echo
    echo "Disk Usage:"
    df -h /
}

check_cpu() {
    if [ "$CPU_USAGE" -ge "$CPU_THRESHOLD" ]
    then
        echo "⚠️ WARNING: CPU usage is above ${CPU_THRESHOLD}%"
    else
        echo "✅ CPU usage is normal."
    fi
}

check_memory() {
    if [ "$MEMORY_USAGE" -ge "$MEMORY_THRESHOLD" ]
    then
        echo "⚠️ WARNING: Memory usage is above ${MEMORY_THRESHOLD}%"
    else
        echo "✅ Memory usage is normal."
    fi
}

check_disk() {
    if [ "$DISK_USAGE" -ge "$DISK_THRESHOLD" ]
    then
        echo "⚠️ WARNING: Disk usage is above ${DISK_THRESHOLD}%"
    else
        echo "✅ Disk usage is normal."
    fi
}

write_log() {

{
echo "----------------------------------------"
echo "Date : $DATE"
echo "Hostname : $HOSTNAME"
echo "CPU : ${CPU_USAGE}%"
echo "Memory : ${MEMORY_USAGE}%"
echo "Disk : ${DISK_USAGE}%"
echo "----------------------------------------"
} >> "$LOG_FILE"

}

#############################################
# Main Program
#############################################

show_header
show_system_info
show_cpu
show_memory
show_disk

echo
echo "Health Check"
echo "------------"

check_cpu
check_memory
check_disk

write_log
