# datalocatr
#
# A set of functions to help confirm and locate data files and sub-elements, such
# as excel sheets, database tables saved-queries or views, spatial layers, etc.



################################################################################
#' locate_file
#' @description
#' Interactively locate and select a file. A file-chooser, with a few consistent options that work cross-platform.
#'
#' Unlike [file.choose()], filters, default file and directory, can be specified, and multiple-file selection is possible.
#' Unlike [choose.files()], locate_file() works cross-platform.
#'
#' @param file (optional) a default file, for the dialog to preselect if available. Can be filename or full path (path will be ignored if dir is specified)
#' @param caption (optional) a custom caption for the file selector
#' @param dir (optional) a default directory, at which to open the file-selector dialog
#' @param multiple TRUE/FALSE, whether to allow multiple file selections
#' @param filters (optional) file-type filters. A lists of named vectors, each named
#' for the general type, and containing the associated extensions. For example:
#' `filters = list(Excel = c(".xls", ".xlsx"), Text = ".txt", "Open Doc" = c(".ods", ".fods"))`.
#' The leading "." for extensions is optional.
#' @param new Logical, whether to allow selection of a new, non-existing file.
#' @param ... additional arguments. Currently only use_rstudioapi, to opt for use of RStudio api file and directory selector dialogs
#' @return  Character vector of a file-path to the selected file or "" if nothing is selected.
#' @export
#'
#' @examples
#' if(interactive()) {
#'
#' locate_file(caption = "select a file")
#'
#' locate_file(filters = list("Text" = c(".txt", ".md"),
#'                         CSV = ".csv",
#'                         ODS = c(".ods", ".fods"),
#'                         Excel = c("xlsx", ".xls"))
#'             )
#'
#'
#' locate_file(file = file.path(system.file("extdata", package = "datalocatr"), "test.txt"),
#'             filters = list(test = ".test", text = c(".txt", ".md"))
#'             )
#'
#' }
#' @seealso [locate_dir], [confirm_and_locate_file], [confirm_and_locate_input]
locate_file = function(file = "",
                       caption = NA,
                       dir = "",
                       multiple = FALSE,
                       filters = NA,  # named list of extensions e.g. c(Excel = ".xls .xlsx", csv = ".csv", text = ".txt .md")
                       new = FALSE,
                       ...) {

  if(!interactive()) stop("Cannot select file in non-interactive session")
  stopifnot(new %in% c(TRUE, FALSE))
  if(length(dir) > 1) stop("dir cannot be a list: ", dir)
  if(length(file) > 1) stop("file cannot be a list: ", file)


  ## Defaults ----
  if(is.na(file)) file = ""

  # Move any leading path in file to dir, unless it was also specified, in which case dir takes precedence
  if(is.na(dir) | dir == "") {
    dir = dirname(file)
  }
  if(dir == "") dir = getwd()
  file = basename(file)

  ## Handle missing or non-existent dir
  dir = try_parent_dir_if_non_existent(dir)


  if(is.na(caption)){

    caption = paste0(
      stats::na.omit(
        c("Locate",
           ifelse(new, "(new)", ""),
                  "file",
                  ifelse(file != "",
                         paste0("'", file, "'"),
                         "")
              )
      ),
      collapse = " "
    )
  }


  Selected_File = file_chooser(dir = dir,
                               file = file,
                               caption = caption,
                               filters = filters,
                               multiple = multiple,
                               new = new,
                               ...)

  return(Selected_File)

}




#' locate_dir
#' @description
#' Interactively locate and select a directory (folder). A directory-chooser with a few extra options that works cross-platform.
#'
#' Unlike [choose.dir], `locate_dir` works cross-platform.
#' @param dir default directory, which will be pre-selected if it exists.
#' @param caption caption to include on selector dialog.
#' @param ... additional arguments. Currently only use_rstudioapi=TRUE (which forces use of the RStudio api selector, if in an RStudio environment)
#'
#' @return directory (character)
#'
#' @examples
#' if(interactive()) {
#' locate_dir("test")
#' }
#' @seealso [locate_file], [confirm_and_locate_dir], [confirm_and_locate_input]
locate_dir = function(dir = "",
                      caption = "select directory",
                      ...){

  if(!interactive()) stop("Cannot select file in non-interactive session")
  if(is.na(dir) | dir == "") dir = getwd()

  ## Handle missing or non-existent dir
  dir = try_parent_dir_if_non_existent(dir)

  dir_chooser(dir = dir,
              caption = caption,
              ...)

}


