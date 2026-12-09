
:- use_module(library(readutil)).
:- use_module(library(lists)).
:- use_module(library(ansi_term)).

:- dynamic task/7.
:- dynamic next_task_number/1.

% =========================================================
% STUDENT STUDY PLANNER
% Console-based application using SWI-Prolog
%
% task(ID, TaskName, Subject, DaysLeft,
%      Difficulty, Status, StudyHours).
% =========================================================


% -------------------- KNOWLEDGE BASE --------------------

task(task1, 'Programming Assignment', programming, 1, difficult, pending, 3).
task(task2, 'Research Paper', research, 5, moderate, pending, 2).
task(task3, 'Reading Activity', english, 7, easy, pending, 1).
task(task4, 'Database Quiz', database, 2, difficult, pending, 2).
task(task5, 'Math Exercises', mathematics, 3, moderate, completed, 1).
task(task6, 'Operating Systems Activity', operating_systems, 4, moderate, pending, 2).
task(task7, 'Database Systems', database, 5, difficult, pending, 4).
task(task8, 'Software Engineering Report', software_engineering, 5, difficult, pending, 3).
task(task9, 'Computer Networking Activity', computer_networking, 2, easy, pending, 4).
task(task10, 'Information Security Review', information_security, 3, difficult, pending, 3).

next_task_number(11).


% -------------------- RESPONSIVE CONSOLE DESIGN --------------------

console_width(Width) :-
    catch(tty_size(DetectedWidth, _), _, fail),
    integer(DetectedWidth),
    DetectedWidth >= 60,
    !,
    Width = DetectedWidth.

console_width(130).


print_black_bold(Text) :-
    ansi_format([bold, fg(black)], '~w', [Text]).


print_blue(Text) :-
    ansi_format([bold, fg(blue)], '~w', [Text]).


print_centered(Text) :-
    console_width(Width),
    text_length(Text, Length),
    Remaining is max(0, Width - Length),
    Left is Remaining // 2,
    print_spaces(Left),
    print_black_bold(Text),
    nl.


print_full_rule :-
    console_width(Width),
    print_repeated_blue('=', Width),
    nl.


print_full_dash :-
    console_width(Width),
    print_repeated_blue('-', Width),
    nl.


print_repeated_blue(_, 0) :- !.

print_repeated_blue(Character, Count) :-
    Count > 0,
    print_blue(Character),
    Remaining is Count - 1,
    print_repeated_blue(Character, Remaining).


text_length(Text, Length) :-
    ( string(Text)
    -> string_length(Text, Length)
    ;  atom(Text)
    -> atom_length(Text, Length)
    ;  with_output_to(string(Value), write(Text)),
       string_length(Value, Length)
    ).


print_title(Text) :-
    nl,
    print_full_rule,
    print_centered(Text),
    print_full_rule.


print_centered_plain(Text) :-
    console_width(Width),
    text_length(Text, Length),
    Remaining is max(0, Width - Length),
    Left is Remaining // 2,
    print_spaces(Left),
    print_black_bold(Text),
    nl.


% -------------------- PRIORITY HEADINGS --------------------

print_centered_priority_heading(Level, Heading) :-
    console_width(Width),
    text_length(Heading, Length),
    Remaining is max(0, Width - Length),
    Left is Remaining // 2,
    print_spaces(Left),
    print_priority_heading(Level, Heading).


print_priority_heading(high, Heading) :-
    ansi_format([bold, fg(red)], '~w', [Heading]),
    nl.

print_priority_heading(medium, Heading) :-
    ansi_format([bold, fg(yellow)], '~w', [Heading]),
    nl.

print_priority_heading(low, Heading) :-
    ansi_format([bold, fg(green)], '~w', [Heading]),
    nl.


% -------------------- COLORED TASK STATUS LABELS --------------------

% Pending tasks appear in yellow.
print_status(pending) :-
    ansi_format([bold, fg(yellow)], '[PENDING]', []).


% Completed tasks appear in green.
print_status(completed) :-
    ansi_format([bold, fg(green)], '[COMPLETED]', []).


