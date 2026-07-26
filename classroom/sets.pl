% собрать список из случайных чисел ( от M до N ) заданного количества
randomizer(M, N, C, R) :- randomizer(M, N, C, [], R), !.
randomizer(M, N, 0, R, R) :- !.
randomizer(M, N, Counter, Acc, R) :-
  NewCounter is Counter - 1,
  random(M, N, RR),
  randomizer(M, N, NewCounter, [RR|Acc], R).

% Есть ли в списке
in([ H | T ], El) :-
  H =:= El, !.
in([ H | T ], El) :-
  in(T, El).

% Удаление дубликатов
removedup([ H | T ], Res) :- 
  removedup([ H | T ], [], Res), !.
removedup([ H | T ], Acc, Res) :-
  in(Acc, H),
  removedup(T, Acc, Res).
removedup([ H | T ], Acc, Res) :-
  append(Acc, [H], NewAcc),
  removedup(T, NewAcc, Res).
removedup([ ], Res, Res) :- !.

% Объединение
union(FirstSet, SecondSet, Res) :-
  append(FirstSet, SecondSet, NewSet),
  removedup(NewSet, Res).

% Пересечение
intersect(FirstSet, SecondSet, Res) :-
  intersect(FirstSet, SecondSet, [], Res), !.
intersect([ FirstH | FirstT ], SecondSet, Acc, Res) :-
  in(SecondSet, FirstH),
  not(in(FirstT, FirstH)),
  append(Acc, [FirstH], NewAcc),
  intersect(FirstT, SecondSet, NewAcc, Res).
intersect([ FirstH | FirstT ], SecondSet, Acc, Res) :-
  intersect(FirstT, SecondSet, Acc, Res).
intersect([ ], _, Res, Res) :- !.

% Разность
complement(FirstSet, SecondSet, Res) :-
  complement(FirstSet, SecondSet, [], Res), !.
complement([ FirstH | FirstT ], SecondSet, Acc, Res) :-
  in(SecondSet, FirstH),
  complement(FirstT, SecondSet, Acc, Res).
complement([ FirstH | FirstT ], SecondSet, Acc, Res) :-
  append(Acc, [FirstH], NewAcc),
  complement(FirstT, SecondSet, NewAcc, Res).
complement([ ], _, Res, Res) :- !. 

% Является ли подмножеством
subset([ FirstH | FirstT ], SecondSet) :-
  in(SecondSet, FirstH),
  subset(FirstT, SecondSet).
subset([], _) :- !.

% Вставить множество во множество
appendset(First, Second, R) :-
  R is [ First | Second ].

% Извлечение подмножеств
subsets(Set, R) :-
  subsets(Set, Set, [], R).
subsets([ HSet | TSet ], Set, Acc, R) :-
  append(Acc, [HSet], NewAcc),
  subsets(TSet, Set, NewAcc, R).
subsets([ ], [ HSet | TSet ], Acc, R) :-
  subsets(TSet, TSet, Acc, R).

