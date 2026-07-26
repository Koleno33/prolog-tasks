% Главная точка входа в программу
play :-
    write('ИГРА БАШЕ'), nl,
    display_rules,
    start_game.

% Вывод правил игры
display_rules :-
    write('Правила игры:'), nl,
    write('1. На столе находится N предметов.'), nl,
    write('2. Игроки по очереди берут от 1 до K предметов.'), nl,
    write('3. Последний взявший предмет выигрывает.'), nl,
    write('4. Компьютер играет по оптимальной стратегии.'), nl, nl.

% Чтение числа
read_number(Prompt, Number) :-
    write(Prompt),
    read_line_to_string(user_input, InputString),
    string_to_number(InputString, Number),
    integer(Number),
    Number > 0.

read_number(Prompt, Number) :-
    write('Пожалуйста, введите целое положительное число.'), nl,
    read_number(Prompt, Number).

% Чтение ответа
read_yes_no(Prompt, Answer) :-
    write(Prompt),
    read_line_to_string(user_input, InputString),
    string_lower(InputString, LowerInput),
    check_yes_no(LowerInput, Answer).

check_yes_no(LowerInput, yes) :-
    is_yes(LowerInput).

check_yes_no(LowerInput, no) :-
    is_no(LowerInput).

check_yes_no(_, Answer) :-
    write('Пожалуйста, напишите "да"/"д" или "нет"/"н".'), nl,
    read_yes_no(Prompt, Answer).

% Проверка ответов 
is_yes("да").
is_yes("д").

is_no("нет").
is_no("н").

% Преобразование строки в число
string_to_number(String, Number) :-
    string_chars(String, Chars),
    string_to_number_helper(Chars, 0, Number).

string_to_number_helper([], Acc, Acc).

string_to_number_helper([Char|Rest], Acc, Number) :-
    char_code(Char, Code),
    Code >= 48,
    Code =< 57,
    Digit is Code - 48,
    NewAcc is Acc * 10 + Digit,
    string_to_number_helper(Rest, NewAcc, Number).

% Преобразование строки в нижний регистр
string_lower(String, Lower) :-
    string_chars(String, Chars),
    lower_chars(Chars, LowerChars),
    string_chars(Lower, LowerChars).

% Преобразование списка символов в нижний регистр
lower_chars([], []).

lower_chars([Char|Rest], [LowerChar|LowerRest]) :-
    lower_char(Char, LowerChar),
    lower_chars(Rest, LowerRest).

lower_char(Char, LowerChar) :-
    char_code(Char, Code),
    check_uppercase(Code, LowerChar).

% Проверка, является ли символ заглавной буквой
check_uppercase(Code, LowerChar) :-
    Code >= 65,
    Code =< 90,
    LowerCode is Code + 32,
    char_code(LowerChar, LowerCode).

check_uppercase(Code, Char) :-
    (Code < 65 ; Code > 90),
    char_code(Char, Code).

% Начало новой игры
start_game :-
    ask_game_params(Total, MaxTake, FirstPlayer),
    initial_state(Total, FirstPlayer, MaxTake, State),
    game_loop(State).

% Запрос параметров игры
ask_game_params(Total, MaxTake, FirstPlayer) :-
    nl,
    read_number('Введите общее количество предметов (N): ', Total),
    read_max_take(Total, MaxTake),
    ask_first_player(FirstPlayer),
    validate_params(Total, MaxTake, FirstPlayer).

% Чтение максимального взятия с проверкой
read_max_take(Total, MaxTake) :-
    read_number('Введите максимальное количество предметов за ход (K, K < N): ', MaxTakeInput),
    check_max_take(Total, MaxTakeInput, MaxTake).

check_max_take(Total, MaxTakeInput, MaxTake) :-
    MaxTakeInput < Total,
    MaxTake = MaxTakeInput.

check_max_take(Total, _, MaxTake) :-
    write('K должен быть меньше N.'), nl,
    read_max_take(Total, MaxTake).

% Запрос, кто ходит первым
ask_first_player(FirstPlayer) :-
    read_yes_no('Хотите ходить первым? ("да"/"нет"): ', Answer),
    set_first_player(Answer, FirstPlayer).

set_first_player(yes, human).
set_first_player(no, computer).

% Проверка корректности параметров
validate_params(Total, MaxTake, _) :-
    Total > 0,
    MaxTake > 0,
    MaxTake < Total.