% Fallback for an unexpected status.
print_status(Status) :-
    ansi_format([bold, fg(red)], '[~w]', [Status]).


% Print a centered colored status label.
print_centered_status(Status) :-
    status_label(Status, Label),
    console_width(Width),
    text_length(Label, Length),
    Remaining is max(0, Width - Length),
    Left is Remaining // 2,
    print_spaces(Left),
    print_status(Status),
    nl.


status_label(pending, '[PENDING]').
status_label(completed, '[COMPLETED]').
status_label(Status, Label) :-
    Status \== pending,
    Status \== completed,
    format(string(Label), '[~w]', [Status]).


% Print colored status inside the fixed-width task table.
print_status_cell(Status, Width) :-
    status_label(Status, Label),
    text_length(Label, Length),
    print_status(Status),
    ( Length < Width
    -> Spaces is Width - Length,
       print_spaces(Spaces)
    ;  write(' ')
    ).


% -------------------- PRIORITY RECOMMENDATION RULES --------------------

priority(ID, high) :-
    task(ID, _, _, Days, Difficulty, pending, _),
    ( Days =< 1
    ; Days =< 3, Difficulty == difficult
    ),
    !.

priority(ID, medium) :-
    task(ID, _, _, Days, Difficulty, pending, _),
    ( Days =< 5
    ; Difficulty == difficult
    ),
    !.

priority(ID, low) :-
    task(ID, _, _, _, _, pending, _).


% -------------------- PRIORITY EXPLANATIONS --------------------

priority_reason(ID, 'Deadline is today or tomorrow.') :-
    task(ID, _, _, Days, _, pending, _),
    Days =< 1,
    !.

priority_reason(ID, 'Difficult task with a close deadline.') :-
    task(ID, _, _, Days, difficult, pending, _),
    Days =< 3,
    !.

priority_reason(ID, 'Deadline is within five days.') :-
    task(ID, _, _, Days, _, pending, _),
    Days =< 5,
    !.

priority_reason(ID, 'Task is difficult and needs more attention.') :-
    task(ID, _, _, _, difficult, pending, _),
    !.

priority_reason(ID, 'Deadline is not urgent and difficulty is manageable.') :-
    task(ID, _, _, _, _, pending, _).


% -------------------- MAIN PROGRAM --------------------

main :-
    print_banner,
    menu_loop.


print_banner :-
    nl,
    print_full_rule,
    print_centered('STUDENT STUDY PLANNER'),
    print_centered('Organize your tasks. Manage your time.'),
    print_full_rule,
    nl.


% -------------------- MAIN MENU --------------------

menu_loop :-
    nl,
    print_full_rule,
    print_centered('MAIN MENU'),
    print_full_dash,
    print_centered('[1] Study Dashboard'),
    print_centered('[2] Add New Study Task'),
    print_centered('[3] View All Study Tasks'),
    print_centered('[4] Get Priority Recommendations'),
    print_centered('[5] Mark Task as Completed'),
    print_centered('[6] Search Task'),
    print_centered('[7] Filter Tasks'),
    print_centered('[8] Edit Task'),
    print_centered('[9] Sort Tasks by Deadline'),
    print_centered('[10] Exit'),
    print_full_rule,
    nl,
    write('Enter your choice: '),
    read_line_to_string(user_input, Input),
    handle_menu_choice(Input).


handle_menu_choice("1") :-
    !,
    show_dashboard,
    pause_screen,
    menu_loop.

handle_menu_choice("2") :-
    !,
    add_new_task,
    pause_screen,
    menu_loop.

handle_menu_choice("3") :-
    !,
    view_all_tasks,
    pause_screen,
    menu_loop.

handle_menu_choice("4") :-
    !,
    show_recommendations,
    pause_screen,
    menu_loop.

handle_menu_choice("5") :-
    !,
    mark_task_menu,
    pause_screen,
    menu_loop.

handle_menu_choice("6") :-
    !,
    search_task,
    pause_screen,
    menu_loop.

