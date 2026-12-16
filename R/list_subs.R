# list_subs and associated helper functions and internal data
# Part of datalocatr
# Emil Laurin
# 2026


#.datalocatr_sub_types = list()  # Hopefully a namespace var .... TBD
# Internal state, file extensions for which we can find, list, select sub-elements

if(!exists("datalocatr.env")) datalocatr.env <- new.env(parent = emptyenv())
datalocatr.env$sub_types <- list()


# .datalocatr_sub_types
# Internal list of sub-element types that datalocatr can find. Can be expanded using add_datalocatr_sub_type()
# Two level list
# [[1]]: extension, without leading dot (e.g. "xlsx")
# [[2]]: a list, with:
## pkg:  package required to read subs (e.g. readxl)
## fn: function to list the subs (e.g readxl::excel_sheets)
## sub_by_number:  True/False, can the sub (table/sheet/layer) be identified by number (e.g. read_excel("test/test.xlsx", sheet = 1))




# to avoid NAMESPACE errors or errors from unstated dependencies in examples ...
ignore_unused_imports = function() {
  readxl::read_excel()
  writexl::write_xlsx()
  readODS::read_ods()
  RSQLite::dbConnect()
}


#' list_subs
#' @description
#' list the sub-elements of a file, such as Excel or OpenDocument Spreadsheet worksheets, or sqlite database tables.
#' The ability to list and select sub-elements (worksheets, tables, layers, etc) depends on installed packages and available methods. See Details.
#' @param file The file for which to list sub-elements
#' @param warn Logical. Whether to warn if no method is available to find and list sub-elements.
#' To suppress warnings for file types known to not have sub-elemetns (such as plain text, .txt),
#' either use warn = FALSE, or add a method for the file type with `add_datalocatr_sub_type()`
#' with a function returning NA (see details of add_datalocatr_sub_type()).
#' @param ... additional arguments to pass to relevant function used for the file-type
#' @returns a character vector of sub-elements (tables, layers, sheets) found within the specified file.
#' @details
#' By default sub-elements can be listed and selected for Excel (.xls, .xlsx, etc.,), OpenDocument Spreadsheet (.ods, .fods), and
#' SQLite (with .db or .sqlite extension) files.
#' Several vector spatial formats from the Simple Features (`sf`) package are available if `sf` is installed.
#' MS Access (.accdb and .mdb) are supported on Windows (and possibly other systems if an appropriate ODBC compliant driver is installed).
#'
#' To add methods to locate or list subs for other file-types use the `add_datalocatr_sub_type()` function.
#' Use `datalocatr_supported_sub_extensions()` for a list of extensions for which methods are available to list and select sub-elements.
#' @seealso [locate_sub()], [locate_input()]
#' @export
#' @examples
#' if(interactive()) {
#' library(writexl)
#' write_xlsx(list(T1 = data.frame(a = 1),
#'                          T2 = data.frame(b = 1)
#'                          ),
#'                      "test.xlsx")
#' list_subs("test.xlsx")
#'
#' # If no subs are possible, it will issue a warning
#' write.csv("test.csv")
#'
#' list_subs("test.csv")
#'
#' # Use warn=TRUE to issue a warning -- if a sub is expected at all times
#' \dontrun{list_subs(test.csv, warn = TRUE)}  # will issue warning
#'
#' }
list_subs = function(file, warn = TRUE, ...){

  if(inherits(file, "data_path")) file = file$file
  if(!file.exists(file)) stop("File '", file, "' does not exist")

  type = tools::file_ext(file)


  if(type == "") {
    if(warn) warning("Unable to guess method for inspecting sub-elements for files with no extension")
    return(character())
  } else if(!type %in% names(datalocatr.env$sub_types)) {
    if(warn) warning("No function specified for reading subs from files of type '", type, "'. Add methods using `add_datalocatr_sub_type()`")
    return(character())
  }

  # load and check if required package(s) installed
  load_pkgs_return_missing = function(packages = "") {
    pkgs = sapply(packages, requireNamespace, quietly = TRUE)
    req_pkgs = names(pkgs[!pkgs])
    return(req_pkgs)
  }

  type_req_pkgs = datalocatr.env$sub_types[[type]][["pkg"]]
  if(type_req_pkgs != "" && length(load_pkgs_return_missing(type_req_pkgs))) {
    # required package is not installed...
    if(interactive()) ask_install_packages(load_pkgs_return_missing(type_req_pkgs), type_req_pkgs)
    # try again...
    remaining_missing = load_pkgs_return_missing(type_req_pkgs)
    if(length(remaining_missing)) stop("Unable to list subs for ",  tools::file_ext(file), ". Package: ", remaining_missing, " is required. Install this first.")
  }

  do.call(datalocatr.env$sub_types[[type]][["fn"]], list(file, ...))

}




