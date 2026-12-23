# CVS Helpers

## CVS::Row — CVS Single Row Helpers

Public interface:

    row_alloc ($cols, $default)        → \@row
    row_load  ($cols, $path, $default) → \@row
    row_save   ($row, $path)
    
    row_report ($row, $default; $prefix, $suffix)
    
    row_update ($row, $other, $default, $name)

Interface description:

* `row_alloc` — Creates a row with `cols` columns filled with the default
  value. Returns reference to array of column values.
* `row_load` — Loads a row from the specified CSV file. If the file cannot be
  opened, returns an new row. Returns reference to array of column values.
* `row_save` — Saves the row to the specified file.
* `row_report` — Generates and prints a report of the row its coverage.
  Values of `prefix` and `suffix` will be printed before and after report,
  respectively, if defined.
* `row_update` — Updates row with another one.

Note, `row_load`, `row_save`, and `row_update` will die on errors.

## CVS::Table — CVS Table Helpers

Public interface:

    table_alloc ($cols, $rows, $default)        → \@table
    table_load  ($cols, $rows, $path, $default) → \@table
    table_save   ($table, $path)
    
    table_report ($table, $default; $prefix, $suffix)
    
    table_update     ($table, $other, $default, $name)
    table_update_add ($table, $other, $default, $name)
    table_intersect  ($A, $B, $default, $name)

Interface description:

* `table_alloc` — Creates a table of `cols` columns and `rows` rows filled
  with the default value. Returns reference to array of rows.
* `table_load` — Loads a table from the specified CSV file. If the file
  cannot be opened, returns an new table. Returns reference to array of rows.
* `table_save` — Saves the table to the specified file.
* `table_report` — Generates and prints a report of the table its coverage.
  Values of `prefix` and `suffix` will be printed before and after report,
  respectively, if defined.
* `table_update` — Updates table with another one.
* `table_update_add` — Updates table cells with another one unless cell
  defined already.
* `table_intersect` — Returns intersection of two tables (new table).

Note, `table_load`, `table_save`, `table_update`, `table_update_add`, and
`table_intersect` will die on errors. The `name` parameter is used only in
error messages and should be a human-readable name for this table.

