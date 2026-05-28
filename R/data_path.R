# data_path
# s3 class for data_path, for file-sub combinations
# emphasis on flexible use. There are two possible function calls: 


#' data_path s3 object
#' @description
#' `data_path` is an S3 generic used to describe a file-sub combination. The s3
#' objects are essentially a named list, with items 'file' and 'sub'
#'
#' `r doclisting::methods_list("data_path")`
# data_path(file, sub)
# data_path(x),   where x is a list (or vector) of file and sub



#' data_path
#'
#'
#' @param file 
#' @param sub 
#' @param ... ignored, for future development
#'
#' @returns data_path
#' @export
#'
#' @examples
#' dp = data_path(file = "test/test.ods", sub = "Sheet1")
#' dp
data_path = function(file, sub = NA, ...){
  # fp can either be a single-element file-path or a 2-element list or vector 
  # of file-path and sub (optionally named).
  # This allows passing file & sub as list 
  # sub should be a table/sheet/layer/query/view name, but could also be a number (e.g. 2 = 2nd Excel worksheet)
  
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


#' @export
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

#' @export
is.data_path = function(x, ...){
  
  inherits(x, "data_path") && all(c("file", "sub") %in% names(x))
  
}


#' @export
data_path_exists = function(file, sub = NA){
  # file can be file-path,
  # or file can be a data_path.
  
  dp = data_path(file, sub) #coerce to data_path
  stopifnot(is.data_path(dp))
  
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




