len([],0).
len([_|T], L) :- len(T, TL), L is TL + 1.

conc([], R, R).
conc([H|T], R, [H|TR]) :- conc(T, R, TR).

% список от 1 до N, второй от N до 1

onetoN(N, R) :- onetoN(N, 1, R), !.
onetoN(N, N, [N]) :- !.
onetoN(N, Count, [Count|T]) :- N > Count, NextCount is Count + 1, onetoN(N, NextCount, T).

ntoone(1, [1]) :- !.
ntoone(Count, [Count|T]) :- Count > 0, NextCount is Count - 1, ntoone(NextCount, T).

onetoN2(N, R) :- ntoone2(N, 1, [], R), !.
onetoN2(N, M, Acc, R) :- 
  M =< N, !,
  MNew is M + 1,
  ntoone2(N, MNew, [M|Acc], R).
onetoN2(_, _, R, R) :- !.

ntoone2(N, R) :- ntoone2(N, [], R), !.
ntoone2(0, R, R) :- !.
ntoone2(N, Acc, R) :-
  Next is N - 1,
  ntoone2(Next, [N|Acc], R).

% реверсия списка
reverse([H|T], R) :- reverse(L, [], R), !.
reverse([], Res, Res) :- !.
reverse([H|T], Acc, R) :- 
  append(Acc, [H], New),
  reverse(T, New, R).

% удалить каждый второй элемент в списке
deleven([], []) :- !.
deleven([X],[X]) :- !.
deleven([CurH1,CurH2|CurT], [CurH1|ResT]) :-
  deleven(CurT, ResT).

% вычислить скалярное произведение векторов, заданных двумя списками
scalar(F, S, R) :- scalar(F, S, 0, R).
scalar([], [], R, R) :- !.
scalar([CurH1|CurT1], [CurH2|CurT2], Sum, R) :-
  NewSum is Sum + CurH1 * CurH2,
  scalar(CurT1, CurT2, NewSum, R).

% осуществить циклический сдвиг списка (влево, вправо)
% rol([1,2,3,4,5], 3, X). => X = [3, 4, 5, 1, 2]
% доделать
rol(L, N, R) :- rol(0, N, L, R), !.
rol(N, N, R, R) :- !.
rol(Counter, N, [LH|TL], R) :-
  NewCounter is Counter + 1,
  rol(NewCounter, N, [TL|LH], R).

% собрать список из случайных чисел ( от M до N ) заданного количества
randomizer(M, N, C, R) :- randomizer(M, N, C, [], R), !.
randomizer(M, N, 0, R, R) :- !.
randomizer(M, N, Counter, Acc, R) :-
  NewCounter is Counter - 1,
  random(M, N, RR),
  randomizer(M, N, NewCounter, [RR|Acc], R).

% разделить список на два списка (список с элементами > N, список с элементами < N)
listdiv(L, N, R1, R2) :- listdiv(L, N, [], [], R1, R2), !.
listdiv([], N, R1, R2, R1, R2) :- !.
listdiv([LH|LT], N, Acc1, Acc2, R1, R2) :-
  LH > N,
  listdiv(LT, N, [LH|Acc1], Acc2, R1, R2).
listdiv([LH|LT], N, Acc1, Acc2, R1, R2) :-
  LH = N,
  listdiv(LT, N, Acc1, Acc2, R1, R2).
listdiv([LH|LT], N, Acc1, Acc2, R1, R2) :-
  listdiv(LT, N, Acc1, [LH|Acc2], R1, R2).

% удалить предпоследний элемент списка
delprev(L, R) :- delprev(L, [], R), !.
delprev([], R, R) :- !.
delprev([_,N2], Acc, R) :-
  append(Acc, [N2], New),
  delprev([], New, R).
delprev([H|T], Acc, R) :-
  append(Acc, [H], New),
  delprev(T, New, R).

% транспонировать матрицу
% сделать

