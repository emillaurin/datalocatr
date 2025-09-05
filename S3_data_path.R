# an s3 class for data_path, for file-sub combinations
# 

new_data_path = function(file, sub, 
                             file_extension = "", 
                             file_type = "") {
  
  filepath = file # less confusing naming
  
  stopifnot(sapply(filepath, is.character))
  stopifnot(is.na(sub) || is.character(sub))
  
  structure(
    list(file = filepath, sub = sub),
    class = c("data_path", "list"),
    file_extension = file_extension
  )
  
}




validate_data_path = function(x){
  is.list(x) && 
  length(setdiff(names(x), c("file", "sub"))) == 0 && 
  !is.na(x$file)
  
  #path_type = attr(x, "path_type")
  #stopifnot(path_type %in% c("file", "file_sub", "directory"))
  
}


data_path = function(file, sub = as.character(NA), ...){
  
  file_path = file # less confusing
  # Generic. Allow passing file & sub as list 
  
  stopifnot(sapply(file_path, is.character))
  stopifnot(is.na(sub) || is.character(sub))
  
  if(is.list(file_path) & length(file_path) == 2 & is.na(sub)){
    
    if("file" %in% names(file_path) & "sub" %in% names(file_path)){
      file = file_path$file
      sub = file_path$sub
    } else if ("file" %in% names(file_path)) {
      file = file_path$file
      sub = file_path[names(file_path) != "file"][[1]] # sub must the the 'other' value
    } else if ("sub" %in% names(file_path)){
      sub = file_path$sub
      file = file_path[names(file_path) != "sub"][[1]] # file must the the 'other' value
    } else {
      # assume file then sub
      file = file_path[[1]]
      sub = file_path[[2]]
    }
  }
  
  file_extension = tolower(tools::file_ext(file))
  
  new_data_path(file, as.character(sub), file_extension, ...)
}



print.data_path = function(x, ...){
  stopifnot(validate_data_path(x))
  
  printout = paste(names(x), ": ", x, collapse = "\n", sep = "")
  cat(printout, "\n")
  invisible(x)
  
}


is.data_path = function(x, ...){
  
  inherits(x, "data_path")
  
}


data_exists = function(x, ...){
  
  dp = data_path(x) #coerce to data_path
  
  stopifnot(is.data_path(dp))
  
  file.exists(dp$file) &&
    ifelse(is.na(dp$sub), TRUE, dp$sub %in% list_subs(dp$file))
  
}