# Internal helper. Launch a dialog to ask if the user wishes to install a package necessary
# required to inspect sub-elements
ask_install_packages = function(packages, type = ""){

  if(!interactive()) return()  # can't ask in a non-interactive session
  stopifnot(length(type) == 1)
  pkgs = sapply(packages, requireNamespace, quietly = TRUE)
  req_pkgs = names(pkgs[!pkgs])

  if(length(req_pkgs) > 0) {
    typetxt = ifelse(type == "", "", paste(" of type", type))
    if(length(req_pkgs) > 1) {
      header_txt = paste0("Packages ",
                         paste0("\n-", req_pkgs, collapse = ""),
                         "\nare required to read subs-elements", typetxt, ".",
                         "\nDo you wish to install these packages?")
    } else {
      header_txt = paste0("Package ", req_pkgs, " is required to read subs-elements", typetxt, ".",
                          "\nDo you wish to install this package?")
    }

    confirm_install = tk_list_dialog(
      title = "Install required packages?",
      label_header = header_txt,
      choices = c("yes", "no"),
      preselect = "yes"
    )

    if(confirm_install == "yes")  {
      message("installing: ", paste(req_pkgs, collapse = ","))
      utils::install.packages(req_pkgs)
    }
  }
}



#' add_datalocatr_sub_type
#'
#' @param extensions Character vector of extensions associated with this function and package.
#' Leading dot is optional (e.g. both .xlsx and xlsx are valid).
#' @param fn The function to be used to list the sub-elements. Must return a character
#' vector, or list (e.g. `readxl::excel_sheets()`), or NA if no sub-elements are
#' possible (e.g. for CSV files). See details and examples.
#' @param pkg_req The package required for the function specified, fn (if any), or "".
#' datalocatr will load (but not attach) the packages. It is recommended that their use
#' in the funciton, fn, be of the fully-qualified namespace form, using `::` (<pkg>::<function>),
#' for example `readxl::read_excel()`
#' @param sub_by_number Logical, whether sub-elements can be identified by number
#' @details
#' Additional details:
#' This allows the addition of methods for datalocatr to discover and list any sub-type,
#' as long as a suitable function can be provided. Note that this will still only work
#' for file-based input. datalocatr does not yet work with connections or data-streams.
#'
#' If a file type is not expected to have any sub-elements, it is possible to add a this
#' type to datalocatr with a generic function that return NA to suppress any warnings.
#' (Alternatively, use warn=FALSE when using datalocatr functions that confirm, locate or
#' list sub-elements such as `locate_input()` or `list_subs()`).
#'
#' @export
#' @examples
#' # Add readxl excel_sheets as the method for 'xlsx' 'xlsm' and 'xls' extensions.
#' \dontrun{
#' add_datalocatr_sub_type(
#'   c("xlsx","xlsm", "xls"),
#'   fn = function(file){readxl::excel_sheets(path = file)},
#'   pkg_req = "readxl",
#'   sub_by_number = TRUE
#' )
#' }
#'
#' # Example of adding a type that is not expected to have any subs
#' # to simply return NA and not issue any warnings of missing functions/methods
#'
#'
#' \dontrun{
#' tf = tempfile("test.xyz")              # note extension 'xyz'
#' write.csv(data.frame(a = "ok"), tf)
#'
#' list_subs(tf, warn = TRUE) # will issue warning)
#'
#' add_datalocatr_sub_type(
#'   extensions = c("xyz"),
#'   fn = function(file)(return(NA)),
#' )
#'
#' list_subs(tf)  # NA
#'
#' # tidy up
#' remove_datalocatr_sub_type("xyz")
#' }
add_datalocatr_sub_type = function(extensions, fn, pkg_req = "", sub_by_number = FALSE){

    if(is.na(pkg_req)) stop('pkg_req must be a function or ""')

    for(e in extensions){
      if(substr(e, 1, 1) == ".") e = substr(e, 2, nchar(e))
      value = list(
        fn = fn,
        pkg = pkg_req,
        sub_by_number = sub_by_number
      )

      datalocatr.env$sub_types[[e]] <- value

      #.GlobalEnv[[".datalocatr_sub_types"]][[e]] = value
    }
}


#' remove_datalocatr_sub_type
#' @param extensions the file extension(s) for which to remove datalocatr sub-element
#' discovery methods or functions
#' @export
#' @examples
#'
#' add_datalocatr_sub_type("oops", fn = function(f)print("oops!"))
#'
#' remove_datalocatr_sub_type("oops")
#'
remove_datalocatr_sub_type = function(extensions) {
  for(e in extensions){
    if(substr(e, 1, 1) == ".") e = substr(e, 2, nchar(e))
    datalocatr.env$sub_types[[e]] <- NULL
    #.GlobalEnv[[".datalocatr_sub_types"]][[e]] = NULL

  }
}