% сложение матриц
matrixadd(M1, M2, R) :- matrixadd(M1, M2, [], R), !.
matrixadd(M1, M2, Acc, R) :-
  M1 = [ Row1 | OtherRows1 ],
  M2 = [ Row2 | OtherRows2 ],
  addrows(Row1, Row2, NewRow),
  append(Acc, [NewRow], NewAcc),
  matrixadd(OtherRows1, OtherRows2, NewAcc, R).
matrixadd([], M2, Acc, R) :- 
  M2 = [ Row2 | OtherRows2 ],
  append(Acc, [Row2], NewAcc),
  matrixadd([], OtherRows2, NewAcc, R).
matrixadd([], [], R, R) :- !.
addrows(R1, R2, R) :- addrows(R1, R2, [], R), !.
addrows([H1|T1], [H2|T2], Acc, R) :-
  New is H1 + H2,
  append(Acc, [New], NewAcc), 
  addrows(T1, T2, NewAcc, R).
addrows([], [], R, R) :- !.
addrows([H|T], [], Acc, R) :- addrows([], [H|T], Acc, R). 
addrows([], [H|T], Acc, R) :- 
  append(Acc, [H], NewAcc), 
  addrows([], T, NewAcc, R).

% произведение матриц
% доделать
matrixmul(M1, M2, R) :- matrixmul(M1, M2, [], R), !.
matrixmul(M1, M2, Acc, R) :-
  M1 = [ Row1 | OtherRows1 ],
  M2 = [ Row2 | OtherRows2 ].

% поиск минимального и максимального одним предикатом

% сортировка выбором
% найти min или max и поставить
% ищем минимальное и добавляем в начало

% сортировка вставкой
% сортируем хвост, голову вставляем на нужное место

% сортировка пузырьком
% две головы — проверка как стоят (если неправильно — меняем местами)
% пока можем сделать перестановку - переставляем
% как только не можем — список отсортирован
% [5,3,1,4,4,3,2,5]
% [3,5,1,4,4,3,2,5]
% [1,5,3,4,4,3,2,5]
% [1,3,5,4,4,3,2,5]
% [1,2,5,4,4,3,3,5]
% [1,2,3,4,4,5,3,5]
% [1,2,3,3,4,5,4,5]
% [1,2,3,3,4,4,5,5]

% быстрая сортировка

quicksort(L, R) :- findmed(L, Med), quicksort(L, [], [], Med, R), !.
quicksort([ H ], [ Left ], Right, Med, Res) :-
  H < Med,
  H < Left,
  quicksort([ ], [ H | Left], Right, Med, Res).
quicksort([ H ], [ Left ], Right, Med, Res) :-
  H < Med,
  H >= Left,
  append(Left, [H], NewLeft),
  quicksort([ ], NewLeft, Right, Med, Res).

quicksort([ H ], Left, [ Right ], Med, Res) :-
  H < Right,
  quicksort([ ], Left, [ H | Right ], Med, Res).
quicksort([ H ], Left, [ Right ], Med, Res) :-
  H >= Right,
  append(Right, [H], NewRight),
  quicksort([ ], Left, NewRight, Med, Res).

quicksort([ H ], [ ], [ ], Med, Res) :-
  H < Med,
  quicksort([ ], [ H ], [ ], Med, Res).
quicksort([ H ], [ ], [ ], Med, Res) :-
  quicksort([ ], [ ], [ H ], Med, Res).

quicksort([ H | T ], Left, Right, Med, Res) :-
  H < Med,
  quicksort([ H | Left], NewLeft),
  quicksort(T, NewLeft, Right, Med, Res). 
quicksort([ H | T ], Left, Right, Med, Res) :-
  quicksort([ H | Right ], NewRight),
  quicksort(T, Left, NewRight, Med, Res). 
quicksort([ ], Left, Right, _, Res) :-
  append(Left, Right, Res), !.

findsum(L, R) :- findsum(L, 0, R), !.
findsum([ H | T ], Sum, R) :-
  NewSum is H + Sum,
  findsum(T, NewSum, R).
findsum([ ], R, R) :- !.

findmed(L, Med) :- findsum(L, Sum), len(L, Len), Med is Sum / Len, !.

% сортировка слиянием