validate_params(_, _, _) :-
    write('Некорректные параметры игры!'), nl,
    ask_game_params(Total, MaxTake, FirstPlayer).

% Состояние: state(Remaining, Player, MaxTake, History)
% Remaining - сколько предметов осталось
% Player - чей ход (human/computer)
% MaxTake - максимальный взятие за ход
% History - история ходов в формате [кто-сколько, ...]

% Создание начального состояния
initial_state(Total, FirstPlayer, MaxTake, state(Total, FirstPlayer, MaxTake, [])).

% Отображение текущего состояния игры
display_state(state(Remaining, Player, MaxTake, History)) :-
    nl,
    write('Текущее состояние игры.'), nl,
    write('Осталось предметов: '), write(Remaining), nl,
    display_board(Remaining),
    write('Максимально можно взять за ход: '), write(MaxTake), nl,
    display_current_player(Player),
    check_display_history(History),
    nl.

% Проверка и отображение истории
check_display_history([]).

check_display_history(History) :-
    History \= [],
    display_history(History).

% Визуализация предметов
display_board(N) :-
    write('Предметы: '),
    display_items(N),
    nl.

display_items(0).

display_items(N) :-
    N > 0,
    write('[O] '),
    Next is N - 1,
    display_items(Next).

% Чей сейчас ход
display_current_player(human) :-
    write('Сейчас ходит: ЧЕЛОВЕК'), nl.

display_current_player(computer) :-
    write('Сейчас ходит: КОМПЬЮТЕР'), nl.

% Вывод истории ходов
display_history(History) :-
    write('История ходов:'), nl,
    reverse(History, ReversedHistory),
    display_history_items(ReversedHistory, 1).

display_history_items([], _).

display_history_items([Player-Count|Rest], Num) :-
    format('  ~w. ~w взял ~w предмет(ов)', [Num, Player, Count]), nl,
    NextNum is Num + 1,
    display_history_items(Rest, NextNum).

% Перевернуть список
reverse(List, Reversed) :-
    reverse_helper(List, [], Reversed).

reverse_helper([], Acc, Acc).

reverse_helper([H|T], Acc, Reversed) :-
    reverse_helper(T, [H|Acc], Reversed).

% Игровой цикл
game_loop(state(0, Player, _, History)) :-
    display_winner(Player, History).

game_loop(State) :-
    display_state(State),
    get_move(State, Move),
    update_state(State, Move, NewState),
    game_loop(NewState).

% Получение хода от игрока
get_move(state(Remaining, Player, MaxTake, _), Move) :-
    get_move_by_player(Player, Remaining, MaxTake, Move).

get_move_by_player(human, Remaining, MaxTake, Move) :-
    human_move(Remaining, MaxTake, Move).

get_move_by_player(computer, Remaining, MaxTake, Move) :-
    computer_move(Remaining, MaxTake, Move).

% Ход человека
human_move(Remaining, MaxTake, Move) :-
    repeat,
    read_number('Ваш ход (сколько предметов берете?): ', InputMove),
    check_valid_move(InputMove, Remaining, MaxTake, Move).

% Проверка допустимости хода
check_valid_move(InputMove, Remaining, MaxTake, Move) :-
    valid_move(InputMove, Remaining, MaxTake),
    Move = InputMove.

check_valid_move(InputMove, Remaining, MaxTake, Move) :-
    \+ valid_move(InputMove, Remaining, MaxTake),
    format('Недопустимый ход! Можно взять от 1 до ~w предметов, но не больше чем осталось (~w).', 
           [MaxTake, Remaining]), nl,
    fail.

% Ход компьютера
computer_move(Remaining, MaxTake, Move) :-
    write('Компьютер думает...'), nl,
    optimal_move(Remaining, MaxTake, Move),
    format('Компьютер берет ~w предмет(ов).', [Move]), nl.

% Проверка допустимости хода
valid_move(Move, Remaining, MaxTake) :-
    integer(Move),
    Move >= 1,
    Move =< MaxTake,
    Move =< Remaining.

% Оптимальный ход по стратегии Баше
optimal_move(Remaining, MaxTake, Move) :-
    Mod is Remaining mod (MaxTake + 1),
    check_mod_for_move(Mod, Remaining, MaxTake, Move).

check_mod_for_move(0, Remaining, _, Move) :-
    calculate_min_move(Remaining, Move).

check_mod_for_move(Mod, _, _, Move) :-
    Mod > 0,
    Move = Mod.

% Вычисление минимального хода
calculate_min_move(Remaining, 1) :-
    Remaining >= 1.