#' are_numeric_subs_supported
#'
#' @param file file or file-extension to test for sub-reading support in datalocatr
#'
#' @returns TRUE/FALSE whether the file type's sub-elements can be referneced by number
#' @export
#'
#' @examples
#' # Excel worksheets can be indexed by number
#' are_numeric_subs_supported(".xlsx")
#' are_numeric_subs_supported("any_file.xlsx")
#' # Comma separated value (text files) don't support subs, let alone indexing subs by number
#' are_numeric_subs_supported("commaseparated.csv")
are_numeric_subs_supported = function(file){

  supported = datalocatr.env$sub_types[[tools::file_ext(file)]][["sub_by_number"]]

  if(is.null(supported)) return(FALSE)

  return(supported)

}


#' datalocatr_supported_sub_extensions
#'
#' @returns list of file extensions for which datalocatr supports discoverying and listing subs
#' @export
#'
#' @examples
#' datalocatr_supported_sub_extensions()
datalocatr_supported_sub_extensions = function() {
  sub_exts = names(datalocatr.env$sub_types)

  return(sub_exts)
}



# Add specific sub-read functions ----------------------------------------------

## Excel ----

  add_datalocatr_sub_type(extensions = c("xlsx","xlsm", "xls"),
                          fn = function(file){readxl::excel_sheets(path = file)},
                          pkg_req = "readxl",
                          sub_by_number = TRUE)


## Vector data (dsn) types readable with simple-features ----
  add_datalocatr_sub_type(
    extensions = c("gpkg", "shp", "spatialite", "kml", "kmz", "nc4", "grb", "gdb",
                  "ntf", "osm", "geojson", "gml",
                  "gpx", "vct", "vdc", "dlg", "tab", "dat", "id", "map", "ind",
                  "vmds", "sl3", "sfx", "dwf", "dwg", "dxf", "dem", "hdf"),
    fn = function(file){sf::st_layers(dsn = file)[[1]]},
    pkg_req = "sf",
    sub_by_number = FALSE  # may be possible for some vector types, TBD
  )


## Open Document format --------

  add_datalocatr_sub_type(
    extensions = c("ods", "fods"),
    fn = function(f) readODS::ods_sheets(f),
    pkg_req = "readODS",
    sub_by_number = TRUE
  )


## SQlite (most common suffixes: db and sqlite) ----------

  add_datalocatr_sub_type(
    extensions =  c("db", "sqlite"),
    pkg_req = "RSQLite",
    fn = function(f){
      tryCatch({db = RSQLite::dbConnect(RSQLite::SQLite(), file)},
               warning = function(w){
                 print(paste("Unnable to Connect to database:", file))
                 print("Check that the file path is correct")
                 stop("Unnable to Connect to database:", file)
               })
      subs = RSQLite::dbListTables(db)
      RSQLite::dbDisconnect(db)
      return(subs)
    }
  )


## MS Access 2007 --------------

  add_datalocatr_sub_type(
    extensions = "accdb",
    pkg_req = "RODBC",
    fn = function(f){
      tryCatch({db = RODBC::odbcConnectAccess2007( f )},
               warning = function(w){
                 print(paste("Unnable to Connect to database:", f))
                 print("Check that the file path is correct")
                 print("Check that you have the 64 bit MS Access Drivers Installed")
                 print("The Drivers can be downloaded from: https://www.microsoft.com/en-us/download/details.aspx?id=54920")
                 stop("Unnable to Connect to database:", f)
               })


      subs = subset(RODBC::sqlTables(db), TABLE_TYPE %in% c("TABLE", "VIEW"))[["TABLE_NAME"]]
      RODBC::odbcClose(db)
      return(subs)
    }
  )


## MS Access legacy ----
  add_datalocatr_sub_type(
    extensions = "mdb",
    pkg_req = "RODBC",
    fn = function(f){
      tryCatch({db = RODBC::odbcConnectAccess( f )},
               warning = function(w){
                 print(paste("Unnable to Connect to database:", f))
                 print("Check that the file path is correct")
                 stop("Unnable to Connect to database:", f,
                      "\nwarning message:\n",
                      w)
               })


      subs = subset(RODBC::sqlTables(db), TABLE_TYPE %in% c("TABLE", "VIEW"))[["TABLE_NAME"]]
      RODBC::odbcClose(db)
      return(subs)
    }
  )

