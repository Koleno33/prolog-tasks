const(field_size, 10).
const(foxes_count, 5).

%% Главный игровой предикат 
make_game() :-
  const(field_size, FieldSize),
  const(foxes_count, FoxesCount),
  create_field(FieldSize, FieldSize, 0, Field),
  create_field(FieldSize, FieldSize, "X", Buffer),
  place_foxes(Field, FieldSize, FoxesCount, FieldFoxes),
  %write("Позиции лис на игровом поле:\n"),
  %show_field(FieldFoxes),
  %nl,
  write("Игровое поле:\n"),
  make_user_move(FieldFoxes, Buffer, FoxesCount, 0, FieldSize),
  !.

%% Предикат для хода пользователя
make_user_move(_, Buffer, 0, MovesCount, _) :-
  show_field(Buffer),
  nl,
  write("Вы смогли найти всех лис за "),
  write(MovesCount),
  write(" ходов. "),
  write("Поздравляем с победой!"),
  nl.
make_user_move(FieldFoxes, Buffer, FoxesCount, MovesCount, FieldMax) :-
  show_field(Buffer),
  nl,
  write("Осталось лис: "),
  write(FoxesCount),
  write(".\n"),
  nl,
  ask_user(FieldMax, X, Y),
  coords_to_point(X, Y, point(X1, Y1)),
  % смотрим, не открывали ли эту точку раньше
  get_row(Buffer, Y1, BufferRow),
  get_element(BufferRow, X1, "X"),
  % получаем количество лис в точке
  get_row(FieldFoxes, Y1, Row),
  get_element(Row, X1, FoxesAtPoint),
  update_buffer(FieldFoxes, point(X1, Y1), FoxesAtPoint, Buffer, FoxesCount, NewBuffer, NewFoxesCount),
  NewMovesCount is MovesCount + 1,
  make_user_move(FieldFoxes, NewBuffer, NewFoxesCount, NewMovesCount, FieldMax).
make_user_move(FieldFoxes, Buffer, FoxesCount, MovesCount, FieldMax) :-
  write("Пожалуйста, выберите другую точку. Эта точка уже открыта.\n\n"),
  make_user_move(FieldFoxes, Buffer, FoxesCount, MovesCount, FieldMax).

% вспомогательный предикат для обновления пользовательского буфера
update_buffer(FieldFoxes, point(X, Y), 0, Buffer, FoxesCount, NewBuffer, FoxesCount) :-
  % нет лис в выбранной точке: считаем лис на всех прямых и записываем в буфер
  calc_foxes(FieldFoxes, point(X, Y), TotalFoxes),
  place_atom(Buffer, Y, X, TotalFoxes, NewBuffer).
update_buffer(_, point(X, Y), FoxesAtPoint, Buffer, FoxesCount, NewBuffer, NewFoxesCount) :-
  % лисы в выбранной точке есть
  NewFoxesCount is FoxesCount - FoxesAtPoint,
  atom_concat('F', FoxesAtPoint, FoxesAtom),
  % записываем их количество в буфер пользователя
  place_atom(Buffer, Y, X, FoxesAtom, NewBuffer).

% вспомогательный предикат для получения пользовательского ввода координат
ask_user(Max, X, Y) :-
  write('Введите координату X: '),
  read(X),
  number(X),
  X > 0,
  X =< Max, 
  write('Введите координату Y: '),
  read(Y),
  number(Y),
  Y > 0,
  Y =< Max, 
  nl,
  !.
ask_user(Max, X, Y) :- 
  write('Неверный ввод! Пожалуйста, вводите целые числа от 1 до '),
  write(Max),
  write('.'),
  nl,
  nl,
  ask_user(Max, X, Y).

%% Предикат для подсчета лис на пересечениях в заданной точке поля
calc_foxes(Field, point(X, Y), Result) :-
  calc_foxes_md(Field, point(X, Y), FoxesMD),
  calc_foxes_v(Field, point(X, Y), FoxesV),
  calc_foxes_ad(Field, point(X, Y), FoxesAD),
  calc_foxes_h(Field, point(X, Y), FoxesH),
  Result is FoxesMD + FoxesV + FoxesAD + FoxesH,
  !.

%% Предикат для подсчета лис на горизонтали
calc_foxes_h(Field, point(X, Y), Result) :-
  const(field_size, Size),
  calc_foxes_h(Field, 0, Size, point(X, Y), 0, Result).
calc_foxes_h(Field, I, Size, point(X, Y), Acc, Result) :-
  I = X,
  I1 is I + 1,
  calc_foxes_h(Field, I1, Size, point(X, Y), Acc, Result).
calc_foxes_h(_, I, Size, _, Acc, Acc) :-
  I >= Size.
