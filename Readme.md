# locate-data

A set of functions to help confirm and locate data files and sub-elements, such
as excel sheets, database tables, saved-queries or views, spatial layers, etc.

## Author

- Emil Laurin
- emil.laurin@ec.gc.ca


## Functions:

- locate_file    (a wrapper for tk_file chooser, with a few extras such as default directory and raising window to avoid it hiding behind RStudio. )
- list_subs      (show all tables/sheets/layers/views/saved-queries in a given Excel, Access, SQLite or Spatial (vector) file)
- locate_sub     (a selection list to choose a sub (sheet/layer/view/saved-query))
- confirm_file   (tests for existence of file. If locate = TRUE, will prompt user to select/find the file if not originally found. Return file path or FALSE)
- confirm_sub    (tests for existence of a sub, within 'file'. If locate = TRUE, will prompt user to select amongst existing tables, if not originally found. Returns sub name or FALSE)
- confirm_and_locate_inputs  (combination of confirm_file and confirm_sub. Will confirm & locate them in order)
locate_inputs  (combination of locate_file and locate_sub)

## Use

    a_file = locate_file(theme = "clam")
    b_file = confirm_file("expected_file.acccdb", locate = TRUE)
    a_table = locate_sub(a_file)
    the_table = confirm_table("test.db", "expected_table", locate = TRUE)


These are designed to work well with the **readfile** function. For example:
 
    readfile(confirm_and_locate_inputs("test.db", "test2"))

This will test for the expected inputs of the table (or view) test2 in the sqlite 
database test.db and read them into R. If these aren't found, the user will be prompted 
to select the file and table/view in turn. 

With the above, confirm_and_locate will test to see if the file 'test.db' exists, 
and prompt the user to select an appropriate file if not. It will then test for
a sub (table or view, in this case) named 'test2'. If it does not exist, it will
prompt the user to select from a list of tables and views in the database.
The final selection of file and sub will be passed to readfile.

