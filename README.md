# Student Study Planner and Priority Recommendation System Using Prolog

## Project Description

The **Student Study Planner and Priority Recommendation System Using Prolog** is a console-based application developed using SWI-Prolog. It helps students organize their academic tasks, monitor deadlines, track task completion, and identify which tasks should be prioritized.

The system uses rule-based logic to recommend task priorities based on the number of days remaining before a deadline and the difficulty level of each task.

## Objectives

- To develop a Prolog-based application for organizing students' academic tasks.
- To implement rule-based priority recommendations using task deadlines and difficulty levels.
- To provide task-management features that help students monitor and manage their study activities.

## Features

1. **Study Dashboard** – Displays task statistics, including pending and completed tasks.
2. **Add New Study Task** – Allows users to add academic tasks.
3. **View All Study Tasks** – Displays all available study tasks.
4. **Priority Recommendations** – Categorizes pending tasks into high, medium, and low priority.
5. **Mark Task as Completed** – Updates a task's status when finished.
6. **Search Task** – Searches for tasks using task information.
7. **Filter Tasks** – Filters tasks according to selected criteria.
8. **Edit Task** – Allows users to update task details.
9. **Sort Tasks by Deadline** – Arranges tasks according to their remaining days.
10. **Input Validation** – Handles invalid user entries.

## Technologies Used

- **Programming Language:** Prolog
- **Prolog Environment:** SWI-Prolog 10.0.2
- **Operating System:** Windows 11
- **Interface:** Console-based application
- **Libraries:** `readutil`, `lists`, `ansi_term`

## How to Run the Program

1. Install SWI-Prolog on your computer.
2. Download or clone this repository.
3. Open SWI-Prolog.
4. Navigate to the folder containing `study_planner.pl`, or provide the file's full path.
5. Consult the source file:

   ```prolog
   ['study_planner.pl'].
   ```

6. Start the application:

   ```prolog
   main.
   ```

7. Select a menu option and follow the instructions displayed in the console.

## Prolog Concepts Applied

- Facts and predicates
- Rules and logical inference
- Unification
- Recursion
- List processing and backtracking
- Dynamic predicates using `assertz/1` and `retract/1`

## Project Structure

```text
Student-Study-Planner/
│
├── study_planner.pl
└── README.md
```

## Developers

**Project Team:**

- Renelith Carbonilla
- Angeline Balagon
- Anamae Cubihano
- Aliah Jane Balabis
- Diorene Greg Balic

## Important Note

Tasks added or edited during program execution are stored in the running Prolog knowledge base. The current implementation does not permanently save these changes after the program is closed.

## Sources and Acknowledgment

This project was developed using SWI-Prolog. AI assistance from OpenAI ChatGPT was used for programming guidance, code review support, and documentation preparation. The project team is responsible for reviewing and verifying the final implementation.

**SWI-Prolog Documentation:** https://www.swi-prolog.org/pldoc/
