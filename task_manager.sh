#!/bin/bash

TASK_FILE="tasks.txt"
CSV_FILE="tasks_export.csv"

[[ ! -f $TASK_FILE ]] && touch $TASK_FILE

# ==============================
# Colors
# ==============================
RED=$(tput setaf 1)
GREEN=$(tput setaf 2)
YELLOW=$(tput setaf 3)
BLUE=$(tput setaf 4)
CYAN=$(tput setaf 6)
RESET=$(tput sgr0)

# ==============================
# Utility Functions
# ==============================

generate_id() {
    [[ ! -s $TASK_FILE ]] && echo 1 && return
    awk -F"|" 'BEGIN{max=0} {if($1>max) max=$1} END{print max+1}' $TASK_FILE
}

valid_priority() { [[ "$1" =~ ^(high|medium|low)$ ]]; }
valid_status() { [[ "$1" =~ ^(pending|in-progress|done)$ ]]; }
valid_date() { date -d "$1" +"%Y-%m-%d" &>/dev/null; }
task_exists() { grep -q "^$1|" "$TASK_FILE"; }

print_table_header() {
    printf "\n${CYAN}%-5s %-20s %-10s %-12s %-12s${RESET}\n" "ID" "Title" "Priority" "Due Date" "Status"
    echo "---------------------------------------------------------------------"
}

print_tasks() {
    print_table_header
    awk -F"|" '{printf "%-5s %-20s %-10s %-12s %-12s\n",$1,$2,$3,$4,$5}'
}

# ==============================
# CRUD
# ==============================

add_task() {
    read -p "Title: " title
    [[ -z "$title" ]] && echo "${RED}Title required!${RESET}" && return

    read -p "Priority (high/medium/low): " priority
    valid_priority "$priority" || { echo "${RED}Invalid priority!${RESET}"; return; }

    read -p "Due Date (YYYY-MM-DD): " due
    valid_date "$due" || { echo "${RED}Invalid date!${RESET}"; return; }

    id=$(generate_id)
    echo "$id|$title|$priority|$due|pending" >> "$TASK_FILE"

    echo "${GREEN}Task Added Successfully!${RESET}"
}

list_tasks() {
    [[ ! -s $TASK_FILE ]] && echo "${YELLOW}No tasks available.${RESET}" && return

    echo "1) Show All"
    echo "2) Filter by Status"
    echo "3) Filter by Priority"
    echo "4) Sort by Date"
    read -p "Choose: " opt

    case $opt in
        1) cat "$TASK_FILE" | print_tasks ;;
        2)
            read -p "Status: " status
            valid_status "$status" || { echo "${RED}Invalid status!${RESET}"; return; }
            grep "|$status$" "$TASK_FILE" | print_tasks
            ;;
        3)
            read -p "Priority: " priority
            valid_priority "$priority" || { echo "${RED}Invalid priority!${RESET}"; return; }
            grep "|$priority|" "$TASK_FILE" | print_tasks
            ;;
        4)
            sort -t"|" -k4 "$TASK_FILE" | print_tasks
            ;;
        *)
            echo "${RED}Invalid option!${RESET}"
            ;;
    esac
}

update_task() {
    read -p "Task ID: " id
    task_exists "$id" || { echo "${RED}Task not found!${RESET}"; return; }

    read -p "New Title: " title
    read -p "New Priority: " priority
    read -p "New Due Date: " due
    read -p "New Status: " status

    [[ -z "$title" ]] && echo "${RED}Title required!${RESET}" && return
    valid_priority "$priority" || { echo "${RED}Invalid priority!${RESET}"; return; }
    valid_date "$due" || { echo "${RED}Invalid date!${RESET}"; return; }
    valid_status "$status" || { echo "${RED}Invalid status!${RESET}"; return; }

    sed -i "s/^$id|.*/$id|$title|$priority|$due|$status/" $TASK_FILE
    echo "${GREEN}Task Updated!${RESET}"
}

delete_task() {
    read -p "Task ID: " id
    task_exists "$id" || { echo "${RED}Task not found!${RESET}"; return; }

    read -p "Confirm delete (y/n): " c
    [[ "$c" != "y" ]] && return

    sed -i "/^$id|/d" $TASK_FILE
    echo "${GREEN}Task Deleted!${RESET}"
}

search_task() {
    read -p "Regex keyword: " keyword
    print_table_header
    awk -F"|" -v key="$keyword" '
    BEGIN{IGNORECASE=1}
    $2 ~ key {
        printf "%-5s %-20s %-10s %-12s %-12s\n",$1,$2,$3,$4,$5
    }' "$TASK_FILE"
}

# ==============================
# Reports
# ==============================

task_summary() {
    echo "${BLUE}Task Summary:${RESET}"
    echo "Pending: $(grep -c "|pending$" $TASK_FILE)"
    echo "In-Progress: $(grep -c "|in-progress$" $TASK_FILE)"
    echo "Done: $(grep -c "|done$" $TASK_FILE)"
}

overdue_tasks() {
    today=$(date +%Y-%m-%d)
    print_table_header
    awk -F"|" -v today="$today" '
    $4 < today && $5 != "done" {
        printf "%-5s %-20s %-10s %-12s %-12s\n",$1,$2,$3,$4,$5
    }' "$TASK_FILE"
}

priority_report() {
    echo "${YELLOW}High Priority:${RESET}"
    grep "|high|" "$TASK_FILE"
    echo "${YELLOW}Medium Priority:${RESET}"
    grep "|medium|" "$TASK_FILE"
    echo "${YELLOW}Low Priority:${RESET}"
    grep "|low|" "$TASK_FILE"
}

export_csv() {
    echo "ID,Title,Priority,Due Date,Status" > "$CSV_FILE"
    awk -F"|" '{print $1","$2","$3","$4","$5}' "$TASK_FILE" >> "$CSV_FILE"
    echo "${GREEN}Exported to $CSV_FILE${RESET}"
}

# ==============================
# Main Menu
# ==============================

while true; do
    echo
    echo "${CYAN}====== TASK MANAGER PRO ======${RESET}"
    echo "1) Add Task"
    echo "2) List Tasks"
    echo "3) Update Task"
    echo "4) Delete Task"
    echo "5) Search (Regex)"
    echo "6) Task Summary"
    echo "7) Overdue Tasks"
    echo "8) Priority Report"
    echo "9) Export to CSV"
    echo "10) Exit"
    echo "================================"

    read -p "Choose option: " choice

    case $choice in
        1) add_task ;;
        2) list_tasks ;;
        3) update_task ;;
        4) delete_task ;;
        5) search_task ;;
        6) task_summary ;;
        7) overdue_tasks ;;
        8) priority_report ;;
        9) export_csv ;;
        10) exit 0 ;;
        *) echo "${RED}Invalid Option!${RESET}" ;;
    esac
done