calc_foxes_h(Field, I, Size, point(X, Y), Acc, Result) :-
  I < Size,
  get_row(Field, Y, Row),
  get_element(Row, I, El),
  I1 is I + 1,
  NewAcc is Acc + El,
  calc_foxes_h(Field, I1, Size, point(X, Y), NewAcc, Result).

%% Предикат для подчсета лис на вертикали
calc_foxes_v(Field, point(X, Y), Result) :-
  const(field_size, Size),
  calc_foxes_v(Field, 0, Size, point(X, Y), 0, Result).
calc_foxes_v(Field, I, Size, point(X, Y), Acc, Result) :-
  I = Y,
  I1 is I + 1,
  calc_foxes_v(Field, I1, Size, point(X, Y), Acc, Result).
calc_foxes_v(_, I, Size, _, Acc, Acc) :-
  I >= Size.
calc_foxes_v(Field, I, Size, point(X, Y), Acc, Result) :-
  I < Size,
  get_row(Field, I, Row),
  get_element(Row, X, El),
  I1 is I + 1,
  NewAcc is Acc + El,
  calc_foxes_v(Field, I1, Size, point(X, Y), NewAcc, Result).

%% Предикат для подсчета лис на главной диагонали
calc_foxes_md(Field, point(X, Y), Result) :-
  const(field_size, Size),
  calc_foxes_md(Field, 0, Size, point(X, Y), 0, Result).
calc_foxes_md(_, I, Size, _, Acc, Acc) :-
  I >= Size.
calc_foxes_md(Field, I, Size, point(X, Y), Acc, Result) :-
  I < Size,
  % I - J = Y - X
  J is I - (Y - X),
  % проверка на выбранную точку
  X \= J,
  % проверка на границы
  J >= 0, J < Size,
  get_row(Field, I, Row),
  get_element(Row, J, El),
  I1 is I + 1,
  NewAcc is Acc + El,
  calc_foxes_md(Field, I1, Size, point(X, Y), NewAcc, Result).
calc_foxes_md(Field, I, Size, point(X, Y), Acc, Result) :-
  I < Size,
  I1 is I + 1,
  calc_foxes_md(Field, I1, Size, point(X, Y), Acc, Result).

%% Предикат для подсчета лис на побочной диагонали
calc_foxes_ad(Field, point(X, Y), Result) :-
  const(field_size, Size),
  calc_foxes_ad(Field, 0, Size, point(X, Y), 0, Result).
calc_foxes_ad(_, I, Size, _, Acc, Acc) :-
  I >= Size.
calc_foxes_ad(Field, I, Size, point(X, Y), Acc, Result) :-
  I < Size,
  % I + J = Y + X
  J is Y + X - I,
  % проверка на выбранную точку
  X \= J,
  % проверка на границы
  J >= 0, J < Size,
  get_row(Field, I, Row),
  get_element(Row, J, El),
  I1 is I + 1,
  NewAcc is Acc + El,
  calc_foxes_ad(Field, I1, Size, point(X, Y), NewAcc, Result).
calc_foxes_ad(Field, I, Size, point(X, Y), Acc, Result) :-
  I < Size,
  I1 is I + 1,
  calc_foxes_ad(Field, I1, Size, point(X, Y), Acc, Result).

% вспомогательный предикат для получения строки по индексу
get_row([ Row | _ ], 0, Row).
get_row([ _ | Rows ], Y, Row) :-
    Y > 0,
    Y1 is Y - 1,
    get_row(Rows, Y1, Row).

% вспомогательный предикат для получения столбца по индексу
get_column([], _, []).
get_column([ Row | Rows ], X, [ Elem | Column ]) :-
    get_element(Row, X, Elem),
    get_column(Rows, X, Column).

% вспомогательный предикат для получения элемента списка по индексу
get_element([ El | _ ], 0, El).
get_element([ _ | List ], I, El) :-
    I > 0,
    I1 is I - 1,
    get_element(List, I1, El).

%% Предикат для создания игрового поля
create_field(0, _, _, []) :- !.
create_field(RowsN, ColumnsN, Atom, [ Row | T ]) :-
  RowsN > 0,
  RowsN1 is RowsN - 1,
  create_row(ColumnsN, Atom, Row),
  create_field(RowsN1, ColumnsN, Atom, T).

% вспомогательный предикат для создания строки поля
create_row(0, _, []) :- !.
create_row(ColumnsN, Atom, [ Atom | T ]) :-
  ColumnsN > 0,
  NewColumnsN is ColumnsN - 1,
  create_row(NewColumnsN, Atom, T).

