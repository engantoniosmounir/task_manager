# 🗂 Bash Task Manager

![Bash](https://img.shields.io/badge/Bash-Scripting-green)
![Linux](https://img.shields.io/badge/Linux-Compatible-blue)
![CLI](https://img.shields.io/badge/Interface-CLI-orange)

A simple **Command Line Task Management System** built using **Bash scripting**.  
The application allows users to manage tasks directly from the terminal with full **CRUD operations**, filtering, searching, and reports.

---

# 📌 Project Overview

This project demonstrates how Bash scripting can be used to build a small **task management system** that works entirely from the command line.

The system stores tasks inside a text file and provides a menu-based interface to perform task management operations.

Each task contains the following fields:

| Field | Description |
|------|-------------|
| ID | Unique auto-generated identifier |
| Title | Task title |
| Priority | high / medium / low |
| Due Date | Deadline in YYYY-MM-DD format |
| Status | pending / in-progress / done |

---

# 🚀 Features

## ✅ Task Management (CRUD)

### ➕ Add Task
Create a new task with:
- Title
- Priority
- Due date

The system automatically:
- Generates a unique ID
- Sets status to **pending**

---

### 📄 List Tasks
Displays all tasks in a formatted table.

Supports:

- View all tasks
- Filter by **status**
- Filter by **priority**
- Sort tasks by **due date**

---

### ✏ Update Task
Update task details using its ID.

Editable fields:
- Title
- Priority
- Due Date
- Status

---

### ❌ Delete Task
Remove a task from the system.

The script asks for confirmation before deleting.

---

### 🔍 Search Tasks
Search tasks using a **keyword or regex pattern** in the task title.

---

# 📊 Reports

## Task Summary
Displays the number of tasks per status:

- Pending
- In Progress
- Done

---

## Overdue Tasks
Shows tasks where:
Due Date < Current Date AND Status != done

---

## Priority Report
Lists tasks grouped by priority level:

- High Priority
- Medium Priority
- Low Priority

---

# 🗄 Data Storage

Tasks are stored inside a text file:
tasks.txt

Each task is stored in the following format:
ID|Title|Priority|DueDate|Status

Example:
1|Finish Bash Project|high|2026-03-10|pending

---

# 🛠 Technologies Used

The script uses several powerful Linux tools:

| Tool | Usage |
|-----|------|
| **awk** | Data processing and formatting |
| **grep** | Searching and filtering tasks |
| **sed** | Updating and deleting tasks |
| **sort** | Sorting tasks by date |
| **date** | Date validation and comparison |
| **read** | Interactive user input |

---

# 🔒 Input Validation

The script validates all user input:

- Title cannot be empty
- Priority must be:
- high / medium / low
  
- Date must follow the format:
  YYYY-MM-DD

- Task ID must exist before updating or deleting.

---

# ▶ How to Run

### 1️⃣ Clone the repository
git clone https://github.com/engantoniosmounir/task_manager

### 2️⃣ Navigate to the project
cd bash-task-manager

### 3️⃣ Run the script
bash task_manager.sh

---

# 📂 Project Structure
bash-task-manager/
│
├── task_manager.sh
├── tasks.txt
└── README.md

---

# 🧠 Skills Demonstrated

This project demonstrates:

- Bash scripting
- File handling in Linux
- Text processing using awk / sed / grep
- CLI application design
- Input validation
- Data formatting

---

# 📸 Example Menu
===== TASK MANAGER =====

Add Task

List Tasks

Update Task

Delete Task

Search Task

Task Summary

Overdue Tasks

Priority Report

Exit
========================

---

# 👨‍💻 Author

Created as part of a **Bash scripting project** to practice Linux command-line tools and automation.
