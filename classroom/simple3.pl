%% Найти числа из диапазона, которые делятся максимум на 3 простых числа

simple(Number):-Next is Number - 1, simple(Number,Next).
simple(Number,Divider):-not(0 is Number mod Divider),Next is Divider - 1,simple(Number,Next).
simple(Number,1).

simple3(Number1,Number2):-Next is Number2 - 1, simple3(Number1,Next,Next,0).
simple3(Number1,Number2,Divider,Sum):-Next is Divider - 1
simple3(Number1,Number2,Sum):-Sum <= 3.

simple3(Number):-Next is Number - 1, simple3(
