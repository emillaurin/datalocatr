# Tools for digging into files and preparing a list of subs,
# Sheets, layers, tables, queries, views, etc.,


datalocatr_sub_readable_types = c(
  c("xls", "xlsx", "xlsm"),
  c("gpkg", "shp", "spatialite", "kml", "kmz", "nc4", "grb", "gdb", 
    "ntf", "osm", "geojson", "gml",
    "gpx", "vct", "vdc", "dlg", "tab", "dat", "id", "map", "ind",
    "vmds", "sl3", "sfx", "dwf", "dwg", "dxf", "dem", "hdf"),
  "accdb",
  c("sqlite", "db"),
  c("ods", "fods")
)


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


list_subs = function(file, warn = TRUE, stop_if_none = FALSE){
  
  stopifnot(is.character(file) && length(file) == 1)
  if(!file.exists(file)) {
    if(warn) warn("file: '", file, "' not found")
    return()
  }
  
  file_extension_lc = tolower(tools::file_ext(file))
  
  if(!file_extension_lc  %in% datalocatr_sub_readable_types){
    
    msg = paste0("Unable to read sub tables (tables, sheets, layers) from file types: '.", tools::file_ext(file), "'")
    
    if(stop_if_none){
      stop(msg)
    } else if(warn) {
      warning(msg)
    }
  }
  
  if(file_extension_lc %in% c("xls", "xlsx", "xlsm")){
    
    ask_install_packages("readxl")
    
    subs = readxl::excel_sheets(file)
    
  } else if (file_extension_lc %in% c("gpkg", "shp", "spatialite", "kml", "kmz", "nc4", "grb", "gdb", 
                                   "ntf", "osm", "geojson", "gml",
                                   "gpx", "vct", "vdc", "dlg", "tab", "dat", "id", "map", "ind",
                                   "vmds", "sl3", "sfx", "dwf", "dwg", "dxf", "dem", "hdf")) {
    
    ask_install_packages("sf")
    
    subs = sf::st_layers(file)$name
    
  } else if (file_extension_lc %in% c("db", "sqlite")){
    
    ask_install_packages("RSQLite")
    
    tryCatch({db = RSQLite::dbConnect(RSQLite::SQLite(), file)},
             warning = function(w){
               print(paste("Unnable to Connect to database:", file))
               print("Check that the file path is correct")
               stop("Unnable to Connect to database:", file)
             })
    
    
    subs = RSQLite::dbListTables(db)
    
    RSQLite::dbDisconnect(db)
    
  } else if (file_extension_lc == "accdb"){
    
    ask_install_packages("RODBC")
    
    tryCatch({db = RODBC::odbcConnectAccess2007( file )},
             warning = function(w){
               print(paste("Unnable to Connect to database:", file))
               print("Check that the file path is correct")
               print("Check that you have the 64 bit MS Access Drivers Installed")
               print("The Drivers can be downloaded from: https://www.microsoft.com/en-us/download/details.aspx?id=54920")
               stop("Unnable to Connect to database:", file)
             })
    
    
    subs = subset(RODBC::sqlTables(db), TABLE_TYPE %in% c("TABLE", "VIEW"))[["TABLE_NAME"]]
    RODBC::odbcClose(db)
    
  } else if (file_extension_lc %in% c("ods", "fods")) {  
    
    ask_install_packages("readODS")
    
    subs = readODS::list_ods_sheets(file)
    
  } else {
    
    subs = vector(mode = "character") 
    
  }
  
  return(subs)
  
}