#' locate_folder
#' a wrapper for locate_dir using Windows terminology
#' @rdname locate_dir
locate_folder = function(dir = "",
                         caption = "select directory",
                         ...){
  locate_dir(...)
}


################################################################################
#' confirm_and_locate_dir
#' @details
#' Will return the specified directory `dir`, if found, and will prompt a folder-selector dialog
#' if the provided `dir` was not found or if `always_ask=TRUE`.
#'
#' @param dir directory to confirm existence of, and from which to start selection if it does not exist
#' @param caption caption to include on selector dialog
#' @param ... additional arguments.
#'
#' @returns Character (path of directory)
#' @export
#'
#' @examples
#' if(interactive()) {
#' confirm_and_locate_dir("Tests", caption = "Confirm or locate the 'test' directory")
#' }
#' @seealso [locate_file], [locate_dir], [confirm_and_locate_input]
confirm_and_locate_dir = function(dir = "",
                                  caption = "select directory",
                                  ...){

  if(!is.na(dir) && dir.exists(dir)) return(dir)

  if(!interactive()) stop("Cannot select file in non-interactive session")
  locate_dir(dir = dir, caption = caption, ...)

}


################################################################################
#' locate_sub
#' @description
#' An interactive dialog to select a sub-element (table, sheet, layer).
#'
#' The ability to list and select sub-elements (worksheets, tables, layers, etc) depends on installed packages and available methods. See Details.
#'
#' @param file file from which to select the sub-element
#' @param caption caption to include on selector dialog
#' @param warn    show warnings (for example if used with file types that do not support subs, such as .txt or .csv)
#' @param multiple Logical. Whether to allow mutliple selection of sub-elements
#' @param sub     an optional pre-selected sub (if it exists in the specified file)
#' @param always_ask    if FALSE and the sub exists in the file, it will return that sub without displaying a dialog.
#' @param ... additional arguments. Currently only 'use_rstudioapi' to force whether to use rstudioapi when working in an RStudio environment
#'
#' @returns Character (name of sub)
#' @details
#' If no sub-elements exist (for example `file` is a comma-separated file, .csv) a warning may be issued
#' unless `warn=FALSE`. To prevent warnings, it is possible to add a method for a file-type with a function
#' that returns NA (@see [datalocatr_supported_sub_extensions])
#'
#' By default sub-elements can be listed and selected for Excel (.xls, .xlsx, etc.,), OpenDocument Spreadsheet (.ods, .fods), and
#' SQLite (with .db or .sqlite extension) files.
#' Several vector spatial formats from the Simple Features (`sf`) package are available if `sf` is installed.
#' MS Access (.accdb and .mdb) are supported on Windows (and possibly other systems if an appropriate ODBC compliant driver is installed).
#'
#' To add methods to locate or list subs for other file-types use the `add_datalocatr_sub_type()` function.
#' Use `datalocatr_supported_sub_extensions()` for a list of extensions for which methods are available to list and select sub-elements.
#'
#' @seealso [locate_file], [locate_dir], [confirm_and_locate_sub], [confirm_and_locate_input]
#' @export
#' @examples
#' if(interactive()) {
#' locate_sub(file = "test/test.xlsx", caption = "Locate a worksheet in test.xlsx")
#' }
locate_sub = function(
    file,
    caption = NA,
    sub = NA,
    warn = TRUE,
    multiple = FALSE,
    always_ask = FALSE,
    ...){

  if(!interactive()) stop("Cannot select file in non-interactive session")
  stopifnot(is.character(file) && length(file) == 1)

  if(is.na(caption)) caption = paste("Select sub (table/sheet/layer/query/view)")

  if(!file.exists(file)) stop(paste0("file: '", file, "' not found"))

  subs_in_file = list_subs(file, warn = warn)

  if(length(subs_in_file) == 0 & !always_ask) {
    #if(warn) warning("No subs in ", file)
    return(NA)
  }

  selected_sub = tk_list_dialog(choices = subs_in_file,
                                multiple = multiple,
                                preselect = sub,
                                title = caption)

  return(selected_sub)

}


