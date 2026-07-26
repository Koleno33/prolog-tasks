%% Посчитать сумму из заданного диапазона делящихся на 3

sum3(F,S,0):-F>=S.
sum3(F,S,RES):-F < S,M is F mod 3,NEXT is F+1,sum3(NEXT,S,RES1),RES is M + RES1.