handle_menu_choice("7") :-
    !,
    filter_tasks,
    pause_screen,
    menu_loop.

handle_menu_choice("8") :-
    !,
    edit_task,
    pause_screen,
    menu_loop.

handle_menu_choice("9") :-
    !,
    sort_tasks_by_deadline,
    pause_screen,
    menu_loop.

handle_menu_choice("10") :-
    !,
    nl,
    print_full_rule,
    print_centered('Thank you for using Student Study Planner!'),
    print_centered('Good luck with your studies. Goodbye!'),
    print_full_rule,
    nl.

handle_menu_choice(_) :-
    print_centered('Invalid choice. Please enter a number from 1 to 10.'),
    pause_screen,
    menu_loop.


% -------------------- STUDY DASHBOARD --------------------

show_dashboard :-
    print_title('STUDY DASHBOARD'),

    findall(ID, task(ID, _, _, _, _, _, _), AllTasks),
    length(AllTasks, TotalTasks),

    findall(ID, task(ID, _, _, _, _, pending, _), PendingTasks),
    length(PendingTasks, PendingCount),

    findall(ID, task(ID, _, _, _, _, completed, _), CompletedTasks),
    length(CompletedTasks, CompletedCount),

    findall(ID,
        (task(ID, _, _, _, _, pending, _), priority(ID, high)),
        HighTasks),
    length(HighTasks, HighCount),

    findall(ID,
        (task(ID, _, _, _, _, pending, _),
         priority(ID, medium),
         \+ priority(ID, high)),
        MediumTasks),
    length(MediumTasks, MediumCount),

    findall(ID,
        (task(ID, _, _, _, _, pending, _),
         priority(ID, low),
         \+ priority(ID, high),
         \+ priority(ID, medium)),
        LowTasks),
    length(LowTasks, LowCount),

    findall(Hours,
        task(_, _, _, _, _, pending, Hours),
        HourList),
    sum_list(HourList, TotalStudyHours),

    nl,
    print_centered('TASK OVERVIEW'),
    print_full_dash,
    format_centered_value('Total Tasks', TotalTasks),
    format_centered_value('Pending Tasks', PendingCount),
    format_centered_value('Completed Tasks', CompletedCount),

    nl,
    print_centered('PRIORITY SUMMARY'),
    print_full_dash,
    format_centered_value('High Priority', HighCount),
    format_centered_value('Medium Priority', MediumCount),
    format_centered_value('Low Priority', LowCount),

    nl,
    print_centered('STUDY WORKLOAD'),
    print_full_dash,
    format(string(HourText), 'Estimated Study Hours: ~w hours', [TotalStudyHours]),
    print_centered(HourText),

    nl,
    print_full_rule,
    print_centered('END OF STUDY DASHBOARD'),
    print_full_rule,
    nl.


format_centered_value(Label, Value) :-
    format(string(Text), '~w: ~w', [Label, Value]),
    print_centered(Text).


% -------------------- ADD NEW STUDY TASK --------------------

add_new_task :-
    print_title('ADD NEW STUDY TASK'),

    read_non_empty_text('Task name: ', Name),
    read_non_empty_text('Subject: ', Subject),
    read_integer_at_least('Days before deadline (0 or more): ', 0, Days),
    read_difficulty(Difficulty),
    read_integer_at_least('Estimated study hours (1 or more): ', 1, Hours),

    create_task_id(ID),

    assertz(task(ID, Name, Subject, Days, Difficulty, pending, Hours)),

    nl,
    print_centered('[SUCCESS] Task has been added successfully.'),
    format_centered_value('Task Name', Name),
    format_centered_value('Task ID', ID),
    print_centered_status(pending).


create_task_id(ID) :-
    retract(next_task_number(Number)),
    format(atom(ID), 'task~w', [Number]),
    Next is Number + 1,
    assertz(next_task_number(Next)).


% -------------------- VIEW ALL STUDY TASKS --------------------

