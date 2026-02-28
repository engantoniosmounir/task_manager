#!/bin/bash

TASK_FILE="tasks.txt"

# Create file if not exists
[[ ! -f $TASK_FILE ]] && touch $TASK_FILE

# --------------------------
# Utility Functions
# --------------------------

generate_id() {
    if [[ ! -s $TASK_FILE ]]; then
        echo 1
    else
        awk -F"|" 'BEGIN{max=0} {if($1>max) max=$1} END{print max+1}' $TASK_FILE
    fi
}

valid_priority() {
    [[ "$1" =~ ^(high|medium|low)$ ]]
}

valid_status() {
    [[ "$1" =~ ^(pending|in-progress|done)$ ]]
}

valid_date() {
    date -d "$1" +"%Y-%m-%d" &>/dev/null
}

task_exists() {
    grep -q "^$1|" "$TASK_FILE"
}

# --------------------------
# CRUD Operations
# --------------------------

add_task() {
    read -p "Enter Title: " title
    [[ -z "$title" ]] && echo "Title cannot be empty!" && return

    read -p "Enter Priority (high/medium/low): " priority
    valid_priority "$priority" || { echo "Invalid priority!"; return; }

    read -p "Enter Due Date (YYYY-MM-DD): " due
    valid_date "$due" || { echo "Invalid date format!"; return; }

    id=$(generate_id)
    echo "$id|$title|$priority|$due|pending" >> "$TASK_FILE"

    echo "Task Added Successfully!"
}

list_tasks() {
    if [[ ! -s $TASK_FILE ]]; then
        echo "No tasks available."
        return
    fi

    printf "\n%-5s %-20s %-10s %-12s %-12s\n" "ID" "Title" "Priority" "Due Date" "Status"
    echo "---------------------------------------------------------------"

    awk -F"|" '{printf "%-5s %-20s %-10s %-12s %-12s\n",$1,$2,$3,$4,$5}' $TASK_FILE
}

update_task() {
    read -p "Enter Task ID to update: " id
    task_exists "$id" || { echo "Task not found!"; return; }

    read -p "New Title: " title
    read -p "New Priority (high/medium/low): " priority
    read -p "New Due Date (YYYY-MM-DD): " due
    read -p "New Status (pending/in-progress/done): " status

    [[ -z "$title" ]] && echo "Title cannot be empty!" && return
    valid_priority "$priority" || { echo "Invalid priority!"; return; }
    valid_date "$due" || { echo "Invalid date!"; return; }
    valid_status "$status" || { echo "Invalid status!"; return; }

    sed -i "s/^$id|.*/$id|$title|$priority|$due|$status/" $TASK_FILE

    echo "Task Updated Successfully!"
}

delete_task() {
    read -p "Enter Task ID to delete: " id
    task_exists "$id" || { echo "Task not found!"; return; }

    read -p "Are you sure? (y/n): " confirm
    [[ "$confirm" != "y" ]] && return

    sed -i "/^$id|/d" $TASK_FILE
    echo "Task Deleted Successfully!"
}

search_task() {
    read -p "Enter keyword: " keyword
    grep -i "|$keyword|" $TASK_FILE
}

# --------------------------
# Reports
# --------------------------

task_summary() {
    echo "Pending: $(grep -c "|pending" $TASK_FILE)"
    echo "In-Progress: $(grep -c "|in-progress" $TASK_FILE)"
    echo "Done: $(grep -c "|done" $TASK_FILE)"
}

overdue_tasks() {
    today=$(date +%Y-%m-%d)

    awk -F"|" -v today="$today" '
    $4 < today && $5 != "done" {
        print $0
    }' $TASK_FILE
}

priority_report() {
    echo "High Priority Tasks:"
    grep "|high|" $TASK_FILE
    echo "Medium Priority Tasks:"
    grep "|medium|" $TASK_FILE
    echo "Low Priority Tasks:"
    grep "|low|" $TASK_FILE
}

# --------------------------
# Main Menu
# --------------------------

while true; do
    echo
    echo "===== Task Manager ====="
    echo "1) Add Task"
    echo "2) List Tasks"
    echo "3) Update Task"
    echo "4) Delete Task"
    echo "5) Search Task"
    echo "6) Task Summary"
    echo "7) Overdue Tasks"
    echo "8) Priority Report"
    echo "9) Exit"
    echo "========================"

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
        9) exit 0 ;;
        *) echo "Invalid Option!" ;;
    esac
done
