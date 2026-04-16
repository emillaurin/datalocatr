
datalocatr_sub_types = list()


ask_install_packages = function(packages, test = FALSE){
  
  for(pkg in packages){
    
    if(!pkg %in% installed.packages() | test) {
      
      confirm_install = tk_list_dialog(
        title = "Install required packages?",
        label_header = paste("Package", pkg, "is required to read subs.",
                             "\nDo you wish to install this package?"),
        choices = c("yes", "no"),
        preselect = "yes"
      ) 
      
      if(confirm_install == "yes")  {
        message("installing: ", pkg)
        install.packages(pkg)
      } else {
        stop("Unable to read subs without required package ", pkg)
      }
    }
  }
}


datalocatr_add_sub_type = function(extensions, fun, pkg_req = ""){
  
    for(e in extensions){
      if(substr(e, 1, 1) == ".") e = substr(e, 2, nchar(e))
      .GlobalEnv[["datalocatr_sub_types"]][[e]] = list(
        fun = fun,
        pkg = pkg_req
      )
    }
}


list_subs = function(file, warn = TRUE, ...){
  
  if(!file.exists(file)) stop("File '", file, "' does not exist")
  
  type = tools::file_ext(file)
  
  if(!type %in% names(.GlobalEnv[["datalocatr_sub_types"]])) {
    if(warn) warning("No function specified for reading subs from files of type '", type, "'")
    return(character())
  }
  
  # check if required package(s) installed
  req_pkg = .GlobalEnv[["datalocatr_sub_types"]][[type]][["pkg"]]
  if(req_pkg != "") ask_install_packages(req_pkg)
  
  fun_used = capture.output(print(.GlobalEnv[["datalocatr_sub_types"]][[type]][["fun"]])) 
  
  do.call(.GlobalEnv[["datalocatr_sub_types"]][[type]][["fun"]], list(file, ...))
  
}




# Add specific sub-read functions

## Excel ----

  datalocatr_add_sub_type(c("xlsx","xlsm", "xls"), 
                          fun = function(file){readxl::excel_sheets(path = file)},
                          pkg_req = "readxl")
  
  datalocatr_add_sub_type(c("gpkg", "shp", "spatialite", "kml", "kmz", "nc4", "grb", "gdb", 
                 "ntf", "osm", "geojson", "gml",
                 "gpx", "vct", "vdc", "dlg", "tab", "dat", "id", "map", "ind",
                 "vmds", "sl3", "sfx", "dwf", "dwg", "dxf", "dem", "hdf"),
               fun = function(file){sf::st_layers(dsn = file)[[1]]},
               pkg_req = "sf"
  )

## Open Document format --------
  
  datalocatr_add_sub_type(c("ods", "fods"), 
                          function(f) readODS::ods_sheets(f),
                          "readODS")

## SQlite (most common suffixes: db and sqlite) ----------
  
  datalocatr_add_sub_type(
    extensions =  c("db", "sqlite"),
    pkg_req = "RSQLite",
    fun = function(f){
      tryCatch({db = RSQLite::dbConnect(RSQLite::SQLite(), file)},
               warning = function(w){
                 print(paste("Unnable to Connect to database:", file))
                 print("Check that the file path is correct")
                 stop("Unnable to Connect to database:", file)
               })
      
      
      subs = RSQLite::dbListTables(db)
      
      RSQLite::dbDisconnect(db)
    }
  )

## MS Access 2007 --------------
  
  datalocatr_add_sub_type(
    extensions = "accdb",
    pkg_req = "RODBC",
    fun = function(f){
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
    }
  )
  
  datalocatr_add_sub_type(
    extensions = "mdb",
    pkg_req = "RODBC",
    fun = function(f){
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
    }
  )