view_all_tasks :-
    print_title('ALL STUDY TASKS'),

    print_task_table_header,
    print_centered_plain('--------------------------------------------------------------------------------------------------------------'),

    findall(ID-Name-Subject-Days-Difficulty-Status-Hours,
        task(ID, Name, Subject, Days, Difficulty, Status, Hours),
        Tasks),

    ( Tasks = []
    -> print_centered('No study tasks found.')
    ;  forall(
           member(ID-Name-Subject-Days-Difficulty-Status-Hours, Tasks),
           print_task_table_row(
               ID, Name, Subject, Days,
               Difficulty, Status, Hours)
       )
    ),

    print_centered_plain('--------------------------------------------------------------------------------------------------------------'),
    print_centered('Note: PENDING is yellow; COMPLETED is green.'),
    print_full_rule,
    nl.


print_task_table_header :-
    make_table_row(
        'TASK ID', 'TASK NAME', 'SUBJECT', 'DAYS LEFT',
        'DIFFICULTY', 'STATUS', 'HOURS', Row),
    print_centered_plain(Row).


print_task_table_row(ID, Name, Subject, Days, Difficulty, Status, Hours) :-
    make_table_row_prefix(ID, Name, Subject, Days, Difficulty, Prefix),
    make_table_row_suffix(Hours, Suffix),
    console_width(ConsoleWidth),
    RowWidth = 114,
    Remaining is max(0, ConsoleWidth - RowWidth),
    Left is Remaining // 2,
    print_spaces(Left),
    write(Prefix),
    print_status_cell(Status, 14),
    write(Suffix),
    nl.


make_table_row_prefix(ID, Name, Subject, Days, Difficulty, Row) :-
    with_output_to(string(Row),
        ( print_cell(ID, 12),
          print_cell(Name, 32),
          print_cell(Subject, 22),
          print_cell(Days, 12),
          print_cell(Difficulty, 14)
        )).


make_table_row_suffix(Hours, Row) :-
    with_output_to(string(Row),
        print_cell(Hours, 8)).


make_table_row(ID, Name, Subject, Days, Difficulty, Status, Hours, Row) :-
    with_output_to(string(Row),
        ( print_cell(ID, 12),
          print_cell(Name, 32),
          print_cell(Subject, 22),
          print_cell(Days, 12),
          print_cell(Difficulty, 14),
          print_cell(Status, 14),
          print_cell(Hours, 8)
        )).


print_cell(Value, Width) :-
    with_output_to(atom(Text), write(Value)),
    atom_length(Text, Length),
    write(Text),
    ( Length < Width
    -> Spaces is Width - Length,
       print_spaces(Spaces)
    ;  write(' ')
    ).


print_spaces(0) :- !.

print_spaces(Number) :-
    write(' '),
    Remaining is Number - 1,
    print_spaces(Remaining).


% -------------------- PRIORITY RECOMMENDATIONS --------------------

show_recommendations :-
    print_title('PRIORITY RECOMMENDATIONS'),

    findall(ID-Name-Subject-Days-Difficulty-Hours-Priority-Reason,
        ( task(ID, Name, Subject, Days, Difficulty, pending, Hours),
          priority(ID, Priority),
          priority_reason(ID, Reason)
        ),
        Results),

    ( Results = []
    -> print_centered('There are no pending tasks. Great job!')
    ;  display_priority_group(high, 'HIGH PRIORITY', Results),
       display_priority_group(medium, 'MEDIUM PRIORITY', Results),
       display_priority_group(low, 'LOW PRIORITY', Results)
    ),

    print_full_rule,
    nl.


