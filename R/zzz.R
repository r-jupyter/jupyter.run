.onLoad <- function(libname, pkgname) {
  links_reset()
  frontend_start()
  errors_start()
}

.onUnload <- function(libpath) {
  errors_stop()
  frontend_stop()
}
