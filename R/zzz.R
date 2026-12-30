.onLoad <- function(libname, pkgname) {
  links_reset()
  frontend_start()
}

.onUnload <- function(libpath) {
  frontend_stop()
}
