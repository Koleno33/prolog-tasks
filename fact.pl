% Вычисление факториала с хвостовой рекурсией

fact(N, R) :- fact(N, R, 1, 1).

fact(N, Acc, N, Acc) :- !.
fact(N, R, Current, Acc) :-
  Current < N,
  Next is Current + 1,
  NewAcc is Next * Acc,
  fact(N, R, Next, NewAcc).