#' locate_table
#' a wrapper for locate_sub using alternate terminology (table), since most sub-elements that can be used by datalocatr are tables of some kind (i.e. coercible to data.frames)
#' @rdname locate_sub
locate_table = function(file,
                        caption = NA,
                        sub = NA,
                        warn = TRUE,
                        multiple = FALSE,
                        always_ask = FALSE,
                        ...) {
  locate_sub(...)
}


################################################################################
#' confirm_and_locate_file
#' @description
#'
#' Two in one: Will return the specified file-path `file`, if found, and will prompt a file-selector dialog
#' if the provided `file` was not found or if `always_ask=TRUE`. Useful for pre-defined input (or output) files
#' that may need to be located and selected interactively if they have moved or been renamed.
#' @param file the file to confirm existence of, and from which to start if missing or if always_ask = TRUE
#' @param caption (optional) caption for selector dialog
#' @param dir (optional) a default directory, at which to open the file-selector dialog
#' @param always_ask Logical. Whether to prompt user to select the file, even if it is confirmed to exist.
#' @param ... additional arguments. Currently only 'use_rstudioapi' to force whether to use rstudioapi when working in an RStudio environment
#' @returns  Character of file path (if file exists or has been selected) or FALSE if it does not exists and none was selected
#' @export
#'
#' @examples
#' if (interactive()) {
#'   f = confirm_and_locate_file("does_not_exist.txt", caption = "Select a file that exists")
#'   f
#'
#'   write.csv("datalocatr_test.csv")
#'
#'   f2 = confirm_and_locate_file("datalocatr_test.csv")
#'   f2
#'
#'   confirm_and_locate_file("datalocatr_test.csv",
#'                           caption = "I should have found the file, but will ask anyways",
#'                           always_ask = TRUE)
#' }
#' @seealso [locate_file], [locate_dir], [confirm_and_locate_sub], [confirm_and_locate_input]
confirm_and_locate_file = function(
    file = NA,
    caption = NA,
    dir = "",
    always_ask = FALSE,
    ...){
  # returns file path or FALSE if it cannot be confirmed

  file = as.character(file)
  dir = as.character(dir)

  if(dir != "") {
    filepath = file.path(dir, file)
  } else {
    filepath = file
  }

  if(!file.exists(filepath) | always_ask) {

    if(!interactive()) stop("Cannot select file in non-interactive session")

    if(is.na(caption)){
      caption = ifelse(file.exists(filepath),
                       paste("Please Confirm file:", filepath),
                       paste(filepath, "not found. Please locate it!")
      )
    }

    confirmed = locate_file(caption = caption,
                            file = filepath,
                            new = FALSE)

  }  else {

    confirmed = filepath

  }

  if(confirmed == "") confirmed = FALSE
  return(confirmed)

}



