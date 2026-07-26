% Главный игровой предикат
play() :-
    write('ИГРА БАШЕ'), nl,
    display_rules,
    start_game.

% Вывод правил игры
display_rules :-
    write('Правила игры:'), nl,
    write('1. На столе находится N спичек.'), nl,
    write('2. Игроки по очереди берут от 1 до K спичек.'), nl,
    write('3. Проигрывает тот, кому нечего брать.'), nl,
    write('4. Компьютер играет по оптимальной стратегии.'), nl, nl.

% Чтение числа
read_number(Prompt, Number) :-
    write(Prompt),
    read(Input),
    check_number(Input, Number).

check_number(Number, Number) :-
    integer(Number),
    Number > 0.

check_number(_, Number) :-
    read_number('Пожалуйста, введите целое положительное число.\n', Number).

% Чтение ответа
read_yes_no(Prompt, Answer) :-
    write(Prompt),
    read(Input),
    check_yes_no(Input, Answer).

check_yes_no(да, yes).
check_yes_no(д, yes).
check_yes_no(нет, no).
check_yes_no(н, no).

check_yes_no(_, Answer) :-
    read_yes_no('Пожалуйста, напишите "да"/"д" или "нет"/"н".\n', Answer).

% Начало новой игры
start_game :-
    ask_game_params(Total, MaxTake, FirstPlayer),
    initial_state(Total, FirstPlayer, MaxTake, State),
    game_loop(State).

% Запрос параметров игры
ask_game_params(Total, MaxTake, FirstPlayer) :-
    nl,
    read_number('Введите общее количество спичек (N): ', Total),
    read_max_take(Total, MaxTake),
    ask_first_player(FirstPlayer),
    validate_params(Total, MaxTake, FirstPlayer).

% Чтение максимального взятия с проверкой
read_max_take(Total, MaxTake) :-
    read_number('Введите максимальное количество спичек за ход (K, K < N): ', MaxTakeInput),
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
validate_params(Total, MaxTake, FirstPlayer) :-
    write('Некорректные параметры игры!'), nl,
    ask_game_params(Total, MaxTake, FirstPlayer).

% Состояние: state(Remaining, Player, MaxTake, History)
% Remaining - сколько спичек осталось
% Player - чей ход (human/computer)
% MaxTake - максимальный взятие за ход
% History - история ходов в формате [кто-сколько, ...]

% Создание начального состояния
initial_state(Total, FirstPlayer, MaxTake, state(Total, FirstPlayer, MaxTake, [])).

% Отображение текущего состояния игры
display_state(state(Remaining, Player, MaxTake, History)) :-
    nl,
    write('Осталось спичек: '), write(Remaining), nl,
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

% Визуализация спичек
display_board(N) :-
    write('Спички: '),
    display_matches(N),
    nl.

display_matches(0).

display_matches(N) :-
    N > 0,
    write('| '),
    Next is N - 1,
    display_matches(Next).

% Чей сейчас ход
display_current_player(human) :-
    write('Сейчас ходит: ЧЕЛОВЕК'), nl.

display_current_player(computer) :-
    write('Сейчас ходит: КОМПЬЮТЕР'), nl.

% Вывод истории ходов
display_history(History) :-
    write('История ходов:'), nl,
    reverse(History, ReversedHistory),
    display_matches_history(ReversedHistory, 1).

display_matches_history([], _).

display_matches_history([Player-Count|Rest], Num) :-
    write('  '), write(Num), write('. '), write(Player), write(' взял '), write(Count), write(' спичек'), nl,
    NextNum is Num + 1,
    display_matches_history(Rest, NextNum).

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
    read_number('Сколько спичек берете?: ', InputMove),
    check_valid_move(InputMove, Remaining, MaxTake, Move).

% Проверка допустимости хода
check_valid_move(InputMove, Remaining, MaxTake, Move) :-
    valid_move(InputMove, Remaining, MaxTake),
    Move = InputMove.
check_valid_move(InputMove, Remaining, MaxTake, _) :-
    not(valid_move(InputMove, Remaining, MaxTake)),
    write('Недопустимый ход! Можно взять от 1 до '), write(MaxTake),
    write(' спичек, но не больше чем осталось ('), write(Remaining), write(').'), nl,
    fail.

% Ход компьютера
computer_move(Remaining, MaxTake, Move) :-
    write('Компьютер думает...'), nl,
    optimal_move(Remaining, MaxTake, Move),
    write('Компьютер берет '), write(Move), write(' спичек.'), nl.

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
update_state(state(Remaining, Player, MaxTake, History), Move, state(NewRemaining, NextPlayer, MaxTake, NewHistory)) :-
    NewRemaining is Remaining - Move,
    switch_player(Player, NextPlayer),
    player_name(Player, PlayerName),
    NewHistory = [PlayerName-Move|History].

% Смена игрока
switch_player(human, computer).

switch_player(computer, human).

% Имя игрока для отображения
player_name(human, 'Человек').

player_name(computer, 'Компьютер').

% Объявление победителя
display_winner(LastPlayer, History) :-
    nl,
    write('КОНЕЦ ИГРЫ'), nl,
    player_name(LastPlayer, PlayerName),
    write('Победитель: '), write(PlayerName), write('!'), nl, nl,
    display_final_history(History).

% Итоговая история игры
display_final_history(History) :-
    reverse(History, ReversedHistory),
    length_list(ReversedHistory, TotalMoves),
    write('Всего сделано ходов: '), write(TotalMoves), nl,
    write('Полная история игры:'), nl,
    display_final_matches_history(ReversedHistory, 1).

% Подсчет длины списка
length_list([], 0).

length_list([_|Tail], Length) :-
    length_list(Tail, TailLength),
    Length is TailLength + 1.

display_final_matches_history([], _).

display_final_matches_history([Player-Count|Rest], Num) :-
    write('  Ход '), write(Num), write(': '), write(Player), write(' взял '), write(Count), write(' спичек'), nl,
    NextNum is Num + 1,
    display_final_matches_history(Rest, NextNum).
