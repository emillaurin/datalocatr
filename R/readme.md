# datalocatr (Data Locator)

A set of functions to help confirm and locate data files and sub-elements, such
as excel sheets, database tables, saved-queries or views, spatial layers, etc.

## Author

- Emil Laurin
- emil.laurin@fastmail.com; emil.laurin@ec.gc.ca


## Functions:

- locate_file:    select a file (intereactive dialog)
- locate_dir:     select a directory (intereactive dialog)
- locate_sub:     select a sub-element from the speified file. An interactive dialog listing available* sub-lements, such as sheet/layer/view/saved-query/etc in the specified file. *ability to find and list sub-elements depends on the file type, can can be expanded with add_sub_type().
- locate_input:   select both a file and a sub (table/layer/view/query).
- list_subs:      show all tables/sheets/layers/views/saved-queries in the selected file.
- confirm_and_locate_dir:   test for existence of dir; Requests selection if not found or if `awayas_ask = TRUE`
- confirm_and_locate_file:  test for existence of file. Returns file path; Prompts for selection if not found or if `awayas_ask = TRUE`
- confirm_and_locate_sub:   test for existence of a sub within file. Returns sub; Prompts for selection if expected is not found or if `awayas_ask = TRUE`
- confirm_and_locate_input:   tests for both file and sub. Will confirm & locate file and sub, in order. Returns named list file, sub


Out of the box, locate_sub and list_subs work with file types:

- Excel (.xls, .xlsx),
- Open Document Spreadsheets (.ods),
- SQLite (.db, .sqlite),
- Spatial (vector) (.shp, .gdb, .gpkg, etc),
- MS Access (.accdb) on systems with teh appropriate drivers

add_sub_type: add methods to list and select sub-elements of a given file type.


## Output

locate_dir, locate_file and locate_sub and the confirm_and_... equivalents will return character vector(s) (single length or longer if mutliple = TRUE)
locate_input and confirm_and_locate_input return a `datapath` object: a two elemement named list with 'file' and 'sub'.  datapaths are intended to pair with other tools (eventually)



## Use

Use locate_file, locate_dir in the same way one would use file.choose or choose.files or choose.dir.
use locoate_sub to select a sheet, table, or layer in an appropriate file type
use locate_input to select both a file and sub
use confirm_and_locate_  functions to generally proceeed if files/subs exist but select them if not (can also be used to pre-select files and subs)

## Examples:
any_file = locate_file()
a_file = locate_file(dir = "~/Desktop/Dir_with_file_a", caption = "Select 'a' file...")

b_file = confirm_and_locate_file("file.acccdb")

a_table = confirm_and_locate_sub("test/test.xlsx", "Sheet1")   # won't ask if the file / sub(sheet) are found
a_table = confirm_and_locate_sub("test/test.xlsx", "Sheet1", always_ask = TRUE)   # will ask

list_subs("test/test.xlsx")

## Details

the locate_input and confirm_and_locate_input functions return a data_path object,
which is effectively a named list of 'file' and 'sub'.

One can use `data_path_exists(file, sub)` to test if the data path points to a valid,
existing item.

### Use with readfile
The data_path objects are designed to work well with the `readfile` function. For example:

  readfile(confirm_and_locate_input(file = "test.db", sub = "test2"))

This will test for the expected inputs of the table (or view) test2 in the sqlite
database test.db and read them into R. If these aren't found, the user will be prompted
to select the file and table/view in turn.

With the above, confirm_and_locate_input() will test to see if the file 'test.db' exists,
and prompt the user to select an appropriate file if not. It will then test for
a sub (table or view, in this case) named 'test2'. If it does not exist, it will
prompt the user to select from a list of tables and views in the database.
The final selection of file and sub will be passed to readfile.

## Examples

```r

test_ods = locate_file(file = "test/test.ods")
list_subs(test_ods)

test_ods_dp = locate_input(file = "test/test.ods", sub = "Sheet1")
test_ods_dp
data_path_exists(test_ods_dp)

confirm_and_locate_file(file = "test/nosuch.file")

confirm_and_locate_input(file = "test/test.ods", sub = "Sheet1")
# returns data-path (list) with file, sub

confirm_and_locate_input(file = "test/test.ods", sub = "Sheet1", always_ask = TRUE)
# asks, pre-selects file/sub to be confirmed

confirm_and_locate_input(file = "test/test.ods",  sub = "nosuchsub")

```