%% Предикат для случайного размещения лис
place_foxes(Field, Size, FoxesCount, NewField) :-
  FoxesCount > 0,
  NewFoxesCount is FoxesCount - 1,
  random(0, Size, Column),
  random(0, Size, Row),
  place_fox(Field, Row, Column, RandField),
  place_foxes(RandField, Size, NewFoxesCount, NewField).
place_foxes(Field, _, 0, Field).

%% Предикат для размещения одной лисы
place_fox(Field, RowN, ColumnN, Result) :-
  place_fox_row(Field, 0, RowN, ColumnN, [], Result), !.

% вспомогательный предикат для выбора заданной по индексу строки
place_fox_row(Field, CurrentRow, ChosenRow, ChosenColumn, FieldStart, R) :-
  CurrentRow < ChosenRow,
  Field = [ H | T ],
  NewRow is CurrentRow + 1,
  append(FieldStart, [ H ], NewField),
  place_fox_row(T, NewRow, ChosenRow, ChosenColumn, NewField, R).
place_fox_row(Field, _, _, ChosenColumn, FieldStart, R) :-
  Field = [ Row | OtherRows ],
  place_fox_col(Row, 0, ChosenColumn, [], NewRow),
  append([ NewRow ], OtherRows, FieldEnd),
  append(FieldStart, FieldEnd, R).

% вспомогательный предикат для увеличения заданного по индексу значения
place_fox_col(FieldRow, CurrentColumn, ChosenColumn, RowStart, R) :-
  CurrentColumn < ChosenColumn,
  FieldRow = [ H | T ],
  NewColumn is CurrentColumn + 1,
  append(RowStart, [ H ], NewRow),
  place_fox_col(T, NewColumn, ChosenColumn, NewRow, R).
place_fox_col(FieldRow, _, _, RowStart, R) :-
  FieldRow = [ H | T ],
  NewH is H + 1,
  append([ NewH ], T, RowEnd),
  append(RowStart, RowEnd, R).

%% Предикат для размещения атома по индексам
place_atom(Field, Row, Column, Atom, NewField) :-
  place_atom_row(Field, 0, Row, Column, Atom, NewField), !.

% вспомогательный предикат для поиска строки атома
place_atom_row([], _, _, _, _, []).
place_atom_row(FieldStart, CurrentRow, RowN, ColumnN, Atom, [ NewRow | FieldEnd ]) :-
  CurrentRow = RowN,
  FieldStart = [ H | T ],
  NewRowN is CurrentRow + 1,
  place_atom_col(H, 0, ColumnN, Atom, NewRow),
  place_atom_row(T, NewRowN, RowN, ColumnN, Atom, FieldEnd).
place_atom_row(FieldStart, CurrentRow, RowN, ColumnN, Atom, [ H | FieldEnd ]) :-
  FieldStart = [ H | T ],
  NewRowN is CurrentRow + 1,
  place_atom_row(T, NewRowN, RowN, ColumnN, Atom, FieldEnd).

% вспомогательный предикат для размещения в строке
place_atom_col([], _, _, _, []).
place_atom_col(RowStart, CurrentColumn, ColumnN, Atom, [ Atom | RowEnd ]) :-
  CurrentColumn = ColumnN,
  RowStart = [ _ | T ],
  NewCol is CurrentColumn + 1,
  place_atom_col(T, NewCol, ColumnN, Atom, RowEnd).
place_atom_col(RowStart, CurrentColumn, ColumnN, Atom, [ H | RowEnd ]) :-
    RowStart = [ H | T ],
  NewCol is CurrentColumn + 1,
  place_atom_col(T, NewCol, ColumnN, Atom, RowEnd).

%% предикат для вывода игрового поля на экран
show_field(Field) :-
  const(field_size, FieldSize),
  MaxNumber is FieldSize + 1,
  write("Y\\X\t"),
  show_numbers_line(1, MaxNumber),
  nl,
  show_field(Field, 1).
show_field([], _) :- !.
show_field([ Row | OtherRows ], Index) :-
  write(Index),
  write("\t"),
  show_row(Row),
  write("\n"),
  NewIndex is Index + 1,
  show_field(OtherRows, NewIndex).

% вспомогательный предикат для вывода строки
show_row([]) :- !.
show_row([ H | T ]) :- 
  write(H),
  write("\t"),
  show_row(T).

% вспомогательный предикат для вывода строки с номерами для игрового поля
show_numbers_line(Max, Max) :- !.
show_numbers_line(Index, Max) :-
  write(Index),
  write("\t"),
  NewIndex is Index + 1,
  show_numbers_line(NewIndex, Max).
  
%% Преобразование пользовательских координат (X,Y) в точку
coords_to_point(X, Y, point(ToX, ToY)) :-
  ToX is X - 1,
  ToY is Y - 1.