#' confirm_and_locate_sub
#' @description
#' Returns the specified sub-element (table, sheet, layer) for the specified file, if found, otherwise
#' prompts a dialog to and select a sub-element.
#'
#' Replaces the need to determine- and use- the relevant sub-element selection tool (such as readxl::excel_sheets, readODS::ods_sheets, etc.).
#' with a single, consistent tool.
#'
#' The ability to list and select sub-elements (worksheets, tables, layers, etc) depends on installed packages and available methods. See Details.
#'
#' @param file The file to search within for the sub-element
#' @param sub The default sub-element to confirm existence of (or to preselect if always_ask = TRUE).
#' @param caption The caption for the dialog.
#' @param always_ask Ask user to select the sub-element even if they have been confirmed to exist.
#' @param warn Logical. Whether to issue a warning if no sub-elements exist
#' @param ... additional arguments. Currently only 'use_rstudioapi' to force whether to use rstudioapi when working in an RStudio environment
#' @returns character vector of the specified sub-element `sub`, if found or selected, or NA if no sub-element is possible for the file-type
#' @export
#' @details
#' If no sub-elements exist (for example `file` is a comma-separated file, .csv) a warning may be issued
#' unless `warn=FALSE`. To prevent warnings, it is possible to add a method for a file-type with a function
#' that returns NA (@see [datalocatr_supported_sub_extensions])
#'
#' By default sub-elements can be listed and selected for Excel (.xls, .xlsx, etc.,), OpenDocument Spreadsheet (.ods, .fods), and
#' SQLite (with .db or .sqlite extension) files.
#' Several vector spatial formats from the Simple Features (`sf`) package are available if `sf` is installed.
#' MS Access (.accdb and .mdb) are supported on Windows (and possibly other systems if an appropriate ODBC compliant driver is installed).
#'
#' To add methods to locate or list subs for other file-types use the `add_datalocatr_sub_type()` function.
#' Use `datalocatr_supported_sub_extensions()` for a list of extensions for which methods are available to list and select sub-elements.
#'
#' @seealso [add_datalocatr_sub_type()], [datalocatr_supported_sub_extensions()], [confirm_and_locate_file()], [confirm_and_locate_input()]
#' @examples
#' if(interactive()) {
#' confirm_and_locate_sub("test/test.xlsx", "SheetNoSuch")
#' }
confirm_and_locate_sub = function(
    file,
    sub = NA,
    caption = NA,
    always_ask = FALSE,
    warn = TRUE,
    ...){

  if(!file.exists(file)) stop("file: '", file, "' not found. Use confirm_and_locate_input() to locate both the file and sub")

  available_subs = list_subs(file)

  if(length(available_subs) == 0) {
    if(warn) warning("No sub-elements (table/sheet/layer) in file", file, immediate. = TRUE)
    return(FALSE)
  }

  if(sub %in% available_subs) {
    found = TRUE
  } else if(are_numeric_subs_supported(file)
            && is.numeric(sub)
            && sub <= length(available_subs)) {
    found = TRUE
    sub = available_subs[[sub]]  # switch to the sub name
  } else {
    found = FALSE
  }

  if(always_ask | !found) {

    if(!interactive()) stop("Cannot select file in non-interactive session")

    # sort out the best wording for the caption, depeding on scenario
    if(is.na(caption)) {

      if(sub %in% available_subs) {
        caption = paste0("Please confirm Table/Sheet/Query: '", sub)
      } else {
        caption = paste0("Table/Sheet/Query: '", sub,
                         "' not found in '", file, "'.\nPlease select one of the existing:")
      }
    }

    located_sub = tk_list_dialog(choices = available_subs,
                                 multiple = FALSE,
                                 preselect = sub,
                                 title = caption)

    # if user cancels table-select, it will return "". Set to NA for consistency
    if(!is.na(located_sub) && located_sub  == "") located_sub = NA

    return(located_sub)

  } else {

    return(sub) # which has been found/confirmed

  }

}

#' confirm_and_locate_table
#' a wrapper for confirm_and_locate_sub using alternate terminology (table), since most sub-elements that can be used by datalocatr are tables of some kind (i.e. coercible to data.frames)
#' @rdname confirm_and_locate_sub
confirm_and_locate_table = function(...) { confirm_and_locate_sub(...) }


