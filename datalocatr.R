# datalocatr
# 
# A set of functions to help confirm and locate data files and sub-elements, such
# as excel sheets, database tables, saved-queries or views, spatial layers, etc.
#


# Load relevant modules and sub components ------------
  # Path differs if script is run interactively or 
  # if it was sourced by another script. 
  
  script_dir = utils::getSrcDirectory(function(dummy) {dummy})
  
  if(script_dir == ""){
    # The script is running it interactive. Paths are relative. Use . to construct proper paths
    script_dir = "."
  } 
    

  ## list_subs (required for helpers for opening files to reveal sub-elements -- tables, layers, queries, sheets )
  source(file.path(script_dir, "R", "list_subs.R"))
  
  ## file and directory selectors better for use with RStudio
  source(file.path(script_dir, "R", "selector_dialogs.R"))
  
  ## s3 oop class and methods for a 'data_path', describing located data
  source(file.path(script_dir, "R", "data_path.R"))

  ## list selector dialog
  source(file.path(script_dir, "R", "tk_list_dialog.R"))
  
  
## Internal Helpers
  
  try_parent_dir_if_non_existent = function(x) {
    ## Handle missing or non-existent dir
    # work up recursively until we have a directory that exists
    depth = sum(unlist(gregexpr("(/)|(\\\\)", x)) > 0)
    while(!dir.exists(x) & !x %in% c(".", "") & depth > 0) {
      message(paste("dir:", x, "not found. Trying one level higher"))
      x = dirname(x)
      depth = depth - 1
    }
    return(x)
  }
  

