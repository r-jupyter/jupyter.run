.onLoad <- function(libname, pkgname) {
  links_reset()
  frontend_start()
  errors_start()
  text_start()
}

.onUnload <- function(libpath) {
  text_stop()
  errors_stop()
  frontend_stop()
}