display_priority_group(Level, Heading, Results) :-
    nl,
    print_centered_priority_heading(Level, Heading),
    print_full_dash,

    findall(ID-Name-Subject-Days-Difficulty-Hours-Reason,
        member(ID-Name-Subject-Days-Difficulty-Hours-Level-Reason, Results),
        Group),

    ( Group = []
    -> print_centered('No tasks in this category.')
    ;  forall(
           member(ID-Name-Subject-Days-Difficulty-Hours-Reason, Group),
           ( format(string(T1), 'Task ID: ~w', [ID]),
             format(string(T2), 'Task: ~w', [Name]),
             format(string(T3), 'Subject: ~w', [Subject]),
             format(string(T4), 'Days before deadline: ~w', [Days]),
             format(string(T5), 'Difficulty: ~w', [Difficulty]),
             format(string(T6), 'Estimated study hours: ~w', [Hours]),
             format(string(T7), 'Reason: ~w', [Reason]),
             print_centered(T1),
             print_centered(T2),
             print_centered(T3),
             print_centered(T4),
             print_centered(T5),
             print_centered(T6),
             print_centered(T7),
             print_centered('..............................................................')
           )
       )
    ).


% -------------------- MARK TASK AS COMPLETED --------------------

mark_task_menu :-
    print_title('MARK TASK AS COMPLETED'),

    read_non_empty_text('Enter task ID (example: task1): ', Input),
    normalize_task_id(Input, ID),

    ( task(ID, Name, Subject, Days, Difficulty, pending, Hours)
    -> retract(task(ID, Name, Subject, Days, Difficulty, pending, Hours)),
       assertz(task(ID, Name, Subject, Days, Difficulty, completed, Hours)),
       format(string(Message), '[SUCCESS] "~w" is now marked as COMPLETED.', [Name]),
       print_centered(Message),
       print_centered_status(completed)

    ;  task(ID, _, _, _, _, completed, _)
    -> format(string(Message), '[NOTICE] ~w is already completed.', [ID]),
       print_centered(Message),
       print_centered_status(completed)

    ;  format(string(Message), '[ERROR] Task ID ~w was not found.', [ID]),
       print_centered(Message)
    ).


% -------------------- SEARCH STUDY TASK --------------------

search_task :-
    print_title('SEARCH TASK'),

    read_non_empty_text('Enter Task ID, Task Name, or Subject: ', Query),
    downcase_atom(Query, SearchQuery),

    findall(ID-Name-Subject-Days-Difficulty-Status-Hours,
        ( task(ID, Name, Subject, Days, Difficulty, Status, Hours),
          task_matches(SearchQuery, ID, Name, Subject)
        ),
        Results),

    nl,
    print_centered('SEARCH RESULTS'),
    print_full_dash,

    ( Results = []
    -> print_centered('No matching study tasks found.')
    ;  forall(
           member(ID-Name-Subject-Days-Difficulty-Status-Hours, Results),
           ( print_full_dash,
             print_task_details(ID, Name, Subject, Days,
                                Difficulty, Status, Hours)
           )
       ),
       length(Results, Count),
       format(string(CountText), 'Total matching tasks: ~w', [Count]),
       print_centered(CountText)
    ),

    print_full_rule,
    nl.


task_matches(Query, ID, Name, Subject) :-
    downcase_atom(ID, LowerID),
    downcase_atom(Name, LowerName),
    downcase_atom(Subject, LowerSubject),
    ( sub_atom(LowerID, _, _, _, Query)
    ; sub_atom(LowerName, _, _, _, Query)
    ; sub_atom(LowerSubject, _, _, _, Query)
    ).


print_task_details(ID, Name, Subject, Days, Difficulty, Status, Hours) :-
    format(string(T1), 'Task ID: ~w', [ID]),
    format(string(T2), 'Task Name: ~w', [Name]),
    format(string(T3), 'Subject: ~w', [Subject]),
    format(string(T4), 'Days Left: ~w', [Days]),
    format(string(T5), 'Difficulty: ~w', [Difficulty]),
    format(string(T7), 'Study Hours: ~w', [Hours]),
    print_centered(T1),
    print_centered(T2),
    print_centered(T3),
    print_centered(T4),
    print_centered(T5),
    print_centered('Status:'),
    print_centered_status(Status),
    print_centered(T7).


% -------------------- FILTER STUDY TASKS --------------------

