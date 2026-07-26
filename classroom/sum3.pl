%% sum3(F,S,0):-  F >= S.
%% sum3(F,S,0):-  F < S,M is F mod 3,M>0.
%% sum3(F,S,RES):-F < S,
%%                NEXT is F + 1,
%%                M is F mod 3,
%%                sum3(NEXT,S,RES1),
%%                RES is RES1 + M.

sum3(N,M,R):-N > M, !, sum3(M,N,R).
sum3(N,M,R):-X is M mod 3, M2 is M - X,
             sum3T(N,M2,0,R).

sum3T(N,M,R,R):-N > M, !.
sum3T(N,M,C,R):-C2 is C + M, M3 is M - 3,
                sum3T(N,M3,C2,R).

sum33(N,M,R):-M >= N, 0 is N mod 3, !,
              N3 is N+3, sum33(N3, M, R3), R is R3 + N.
sum33(N,M,R):-M >= N, !, N1 is N+1, sum33(N1, M, R).
sum33(_,_,0).

