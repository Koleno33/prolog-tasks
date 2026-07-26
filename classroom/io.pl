getTree(T) :-
  T = tree(1, tree(2, tree(5, empty, empty), tree(6, empty, empty)), tree(3, tree(4, empty, empty), tree(7, empty, empty))).

% высота дерева
tr_height(empty, 0).
tr_height(tree(_, L, _), Res) :-
  tr_height(L, LL),
  Res is LL + 1.

% вывод нужного числа пробелов
spaces_write(Count, Count, Stream) :- !.
spaces_write(Counter, Count, Stream) :-
  NewCounter is Counter + 1,
  write(Stream, "\t"),
  spaces_write(NewCounter, Count).

% вывод дерева красиво в файл с отрисовкой красивой строчек
tr_write(empty, Stream, Count, Height).
tr_write(tree(El, L, R), Stream, 0, Height) :-
  NewCount is Count + 1,
  NeedHeight is 2 * (Height - 1),
  spaces_write(0, NeedHeight, Stream),
  write(Stream, El),
  write(Stream, "\n"),
  tr_write(L, Stream, NewCount, Height),
  tr_write(R, Stream, NewCount, Height).
tr_write(tree(El, L, R), Stream, Count, Height) :-
  NewCount is Count + 1,
  write(Stream, El),
  tr_write(L, Stream, NewCount, Height), 
  tr_write(R, Stream, NewCount, Height), 
  write(Stream, "\n").