################################################################################
#' locate_file
#'
#' @param file (optional) a default file 
#' @param caption (optional) a custom caption for the file selector
#' @param dir (optional) a default directory  
#' @param multiple TRUE/FALSE, whether to allow multiple file selections
#' @param filters file-type filters. Can be either of two formats: a named list or 
#' @param new whether to allow selection of a new, non-existing file
#' @param use_rstudioapi = FALSE  (option to force use of tk based dialog, even in RStudio environment)
#' @param ... 
#'
#' @return  chr() path to selected file or ""
#' @export
#'
#' @details 
#'  filters can be specified in two forms:
#'  Option 1: name = space-separated extensions
#'   filters = c("Text" = ".txt .md", 
#'                CSV = ".csv", 
#'                Excel = ".xlsx .xls")  
#'   
#'   # Option 2: a (named) list of vectors of extensions: 
#'   filters = list(Text = c(".txt", ".md"), 
#'                  CSV = ".csv", 
#'                  "Open Doc" = c("ods", ".fods"))
#'                  
#'  Note that the leading "." for extensions is optional
#' 
#' @examples
#' locate_file(caption = "select a file")
#' locate_file(filters = c("Text" = ".txt, .md", CSV = ".csv", OpenDocSpreadsheet = ".ods .fods"))
#' 
#' 
#' locate_file(file = "test.R", 
#'             filters = list(test = ".test", text = c(".txt", ".md"), 
#'             Excel = c("xlsx", "xls"), "Open Doc" = c(".ods", "fods"), CSV = ".csv"))
#'             
locate_file = function(file = "",
                       caption = NA, 
                       dir = "", 
                       multiple = FALSE, 
                       filters = NA,  # named list of extensions e.g. c(Excel = ".xls .xlsx", csv = ".csv", text = ".txt .md")
                       new = FALSE,
                       ...) {
  
  if(file == "" && "expected_file" %in% ...names()){
    file = list(...)[["expected_file"]]
    warning("argument expected_file has been deprecated. Please use 'file' instead")
  } 

  if(dir == "" && "expected_dir" %in% ...names()){
    dir = list(...)[["expected_dir"]]
    warning("argument expected_dir has been deprecated. Please use 'dir' instead")
  } 
  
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
      na.omit(c("Locate",
              ifelse(new, "(new)", ""),
              "file",
              ifelse(file != "",  paste0("'", file, "'"), "")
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
#'
#' @param dir 
#' @param caption 
#' @param use_rstudioapi = FALSE  (option to force use of tk based dialog, even in RStudio environment)
#' @param ... other arguments to be passed to the dir chooser (tcltk::tkchooseDirectory or rstudioapi::selectDirectory, depending on environment)
#'
#' @return directory (character)
#'
#' @examples
#' locate_dir("test")
#' 
locate_dir = function(dir = "",
                      caption = "select directory", 
                      ...){
  
  if(dir == "" && "expected_dir" %in% ...names()){
    dir = list(...)[["expected_dir"]]
    warning("argument expected_dir has been deprecated. Please use 'dir' instead")
  } 
  
  # TEPORARY Transition Help. TODO: Remove after a few months
  if("default_dir" %in% ...names()){
    warning("argument default_dir has been deprecated Use 'dir' instead")
    dir = list(...)[["default_dir"]]
  }
  
  if(is.na(dir) | dir == "") dir = getwd() 
  
  ## Handle missing or non-existent dir
  dir = try_parent_dir_if_non_existent(dir)

  dir_chooser(dir = dir, 
              caption = caption,
              ...)

}


# wrapper for Windows terminology
locate_folder = function(...){ locate_dir(...) }


################################################################################
#' confirm_and_locate_dir
#'
#' @param dir 
#' @param caption 
#' @param dir_caption 
#' @param ... other arguments to be passed to the dir chooser. Currently only 
#' 'use_rstudioapi' to force use of rstudioapi when working in an RStudio environment
#'
#' @returns directory (character)
#' @export
#'
#' @examples
#' confirm_and_locate_dir("Tests", caption = "Confirm or locate the 'test' directory")
confirm_and_locate_dir = function(dir = "", 
                                  caption = "select directory", 
                                  dir_caption = caption,
                                  ...){
  
  if(dir == "" && "dir" %in% ...names()){
    dir = list(...)[["expected_dir"]]
    warning("argument expected_dir has been deprecated. Please use 'dir' instead")
  } 
  
  if(!is.na(dir) && dir.exists(dir)) return(dir)
  
  locate_dir(dir = dir, caption = dir_caption, ...)
  
}


################################################################################
#' locate_sub
#'
#' @param file 
#' @param caption 
#' @param warn    show warnings (for example if used with file types that do not support subs, such as .txt or .csv)
#' @param multiple 
#' @param sub     an optional pre-selected sub (if it exists in the specified file)
#' @param always_ask    if FALSE and the sub exists in the file, it will return that sub without displaying a dialog.
#' @param ... 
#'
#' @returns sub (charcter)
#' @export
#' 
#' @examples
#' locate_sub(file = "test/test.xlsx", caption = "Locate a worksheet in test.xlsx")
locate_sub = function(
    file, 
    caption = NA, 
    sub = NA,
    warn = TRUE,
    multiple = FALSE,
    always_ask = FALSE, 
    ...){
  
  stopifnot(is.character(file) && length(file) == 1)
  
  if(is.na(sub) && "expected_sub" %in% ...names()){
    sub = list(...)[["expected_sub"]]
    warning("argument expected_sub has been deprecated. Please use 'sub' instead")
  }
  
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


# wrapper with alternate name
locate_table = function(...) { locate_sub(...) }


################################################################################
#' confirm_and_locate_file
#'
#' @param file 
#' @param caption 
#' @param file_caption 
#' @param always_ask 
#' @param ... 
#'
#' @returns  returns file path or FALSE if it cannot be confirmed
#' @export
#'
#' @examples
confirm_and_locate_file = function(
    file = NA,
    caption = NA,
    file_caption = caption,
    always_ask = FALSE,
    ...){
  # returns file path or FALSE if it cannot be confirmed
  
  if(is.na(file) && "expected_file" %in% ...names()){
    file = list(...)[["expected_file"]]
    warning("argument expected_file has been deprecated. Please use 'file' instead")
  }
  
  file = as.character(file)
  file_exists = file.exists(file)
  if(is.na(caption)){
    caption = ifelse(file_exists,
                     paste("Please Confirm file:", file),
                     paste(file, "not found. Please locate it!")
    )
  }
  
  if(!file_exists | always_ask) {
    
    confirmed = locate_file(caption = file_caption,
                            dir = dirname(file),
                            file = basename(file),
                            new = FALSE)
    
  }  else {
    
    confirmed = file
    
  }
  
  if(confirmed == "") confirmed = FALSE
  return(confirmed)
  
}
 


################################################################################
confirm_and_locate_sub = function(
    file, 
    sub = NA,
    caption = NA,
    always_ask = FALSE,
    warn = TRUE,
    ...){

  
  if(is.na(sub) && "expected_sub" %in% ...names()){
    sub = list(...)[["expected_sub"]]
    warning("argument expected_sub has been deprecated. Please use 'sub' instead")
  }
  
  if(!file.exists(file)) stop("file: '", file, "' not found. Use confirm_and_locate_input() to locate both the file and sub")

  available_subs = list_subs(file)
  
  if(length(available_subs) == 0) {
    if(warn) warning("No subs (table/sheet/layer) in file", confirmed_file, immediate. = TRUE)
    return(FALSE)
  }
    
  
  numeric_supported = are_numeric_subs_supported(file)
  if(is.numeric(sub) && numeric_supported && sub <= length(available_subs)) {
    
    found = TRUE
    sub = available_subs[[sub]]  # switch to the sub name
    
  }
  
  # sort out the best wording for the caption, depeding on scenario
  if(sub %in% available_subs) {  
    
    found = TRUE
    
    if(is.na(caption)) {
      caption = paste0("Please confirm Table/Sheet/Query: '", sub)
    }
    
  } else {
    
    found = FALSE 
    
    if(is.na(caption)) {
      caption = paste0("Table/Sheet/Query: '", sub,
                       "' not found in '", file, "'.\nPlease select one of the existing:")
    }
    
  } 
  
  
  if(always_ask | !found) {
    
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

# wrapper for alternate name
confirm_and_locate_table = function(...) { confirm_and_locate_sub(...) }

################################################################################
locate_input = function(
    file = NA,
    sub = NA,
    caption = NA, 
    file_caption = caption, 
    sub_caption = caption, 
    always_ask = FALSE,
    multiple = FALSE,  # applicable to subs
    warn = TRUE,
    ...){
  
  
  if(is.na(file) && "expected_file" %in% ...names()){
    file = list(...)[["expected_file"]]
    warning("argument expected_file has been deprecated. Please use 'file' instead")
  }
  if(is.na(sub) && "expected_sub" %in% ...names()){
    sub = list(...)[["expected_sub"]]
    warning("argument expected_sub has been deprecated. Please use 'sub' instead")
  }
  
  selected_file = locate_file(file = file,
                              caption = file_caption, 
                              multiple = FALSE,  # cannot handle >1 file and subs
                              ...)
  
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
#'
#' @param file   file path of the expected file (or a data_path of file and sub)
#' @param sub    name of the expected sub   (ignored if providing a data_path instead of a file)
#' @param caption   caption for both file_ and sub_ selector dialogs
#' @param file_caption   caption specifically for the file-selector dialog
#' @param sub_caption    caption specifically for the sub-selector dialog
#' @param always_ask     if TRUE will prompt for selection even if the file and sub are confirmed
#' @param ... 
#'
#' @returns  data_path (s3 object, list of file and sub) or FALSE if the file and sub could not be confirmed or were not selected.
#' @export
#'
#' @examples
#' confirm_and_locate("test/test.ods", "Sheet1")
#' confirm_and_locate("test/nosuch.xlsx", "Sheet_Nosuch")
#' confirm_and_locate(data_path(file = "test/test.ods", sub = "Sheet1"))
#' 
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
    if(!is.na(sub)) warning("Sub specified as part of data_path object and as argument call. Using data_path sub: '", x[["sub"]], "'")
    sub = x[["sub"]]
  }
  
  if(file == "" && "expected_file" %in% ...names()){
    file = list(...)[["expected_file"]]
    warning("argument expected_file has been deprecated. Please use 'file' instead")
  } 
  
  if(is.na(sub) && "expected_sub" %in% ...names()){
    sub = list(...)[["expected_sub"]]
    print(paste("Sub:", sub))
    warning("argument expected_sub has been deprecated. Please use 'sub' instead")
  } 
 
  
  
  confirmed_file = confirm_and_locate_file(file, 
                                      file_caption = file_caption,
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
#' @description confirms if both file and sub exist. 
#' 
#' Method for standard input
#' confirm_input(file, sub)
#' 
#' Method for data_path input
#' confirm_input(x)
#' 
#' @param file  (or s3 data_path)
#' @param sub 
#'
#' @returns
#' @export
#'
#' @examples
#' # for character inputs (file, sub)
#' confirm_input("test/test.ods", "Sheet1")
#' 
#' # for s3 data_path
#' confirm_input(data_path(file = "test/test.ods", sub = "sheet1")) 
#' 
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