#' locate_input
#' @description
#' Dialogs to select both a file, and a sub-element (table, sheet, layer).
#'
#' `locate_input` replaced the need to use both `file.choose()` (or `locate_file()` or equivalent) and then determine- and use- the
#' relevant sub-element selection tool (such as readxl::excel_sheets, readODS::ods_sheets, etc.).
#'
#' If no sub-elements exist, for example if the user select as comma separated value (.csv) file, a warning may be issue
#' unless `warn=FALSE`.
#'
#' #' The ability to list and select sub-elements (worksheets, tables, layers, etc) depends on installed packages and available methods. See Details.
#' @param file (optional) a default file to start locating (selecting) from.
#' @param sub  (optional) a default sub-element to start (will pre-select in the list).
#' @param caption (optional) a caption for the selection dialogs.
#' @param file_caption (optional) a caption specifically for the file-selection dialog.
#' @param sub_caption (optional) a caption specifically for the sub-element-selection dialog.
#' @param filters (optional) file-type filters. A lists of named vectors, each named
#' for the general type, and containing the associated extensions. For example:
#' `filters = list(Excel = c(".xls", ".xlsx"), Text = ".txt", "Open Doc" = c(".ods", ".fods"))`.
#' The leading "." for extensions is optional.
#' @param always_ask if TRUE will prompt for selection even if the file and sub are confirmed to exist
#' @param multiple whether to allow selection of multiple sub-elements
#' @param warn warn if no sub-elements exists (e.g. if opening a csv file)
#' @param ... additional arguments. Currently only 'use_rstudioapi' to force whether
#' to use rstudioapi when working in an RStudio environment
#'
#' @returns a data_path (two-element list) of file and sub.
#' @details
#' By default sub-elements can be listed and selected for Excel (.xls, .xlsx, etc.,), OpenDocument Spreadsheet (.ods, .fods, etc.,), and
#' SQLite (with .db or .sqlite extension) files.
#' Several vector spatial formats from the Simple Features (`sf`) package are available if `sf` is installed.
#' MS Access (.accdb and .mdb) are supported on Windows (and possibly other systems if an appropriate ODBC compliant driver is installed).
#'
#' To add methods to locate or list subs for other file-types use the `add_datalocatr_sub_type()` function.
#' Use `datalocatr_supported_sub_extensions()` for a list of extensions for which methods are available to list and select sub-elements.
#'
#' To add methods to locate or list subs for other file-types use the `add_datalocatr_sub_type()` function. To see available
#' @seealso [add_datalocatr_sub_type()], [datalocatr_supported_sub_extensions()], [confirm_and_locate_input()]
#' @export
#' @examples
#' if(interactive()) {
#' locate_input()
#' # User will be prompted to select a file. If sub-element methods exist,
#' # they will be prompted to choose among those present
#'
#' locate_input(file = "test.xlsx", sub = "nosuch")
#' #file and sub serve as defaults. If present, will be pre-selected.
#' }
locate_input = function(
    file = NA,
    sub = NA,
    caption = NA,
    filters = NA,
    file_caption = caption,
    sub_caption = caption,
    always_ask = FALSE,
    multiple = FALSE,  # applicable to subs
    warn = TRUE,
    ...){


  selected_file = locate_file(file = file,
                              caption = file_caption,
                              filters = filters,
                              multiple = FALSE,  # cannot handle >1 file and subs
                              ...)


  # If no file selected, sub is NA; return a blank/NA datapath
  if(selected_file == "") return(data_path(file = selected_file, sub = NA))


  available_subs = list_subs(selected_file, warn = warn)

  if(length(available_subs) > 0 | always_ask){

    if(is.numeric(sub) && are_numeric_subs_supported(file) && sub <= length(available_subs)) {

      sub = available_subs[[sub]]  # switch to the sub name

    }

    selected_sub = locate_sub(file = selected_file,
                              sub = sub,
                              caption = sub_caption,
                              multiple = multiple,
                              ...)

  } else {

    selected_sub = NA

  }


  # allow returning list with multiple data_paths (one file, many subs)
  if(multiple == TRUE){


    dp = list()
    for(i in 1:length(selected_sub)){

      dp[[i]] = data_path(selected_file, selected_sub[[i]])

    }

  } else {

    dp = data_path(file = selected_file, sub = selected_sub)

  }


  return(dp)

}