filter_tasks :-
    print_title('FILTER STUDY TASKS'),

    nl,
    print_centered('FILTER BY STATUS'),
    print_centered('[1] All'),
    print_centered('[2] Pending'),
    print_centered('[3] Completed'),
    write('Enter status choice: '),
    read_line_to_string(user_input, StatusInput),
    status_filter_choice(StatusInput, StatusFilter),

    nl,
    print_centered('FILTER BY PRIORITY'),
    print_centered('[1] All'),
    print_centered('[2] High'),
    print_centered('[3] Medium'),
    print_centered('[4] Low'),
    write('Enter priority choice: '),
    read_line_to_string(user_input, PriorityInput),
    priority_filter_choice(PriorityInput, PriorityFilter),

    findall(ID-Name-Subject-Days-Difficulty-Status-Hours,
        ( task(ID, Name, Subject, Days, Difficulty, Status, Hours),
          status_filter_matches(StatusFilter, Status),
          priority_filter_matches(PriorityFilter, ID, Status)
        ),
        Results),

    nl,
    print_centered('FILTER RESULTS'),
    print_full_dash,

    ( Results = []
    -> print_centered('No tasks match the selected filters.')
    ;  print_task_table_header,
       print_centered_plain('--------------------------------------------------------------------------------------------------------------'),
       forall(
           member(ID-Name-Subject-Days-Difficulty-Status-Hours, Results),
           print_task_table_row(ID, Name, Subject, Days,
                                Difficulty, Status, Hours)
       ),
       print_centered_plain('--------------------------------------------------------------------------------------------------------------'),
       length(Results, Count),
       format(string(CountText), 'Total matching tasks: ~w', [Count]),
       print_centered(CountText)
    ),

    print_full_rule,
    nl.


status_filter_choice("1", all).
status_filter_choice("2", pending).
status_filter_choice("3", completed).
status_filter_choice(_, all) :-
    print_centered('Invalid choice. Defaulting to All statuses.').


priority_filter_choice("1", all).
priority_filter_choice("2", high).
priority_filter_choice("3", medium).
priority_filter_choice("4", low).
priority_filter_choice(_, all) :-
    print_centered('Invalid choice. Defaulting to All priorities.').


status_filter_matches(all, _).
status_filter_matches(Status, Status).


priority_filter_matches(all, _, _).

priority_filter_matches(Level, ID, pending) :-
    Level \== all,
    priority(ID, Level).

priority_filter_matches(_, _, completed) :-
    fail.


% -------------------- EDIT STUDY TASK --------------------

edit_task :-
    print_title('EDIT STUDY TASK'),

    read_non_empty_text('Enter the Task ID to edit: ', Input),
    normalize_task_id(Input, ID),

    ( task(ID, OldName, OldSubject, OldDays,
           OldDifficulty, Status, OldHours)
    ->
        nl,
        print_centered('CURRENT TASK DETAILS'),
        print_task_details(ID, OldName, OldSubject, OldDays,
                           OldDifficulty, Status, OldHours),

        nl,
        print_centered('Enter new values. Press ENTER to keep the current value.'),
        nl,

        read_optional_text('New task name: ', OldName, NewName),
        read_optional_text('New subject: ', OldSubject, NewSubject),
        read_optional_integer('New days before deadline: ', OldDays, 0, NewDays),
        read_optional_difficulty(
            'New difficulty (easy/moderate/difficult): ',
            OldDifficulty, NewDifficulty),
        read_optional_integer(
            'New estimated study hours: ', OldHours, 1, NewHours),

        retract(task(ID, OldName, OldSubject, OldDays,
                     OldDifficulty, Status, OldHours)),

        assertz(task(ID, NewName, NewSubject, NewDays,
                     NewDifficulty, Status, NewHours)),

        format(string(Message), '[SUCCESS] Task ~w has been updated.', [ID]),
        print_centered(Message),
        print_centered_status(Status)

    ;  format(string(Message), '[ERROR] Task ID ~w was not found.', [ID]),
       print_centered(Message)
    ).


