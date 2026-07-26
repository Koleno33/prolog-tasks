% Найти сумму тех чисел из диапазона, которые делятся минимум на 4 простых числа
% Вывести сами числа

%% простое ли число
simple(_,1) :- !.
simple(X,Y) :- Z is X mod Y, not(Z =:= 0), Next is Y - 1, simple(X,Next).
simple(X) :- Next is X - 1, simple(X,Next).

%% делится ли минимум на 4 простых
simple4(N,R) :- simple4(N,2,0,R), !.
% результат - само число, если число делится хотя бы на 4 простых
simple4(N,N,Count,N) :- Count >= 4, write(N), write("\n"), !.
% результат - 0, если число делится на <= 3 простых
simple4(N,N,_,R) :- R is 0, !.
% нашли простое и делится:
simple4(N,Prev,Count,R) :- 
  Next is Prev + 1,
  simple(Prev),
  0 is N mod Prev,
  NextCount is Count + 1,
  simple4(N,Next,NextCount,R).
% нашли непростое или не делится:
simple4(N,Prev,Count,R) :- 
  Next is Prev + 1,
  simple4(N,Next,Count,R).

%% сумма чисел
simple4sum(A,B,Sum) :-
  A > B,
  simple4sum(B,A,Sum).
simple4sum(A,B,Sum) :- 
  A =< B,
  simple4sum(A,B,0,Sum).
simple4sum(A,B,Acc,Acc) :-
  A > B, !.
simple4sum(A,B,Acc,Sum) :-
  A =< B,
  simple4(A,X),
  NewAcc is Acc + X,
  Next is A + 1,
  simple4sum(Next,B,NewAcc,Sum).

