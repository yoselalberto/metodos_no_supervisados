if (requireNamespace("bspm", quietly = TRUE)) {
  try(bspm::disable(), silent = TRUE)
}

local({
  share <- file.path(getwd(), "renv", "local", "share")
  if (dir.exists(file.path(share, "proj"))) {
    Sys.setenv(
      GDAL_DATA = file.path(share, "gdal"),
      PROJ_LIB = file.path(share, "proj"),
      PROJ_DATA = file.path(share, "proj")
    )
    xml <- file.path(share, "udunits", "udunits2.xml")
    if (file.exists(xml)) Sys.setenv(UDUNITS2_XML_PATH = xml)
  }
})

source("renv/activate.R")

# WSL has no Linux browser. Open local files in the Windows default browser.
open_in_browser <- function(path) {
  path <- normalizePath(path, winslash = "/", mustWork = TRUE)
  if (!nzchar(Sys.which("wslpath")) || !nzchar(Sys.which("powershell.exe"))) {
    utils::browseURL(path)
    return(invisible(path))
  }
  win <- system2("wslpath", c("-w", path), stdout = TRUE)[[1]]
  win <- chartr("\\", "/", win)
  if (startsWith(win, "//")) {
    url <- paste0("file:", win)
  } else {
    url <- paste0("file:///", win)
  }
  url <- gsub(" ", "%20", url, fixed = TRUE)
  ps <- paste0("Start-Process '", gsub("'", "''", url, fixed = TRUE), "'")
  status <- system2("powershell.exe", c("-NoProfile", "-Command", ps))
  if (!identical(status, 0L)) {
    stop("Could not open ", url, " in the default browser.")
  }
  invisible(path)
}

knit_and_open <- function(input, ...) {
  output <- rmarkdown::render(input, ...)
  for (path in output) {
    if (file.exists(path)) open_in_browser(path)
  }
  output
}
