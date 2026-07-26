sum(0,R,R).
sum(N,R,X):-N1 is N-1,R1 is N+R,sum(N1,R1,X).