read_optional_text(Prompt, CurrentValue, NewValue) :-
    write(Prompt),
    read_line_to_string(user_input, Input),
    normalize_space(string(Clean), Input),
    ( Clean = ""
    -> NewValue = CurrentValue
    ;  atom_string(NewValue, Clean)
    ).


read_optional_integer(Prompt, CurrentValue, Minimum, NewValue) :-
    write(Prompt),
    read_line_to_string(user_input, Input),
    normalize_space(string(Clean), Input),
    ( Clean = ""
    -> NewValue = CurrentValue
    ;  number_string(Value, Clean),
       integer(Value),
       Value >= Minimum
    -> NewValue = Value
    ;  format('Please enter a whole number greater than or equal to ~w.~n', [Minimum]),
       read_optional_integer(Prompt, CurrentValue, Minimum, NewValue)
    ).


read_optional_difficulty(Prompt, CurrentValue, NewValue) :-
    write(Prompt),
    read_line_to_string(user_input, Input),
    normalize_space(string(Clean), Input),
    string_lower(Clean, Lower),
    ( Clean = ""
    -> NewValue = CurrentValue
    ;  member(Lower, ["easy", "moderate", "difficult"])
    -> atom_string(NewValue, Lower)
    ;  writeln('Invalid difficulty. Enter easy, moderate, or difficult.'),
       read_optional_difficulty(Prompt, CurrentValue, NewValue)
    ).


% -------------------- SORT TASKS BY DEADLINE --------------------

sort_tasks_by_deadline :-
    print_title('SORT TASKS BY DEADLINE'),

    findall(
        Days-(ID-Name-Subject-Days-Difficulty-Status-Hours),
        task(ID, Name, Subject, Days, Difficulty, Status, Hours),
        TaskPairs
    ),

    keysort(TaskPairs, SortedTasks),

    ( SortedTasks = []
    -> print_centered('No study tasks found.')
    ;  print_task_table_header,
       print_centered_plain('--------------------------------------------------------------------------------------------------------------'),
       forall(
           member(_-(ID-Name-Subject-Days-Difficulty-Status-Hours), SortedTasks),
           print_task_table_row(ID, Name, Subject, Days,
                                Difficulty, Status, Hours)
       ),
       print_centered_plain('--------------------------------------------------------------------------------------------------------------'),
       print_centered('Tasks are arranged from the nearest to the farthest deadline.')
    ),

    print_full_rule,
    nl.


% -------------------- INPUT VALIDATION HELPERS --------------------

read_non_empty_text(Prompt, Value) :-
    write(Prompt),
    read_line_to_string(user_input, Input),
    normalize_space(string(Clean), Input),
    ( Clean = ""
    -> nl,
       print_centered('This field cannot be empty. Please try again.'),
       read_non_empty_text(Prompt, Value)
    ;  atom_string(Value, Clean)
    ).


read_integer_at_least(Prompt, Minimum, Number) :-
    write(Prompt),
    read_line_to_string(user_input, Input),
    normalize_space(string(Clean), Input),
    ( number_string(Value, Clean),
      integer(Value),
      Value >= Minimum
    -> Number = Value
    ;  format('Please enter a whole number greater than or equal to ~w.~n', [Minimum]),
       read_integer_at_least(Prompt, Minimum, Number)
    ).


read_difficulty(Difficulty) :-
    write('Difficulty (easy / moderate / difficult): '),
    read_line_to_string(user_input, Input),
    normalize_space(string(Clean), Input),
    string_lower(Clean, Lower),
    ( member(Lower, ["easy", "moderate", "difficult"])
    -> atom_string(Difficulty, Lower)
    ;  writeln('Invalid difficulty. Enter easy, moderate, or difficult.'),
       read_difficulty(Difficulty)
    ).


normalize_task_id(Input, ID) :-
    ( string(Input)
    -> normalize_space(string(Clean), Input),
       string_to_atom(Clean, ID)
    ;  ID = Input
    ).


pause_screen :-
    nl,
    write('Press ENTER to return to the main menu...'),
    read_line_to_string(user_input, _),
    nl.