################################################################################
#' confirm_and_locate_input
#' Will return a datapath (named list) of the file and sub-element if found
#' (such as an Excel file and worksheet), and will prompt with dialogs to select
#' the file or sub-element (table, sheet, layer) if not found.
#'
#' `confirm_and_locate_input` replaces the need to use both choose.files()
#' (or equivalent, such as datalocatr::locate_file()) and then determine- and
#' use- the relevant sub-element selection tool (such as readxl::excel_sheets, readODS::ods_sheets, etc.).
#'
#' The ability to list and select sub-elements (worksheets, tables, layers, etc) depends on installed packages and available methods. See Details.
#' @param file   file path of the expected file (or a data_path of file and sub)
#' @param sub    name of the expected sub   (ignored if providing a data_path instead of a file)
#' @param caption   caption for both file_ and sub_ selector dialogs
#' @param file_caption   caption specifically for the file-selector dialog
#' @param sub_caption    caption specifically for the sub-selector dialog
#' @param always_ask     if TRUE will prompt for selection even if the file and sub are confirmed
#' @param warn Logical. Whether to issue a warning if no sub-elements exist
#' @param ... additional arguments. Currently only 'use_rstudioapi' to force whether to use rstudioapi when working in an RStudio environment
#'
#' @returns  data_path (s3 object, list of file and sub) or FALSE if the file and sub could not be confirmed or were not selected.
#' @details
#'
#' By default sub-elements can be listed and selected for Excel (.xls, .xlsx, etc.,), OpenDocument Spreadsheet (.ods, .fods), and
#' SQLite (with .db or .sqlite extension) files.
#' Several vector spatial formats from the Simple Features (`sf`) package are available if `sf` is installed.
#' MS Access (.accdb and .mdb) are supported on Windows (and possibly other systems if an appropriate ODBC compliant driver is installed).
#'
#' To add methods to locate or list subs for other file-types use the `add_datalocatr_sub_type()` function.
#' Use `datalocatr_supported_sub_extensions()` for a list of extensions for which methods are available to list and select sub-elements.
#'
#' @export
#'
#' @examples
#' if(interactive()) {
#' confirm_and_locate("test/test.ods", "Sheet1")
#' confirm_and_locate("test/nosuch.xlsx", "Sheet_Nosuch")
#' confirm_and_locate(data_path(file = "test/test.ods", sub = "Sheet1"))
#' }
confirm_and_locate_input = function(
    file = "",
    sub = NA,
    caption = NA,
    file_caption = caption,
    sub_caption = caption,
    always_ask = FALSE,
    warn = TRUE,
    ...){

  if(inherits(file, "data_path")) {
    x = file
    file = x[["file"]]
    if(!is.na(sub)) warning("Sub specified both as part of data_path object and as argument call. Using data_path sub: '", x[["sub"]], "'")
    sub = x[["sub"]]
  }


  confirmed_file = confirm_and_locate_file(file,
                                      caption = file_caption,
                                      always_ask = always_ask,
                                      new = FALSE,   # Not appropriate for confirm_
                                      ...)

  if(confirmed_file == FALSE | confirmed_file == "") return(FALSE)

  available_subs = list_subs(confirmed_file)


  if(is.numeric(sub) && are_numeric_subs_supported(file) && sub <= length(available_subs)) {
    sub = available_subs[[sub]]  # switch to the sub name
  }

  if( (is.na(sub) || sub == "") && length(available_subs) == 0 ) {

    confirmed_sub = NA

  } else if (length(available_subs) == 0) {

    # it's possible that no subs are required/appropriate for this input.
    if(warn) warning("No subs in file", confirmed_file, immediate. = TRUE)
    confirmed_sub = NA

  } else {

    confirmed_sub = confirm_and_locate_sub(file = confirmed_file,
                                           sub = sub,
                                           caption = sub_caption,
                                           always_ask = always_ask,
                                           ...
                                           )
  }

  return(data_path(file = confirmed_file, sub = confirmed_sub))

}



#' confirm_input
#'
#' @description confirms if both file and sub-element (table, sheet, layer) exist.
#'
#' Method for standard input: `confirm_input(file, sub)`
#'
#' Method for data_path input (or any two-element list of file, and sub): `confirm_input(x)`
#'
#' @param file the file to confirm existence of (or s3 data_path)
#' @param sub the sub-element (table, sheet, layer, etc) to confirm existence of whithin the specified file.
#' Not used if providing a datapath as first-argument
#'
#' @returns Logical TRUE/FALSE whether the specified file/sub exists
#' @export
#'
#' @examples
#' if(interactive()) {
#' # for character inputs (file, sub)
#' confirm_input("test/test.ods", "Sheet1")
#'
#' # for s3 data_path
#' confirm_input(data_path(file = "test/test.ods", sub = "sheet1"))
#' }
confirm_input = function(file, sub = NA){

  if(inherits(file, "data_path")) {
    print("dp methods")
    x = file
    if(!is.na(sub)) warning("Sub specified as part of data_path object and as argument call. Using data_path sub: '", x[["sub"]], "'")
  } else {
    x = data_path(file, sub)
  }

  data_path_exists(x)

}

