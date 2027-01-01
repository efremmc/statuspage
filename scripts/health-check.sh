#!/bin/bash
# In the original repository we'll just print the result of status checks,
# without committing. This avoids generating several commits that would make
# later upstream merges messy for anyone who forked us.
#

# 2026-12-30 Added variables BASE_DIR, LOG_FILE, LOG_DIR. MSCRIPTS (not being used)
#   to hold values for paths.  
# 2026-12-31 Change logs to ./mylgs ; changed LOG_DIR variable to point to mylgs
# 2026-12-31  IONOS hosting protect .log files so had to use a different extension name. 
# 2026-12-31 Change keep log entries echo to use the new naming convention with name.dat 
# 2026-12-31 Tested previous day using SSH and ran ./health_chech.sh manually

# 1. Define your full IONOS home path (find yours by running 'pwd' in SSH)
# home dirwectory for e2ktest3 webroot directory
# /kunden/
BASE_DIR="/kunden/homepages/37/d1003987012/htdocs/public_html/e2ktest3"
LOG_FILE="$BASE_DIR/logs/cron.log"
# old LOG_DIR pointed to /logs and points to /mylgs
LOG_DIR="$BASE_DIR/mylgs"
MSCRIPTS_DIR="$BASE_DIR/scripts"
# MSCRIPTS_DIR = "/kunden/homepages/37/d1003987012/htdocs/public_html/e2ktest3/scripts"


# Log the start time
echo "----------------------------------------" >> "$LOG_FILE"
echo "Cron started at: $(date)" >> "$LOG_FILE"

commit=true
origin=$(git remote get-url origin)
if [[ $origin == *statsig-io/statuspage* ]]
then
  commit=false
fi

KEYSARRAY=()
URLSARRAY=()

urlsConfig="$BASE_DIR/urls.cfg"
echo "Reading $urlsConfig"
while read -r line
do
  echo "  $line"
  IFS='=' read -ra TOKENS <<< "$line"
  KEYSARRAY+=(${TOKENS[0]})
  URLSARRAY+=(${TOKENS[1]})
done < "$urlsConfig"

echo "***********************"
echo "Starting health checks with ${#KEYSARRAY[@]} configs:"

# Log directory already created in the webroot structure $LOG_DIR variable
# This can be added back
# mkdir -p logs   <- not to use
# mkdir -p mylgs  
#

for (( index=0; index < ${#KEYSARRAY[@]}; index++))
do
  key="${KEYSARRAY[index]}"
  url="${URLSARRAY[index]}"
  echo "  $key=$url"

  for i in 1 2 3 4; 
  do
    response=$(curl --write-out '%{http_code}' --silent --output /dev/null $url)
    if [ "$response" -eq 200 ] || [ "$response" -eq 202 ] || [ "$response" -eq 301 ] || [ "$response" -eq 302 ] || [ "$response" -eq 307 ]; then
      result="success"
    else
      result="failed"
    fi
    if [ "$result" = "success" ]; then
      break
    fi
    sleep 5
  done
  dateTime=$(date +'%Y-%m-%d %H:%M')
  if [[ $commit == true ]]
  then
    echo $dateTime, $result >> "$LOG_DIR/${key}_report.dat"
    # By default we keep 2000 last log entries.  Feel free to modify this to meet your needs.
    echo "$(tail -2000 $LOG_DIR/${key}_report.dat)" > "$LOG_DIR/${key}_report.dat"
  else
    echo "    $dateTime, $result"
  fi
done

# We will later do a github commit to myGithub page
#if [[ $commit == true ]]
#then
  # Let's make Vijaye the most productive person on GitHub.
#  git config --global user.name 'your name'
#  git config --global user.email 'your email address'
#  git add -A --force logs/
#  git commit -am '[Automated] Update Health Check Logs'
#  git push
#fi

# 4. Log completion
echo "Cron finished at: $dateTime, $result" >> "$LOG_FILE"
