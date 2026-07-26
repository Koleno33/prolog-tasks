% Вычисление числа Фибоначчи с использованием хвостовой рекурсии

fib(0,0) :- !.
fib(1,1) :- !.
fib(N,R) :- fib(N,R,2,0,1), !.
fib(N,R,N,PrevPrev,Prev) :- R is PrevPrev + Prev.
fib(N,R,Count,PrevPrev,Prev) :-
  Count < N,
  NextNext is PrevPrev + Prev,
  Next is Prev,
  NextCount is Count + 1,
  fib(N,R,NextCount,Next,NextNext).