calculate_min_move(Remaining, Remaining) :-
    Remaining < 1.

% Обновление состояния игры после хода
update_state(state(Remaining, Player, MaxTake, History), Move, 
             state(NewRemaining, NextPlayer, MaxTake, NewHistory)) :-
    NewRemaining is Remaining - Move,
    switch_player(Player, NextPlayer),
    player_name(Player, PlayerName),
    NewHistory = [PlayerName-Move|History].

% Смена игрока
switch_player(human, computer).

switch_player(computer, human).

%  Имя игрока для отображения
player_name(human, 'Человек').

player_name(computer, 'Компьютер').

% Объявление победителя
display_winner(LastPlayer, History) :-
    nl,
    write('КОНЕЦ ИГРЫ'), nl,
    player_name(LastPlayer, PlayerName),
    format('Победитель: ~w!', [PlayerName]), nl, nl,
    display_final_history(History).

% Итоговая история игры
display_final_history(History) :-
    reverse(History, ReversedHistory),
    length_list(ReversedHistory, TotalMoves),
    format('Всего сделано ходов: ~w', [TotalMoves]), nl,
    write('Полная история игры:'), nl,
    display_final_history_items(ReversedHistory, 1).

% Подсчет длины списка
length_list([], 0).

length_list([_|Tail], Length) :-
    length_list(Tail, TailLength),
    Length is TailLength + 1.

display_final_history_items([], _).

display_final_history_items([Player-Count|Rest], Num) :-
    format('  Ход ~w: ~w взял ~w предмет(ов)', [Num, Player, Count]), nl,
    NextNum is Num + 1,
    display_final_history_items(Rest, NextNum).

% read_line_to_string/2 - Чтение строки с консоли
read_line_to_string(Stream, String) :-
    read_line_to_codes(Stream, Codes),
    check_codes_for_string(Codes, String).

check_codes_for_string(end_of_file, "").

check_codes_for_string(Codes, String) :-
    Codes \= end_of_file,
    codes_to_string(Codes, String).

% codes_to_string/2 - Преобразование кодов в строку
codes_to_string(Codes, String) :-
    codes_to_atom(Codes, Atom),
    atom_string(Atom, String).

% codes_to_atom/2 - Преобразование кодов в атом
codes_to_atom([], '').

codes_to_atom([Code|Rest], Atom) :-
    codes_to_atom_rest(Rest, Code, Atom).

codes_to_atom_rest([], Code, Atom) :-
    char_code(Char, Code),
    atom_chars(Atom, [Char]).

codes_to_atom_rest([NextCode|RestCodes], Code, Atom) :-
    char_code(Char, Code),
    codes_to_atom(RestCodes, RestAtom),
    atom_chars(RestAtom, RestChars),
    atom_chars(Atom, [Char|RestChars]).

% string_chars/2 - Преобразование строки в список символов
string_chars(String, Chars) :-
    atom_string(Atom, String),
    atom_chars(Atom, Chars).

% atom_string/2 - Преобразование атома в строку и обратно
atom_string(Atom, String) :-
    atom(Atom),
    atom_chars(Atom, Chars),
    string_chars(String, Chars).

atom_string(Atom, String) :-
    string(String),
    atom_string(Atom, String).

% format/2 - Упрощенная реализация format для базовых случаев
format(Format, Args) :-
    write_formatted(Format, Args).

write_formatted(Format, []) :-
    write(Format).

write_formatted(Format, [Arg|Rest]) :-
    split_format(Format, '~w', Before, After),
    write(Before),
    write(Arg),
    write_formatted(After, Rest).

write_formatted(Format, Args) :-
    \+ contains_format(Format),
    write(Format).

% Вспомогательные предикаты для format
split_format(String, Pattern, Before, After) :-
    string_chars(String, Chars),
    string_chars(Pattern, PatternChars),
    split_chars(Chars, PatternChars, BeforeChars, AfterChars),
    string_chars(Before, BeforeChars),
    string_chars(After, AfterChars).

split_chars(Chars, Pattern, Before, After) :-
    append(Before, PatternRest, Chars),
    append(Pattern, After, PatternRest).

contains_format(String) :-
    string_chars(String, Chars),
    member('~', Chars).

% Проверка принадлежности элемента списку
member(X, [X|_]).
member(X, [_|Tail]) :-
    member(X, Tail).

% Соединение списков
append([], L, L).
append([H|T], L, [H|R]) :-
    append(T, L, R).

