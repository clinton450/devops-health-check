#!/bin/bash

#Variable declarations


#!/bin/bash

LOGFILE="/var/log/system_health.log"
THRESHOLD_CPU=80
THRESHOLD_MEM=80
THRESHOLD_DISK=90
DATE=$(date '+%Y-%m-%d %H:%M:%S')

echo "===== Health Check Started at $DATE =====" >> $LOGFILE


check_cpu() {
  CPU_LOAD=$(top -bn1 | grep "Cpu(s)" | awk '{print 100 - $8}')
  CPU_INT=${CPU_LOAD%.*}
  echo "CPU Usage: ${CPU_INT}%" >> $LOGFILE

  if [ "$CPU_INT" -gt "$THRESHOLD_CPU" ]; then
    echo " High CPU usage: ${CPU_INT}%" >> $LOGFILE
  fi
}


check_mem() {
  MEM_USE=$(free | awk '/Mem/{printf("%.0f"), $3/$2*100}')
  echo "Memory Usage: ${MEM_USE}%" >> $LOGFILE

  if [ "$MEM_USE" -gt "$THRESHOLD_MEM" ]; then
    echo "  High Memory usage: ${MEM_USE}%" >> $LOGFILE
  fi
}




check_disk() {
  DISK_USE=$(df -h / | awk 'NR==2 {gsub("%",""); print $5}')
  echo "Disk Usage: ${DISK_USE}%" >> $LOGFILE

  if [ "$DISK_USE" -gt "$THRESHOLD_DISK" ]; then
    echo "  Disk usage above threshold: ${DISK_USE}%" >> $LOGFILE
    echo " Performing cleanup..." >> $LOGFILE
    sudo rm -rf /tmp/* >/dev/null 2>&1
    echo "Cleanup done." >> $LOGFILE
  fi
}



check_network() {
  ping -c 2 8.8.8.8 > /dev/null 2>&1
  if [ $? -eq 0 ]; then
    echo "Network:  OK" >> $LOGFILE
  else
    echo " Network DOWN" >> $LOGFILE
  fi
}



check_process() {
  SERVICE="ssh"
  if systemctl is-active --quiet $SERVICE; then
    echo "$SERVICE: Running " >> $LOGFILE
  else
    echo "$SERVICE: Not running  — Restarting..." >> $LOGFILE
    sudo systemctl start $SERVICE
  fi
}





main() {
  check_cpu
  check_mem
  check_disk
  check_network
  check_process
  echo "===== Health Check Completed =====" >> $LOGFILE
  echo "" >> $LOGFILE
}

main


