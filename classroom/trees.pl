% получение дерева
getTree(T) :-
  T = tree(1, tree(2, tree(5, empty, empty), tree(6, empty, empty)), tree(3, tree(4, empty, empty), tree(7, empty, empty))).

% получение количества элементов в дереве
tr_len(empty, 0).
tr_len(tree(_, L, R), Res) :-
  tr_len(L, LL), tr_len(R, RL),
  Res is LL + RL + 1.

% среднее значение по элементам дерева
tr_ar_mean(tree(I, L, R), Res) :-
  tr_ar_mean(L, LCount, LSum), 
  tr_ar_mean(R, RCount, RSum),
  Res is (LSum + RSum + I) / (LCount + RCount + 1).
tr_ar_mean(empty, 0, 0).
tr_ar_mean(tree(I, L, R), Count, Sum) :-
  tr_ar_mean(L, LCount, LSum), 
  tr_ar_mean(R, RCount, RSum),
  Count is LCount + RCount + 1,
  Sum is LSum + RSum + I.

% количество значений в заданном диапазоне
tr_count_val(tree(I, L, R), A, B, Count) :-
  I >= A,
  I =< B,
  tr_count_val(L, A, B, LCount),
  tr_count_val(R, A, B, RCount),
  Count is LCount + RCount + 1, !.
tr_count_val(tree(_, L, R), A, B, Count) :-
  tr_count_val(L, A, B, LCount),
  tr_count_val(R, A, B, RCount),
  Count is LCount + RCount.
tr_count_val(empty, _, _, 0).

% превратить список в дерево
list2tree([], empty).
list2tree([ H | T ], TH) :- list2tree(T, Tr), insert(H, Tr, TH).

insert(H, empty, tree(H, empty, empty)) :- !.
insert(H, tree(X, L, R), tree(X, LH, R)) :- 
  1 is random(2),
  !,
  insert(H, L, LH).
insert(H, tree(X, L, R), tree(X, L, RH)) :-
  insert(H, R, RH).

getL(0, []) :- !.
getL(N, [ N | T ]) :-
  N > 0,
  !,
  N1 is N - 1,
  getL(N1, T).

% прямой порядок (с головы)

% поиск в глубину
% идем по левой до упора, потом на правую и снова по левой
% на выходе список с последовательностью
tr_dep_search(Tree, Res) :-
  tr_dep_search(Tree, [], Res).
tr_dep_search(tree(Value, Left, Right), Acc, Res) :-
  append(Acc, [Value], NewAcc),
  tr_dep_search(Left, NewAcc, Acc1),
  tr_dep_search(Right, Acc1, Res).
tr_dep_search(empty, Acc, Acc).

% поиск с ограничением глубины (не идем глубже уровня N) — тоже движение по левой ветке
tr_ds_lim(_, Lim, Lim, Acc, Acc) :- !.
tr_ds_lim(empty, _, _, Acc, Acc) :- !.
tr_ds_lim(Tree, Lim, Res) :-
  tr_ds_lim(Tree, Lim, 0, [], Res), !.
tr_ds_lim(tree(Value, Left, Right), Lim, Count, Acc, Res) :-
  append(Acc, [Value], NewAcc),
  NewCount is Count + 1,
  NewCount =< Lim,
  tr_ds_lim(Left, Lim, NewCount, NewAcc, Acc1),
  tr_ds_lim(Right, Lim, NewCount, Acc1, Res).
tr_ds_lim(_, _, _, Acc, Acc) :- !.

% поиск в глубину с итеративным углублением (первая глубина равна единице, корневой элемент, 
% двойке — снова корневой, потом влево, потом вправо, затем новая глубина)
% нужно, когда хотим найти, но дерево может быть бесконечным
tr_ds_it(Tree, Lim, Res) :-
  tr_ds_it(Tree, Lim, 0, [], Res), !.


% поиск в ширину
% нужно больше памяти

