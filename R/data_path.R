# data_path
# s3 class for data_path, for file-sub combinations
# Part of datalocatr
# Emil Laurin
# 2026

# to avoid NAMESPACE errors or errors from unstated dependencies in examples ...
ignore_unused_imports = function() {
  readxl::read_excel()
  writexl::write_xlsx()
  readODS::read_ods()
}


#' data_path
#' @description create a data_path object, which is essentially a named list of file and sub(-element)
#' @param file the path
#' Note: file can either be a single-element character file-path or a 2-element list or vector
#' of file-path and sub (optionally named), equivalent to passing file & sub as list or from an existing data_path
#' sub should be a table/sheet/layer/query/view name, but could also be a number (e.g. 2 = 2nd Excel worksheet)
#' @param sub the name of the sub-element (table, query, sheet, layer, etc)
#' @param ... ignored, for future development
#' @returns data_path
#' @export
#'
#' @examples
#' dp = data_path(file = "test/test.ods", sub = "Sheet1")
#' dp
#' dp2 = data_path(list("test/test.ods", "Sheet1"))
#' dp2
data_path = function(file, sub = NA, ...){


  fp = file  # a bit less confusing

  if(is.na(sub)) sub = NA_character_
  if(!any(sapply(fp, is.character))) stop("fp must be a character file-path or a list of character file-path and sub")
  if(!is.na(sub) & length(fp) > 1) stop("Invalid arguments, cannot have length(file) > 1 if sub is not NA. Inputs can either be of the form file = list(file, sub) or file = x, sub = y")
  if(length(fp) > 2) stop("file cannot be > 2 elements (length(file) > 2)")

  # if fp is a two element list, parse out the file/sub portions
  if(length(fp) == 2 ){
    if("file" %in% names(fp) & "sub" %in% names(fp)){
      f = fp[["file"]]
      sub = fp[["sub"]]
    } else if ("file" %in% names(fp)) {
      f = fp[["file"]]
      sub = fp[names(fp) != "file"][[1]] # sub must the the 'other' value
    } else if ("sub" %in% names(fp)){
      sub = fp[["sub"]]
      f = fp[names(fp) != "sub"][[1]] # file must the the 'other' value
    } else {
      # assume file then sub
      f = fp[[1]]
      sub = fp[[2]]
    }
  } else {
    f = fp
  }

  file_extension = tolower(tools::file_ext(file))

  structure(
    list(file = f,
         sub = sub),
    class = c("data_path", "list"),
    file_extension = file_extension
  )

}

#' as.data_path
#' @description coerce to a list or character vector to a data_path
#' @param x list, character vector or an existing data_path
#' If x is a named list or character vector, a data_path is created from the named 'file' and 'sub'
#' If x is an unnamed list, a data_path is created using the first element as the file and the second as sub
#' If x is a character of length 1, it is assumed to be the file, and the sub is taken as NA
#' @details sub the name of the sub-element (table, query, sheet, layer, etc)
#' @returns data_path
#' @export
#'
#' @examples
#' dp = as.data_path(list("test/test.ods", "Sheet1"))
#' dp
as.data_path = function(x){
  data_path(x)
}

#' @export
print.data_path = function(x, ...){
  stopifnot(is.data_path(x))

  printout = paste(names(x), ": ", x, collapse = "\n", sep = "")
  cat(printout, "\n")
  invisible(x)

}


#' is.data_path
#' @description tests is x is a valid data_path
#' @param x an object to test
#' @param ... not used
#' @export
#' @examples
#' dp = data_path(file = "test.txt", sub = NA)
#' is.data_path(dp)  #TRUE
#' is.data_path("Nosuch") #FALSE
#' is.data_path(list(file="Test.xlsx", sub = "Sheet1")) # FALSE -- list needs to be coerced
#' is.data_path(as.data_path(list(file="Test.xlsx", sub = "Sheet1"))) # TRUE
is.data_path = function(x, ...){

  inherits(x, "data_path") && all(c("file", "sub") %in% names(x))

}


#' data_path_exists
#' @description tests if the data_path points to existing file (and if appropriate, existing sub-element)
#' @param file file or data_path (s3 object) to test for existence
#' @param sub (optional) the sub-element to test for existence. Ignored if 'file' is a data_path
#' @export
#' @examples
#' \dontrun{
#' tf = paste0(tempfile(),xlsx)
#' dp = data_path(file = tf, sub = "Sheet1")
#'
#' data_path_exists(dp)  # FALSE
#'
#' library(writexl)
#' write_xlsx(x = data.frame(a = "ok"), path = tf)
#'
#' data_path_exists(dp)  # TRUE -- unless there was an error creating this file
#' }
data_path_exists = function(file, sub = NA){
  # file can be file-path,
  # or file can be a data_path.

  if(is.data_path(file)) {
    dp = file
  } else {
    dp = data_path(file, sub) #coerce to data_path
  }

  stopifnot(is.data_path(dp)) #confirm coersion or supplied type is correct

  if(!file.exists(dp[["file"]])) return(FALSE)

  dp_subs = list_subs(dp)

  if(is.na(dp[["sub"]])) return(TRUE) # file exists; sub may/may not be relevant. Message?

  if(is.numeric(dp[["sub"]])){

    ext =  tools::file_ext(dp[["file"]])

    if(!.GlobalEnv[["datalocatr_sub_types"]][[ext]][["sub_by_number"]]) {
      stop("sub cannot be identified by number for this file type")
    }

    if(dp[["sub"]] > length(dp_subs)) {
      message("sub (", dp[["sub"]], ") > number of subs in x (", length(dp_subs), ")")
      return(FALSE)
    }

    return(TRUE)

  }

  sub_exists = dp[["sub"]] %in% dp_subs
  return(sub_exists)

}




