# try_parent_dir_if_non_existent
# Internal helper function to recursively test parent directories of a path
# until a valid (existing) directory is found. Ultimately stopping at /

#' try_parent_dir_if_non_existent
#' @param x directory to test for existence
#' @return highest-level directory that is found to exist. Ultimately "/" if nothing else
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
