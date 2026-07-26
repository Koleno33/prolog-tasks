create_field(0, _, []) :- !.
create_field(RowsN, ColumnsN, [ Row | T ]) :-
  RowsN > 0,
  Row = [ 0, 0, 0, 0, 0, 0, 0, 0, 0, 0 ],
  RowsN1 is RowsN - 1,
  create_field(RowsN1, ColumnsN, T).

place_fox(Field, RowN, ColumnN, Result) :-
  place_fox_row(Field, 0, RowN, ColumnN, [], Result), !.

place_fox_row(Field, CurrentRow, ChosenRow, ChosenColumn, FieldStart, R) :-
  CurrentRow < ChosenRow,
  Field = [ H | T ],
  NewRow is CurrentRow + 1,
  append(FieldStart, [ H ], NewField),
  place_fox_row(T, NewRow, ChosenRow, ChosenColumn, NewField, R).
place_fox_row(Field, _, _, ChosenColumn, FieldStart, R) :-
  Field = [ Row | OtherRows ],
  place_fox_col(Row, 0, ChosenColumn, [], NewRow),
  append([ NewRow ], OtherRows, FieldEnd),
  append(FieldStart, FieldEnd, R).

place_fox_col(FieldRow, CurrentColumn, ChosenColumn, RowStart, R) :-
  CurrentColumn < ChosenColumn,
  FieldRow = [ H | T ],
  NewColumn is CurrentColumn + 1,
  append(RowStart, [ H ], NewRow),
  place_fox_col(T, NewColumn, ChosenColumn, NewRow, R).
place_fox_col(FieldRow, _, _, RowStart, R) :-
  FieldRow = [ H | T ],
  NewH is H + 1,
  append([ NewH ], T, RowEnd),
  append(RowStart, RowEnd, R).

main() :-
  create_field(10, 10, Field),
  place_fox(Field, 5, 5, NewField),
  place_fox(NewField, 5, 5, NewField2),
  write(NewField2), !.
