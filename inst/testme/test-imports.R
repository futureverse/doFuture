library(doFuture)

import_from <- doFuture:::import_from
import_future <- doFuture:::import_future
queryRCmdCheck <- doFuture:::queryRCmdCheck
inRCmdCheck <- doFuture:::inRCmdCheck

message("*** import_from() ...")

## (a) The object exists
fcn <- import_from("nbrOfWorkers", package = "future")
str(fcn)
stopifnot(is.function(fcn), identical(fcn, future::nbrOfWorkers))

## (b) The object does not exist, but there is a default
default <- function() "default"
fcn <- import_from("no_such_function", package = "future", default = default)
str(fcn)
stopifnot(is.function(fcn), identical(fcn, default))

## (c) The object does not exist and there is no default
res <- tryCatch({
  import_from("no_such_function", package = "future")
}, error = identity)
str(res)
stopifnot(
  inherits(res, "error"),
  grepl("No such 'future' function", conditionMessage(res))
)

## (d) Non-function modes are supported too
env <- import_from(".debug", mode = "environment",
                   default = new.env(parent = emptyenv()), package = "future")
stopifnot(is.environment(env))

message("*** import_from() ... DONE")


message("*** import_future() ...")

fcn <- import_future("nbrOfWorkers")
stopifnot(is.function(fcn), identical(fcn, future::nbrOfWorkers))

fcn <- import_future("no_such_function", default = default)
stopifnot(identical(fcn, default))

message("*** import_future() ... DONE")


message("*** Functions imported when package is loaded ...")

ns <- getNamespace("doFuture")
future_ns <- getNamespace("future")

## Imported as-is
names <- c(
  "make_rng_seeds", "next_random_seed", "set_random_seed",
  "stop_if_not", "hpaste", "trim"
)
for (name in names) {
  message("- ", name, "()")
  stopifnot(
    is.function(ns[[name]]),
    identical(ns[[name]], future_ns[[name]])
  )
}

## Imported as-is, if it exists, otherwise a built-in fallback is used,
## e.g. future (<= 1.83.0) does not have get_namespace_version()
message("- get_namespace_version()")
fcn <- ns[["get_namespace_version"]]
stopifnot(is.function(fcn))
if (exists("get_namespace_version", mode = "function", envir = future_ns, inherits = FALSE)) {
  stopifnot(identical(fcn, future_ns[["get_namespace_version"]]))
}
stopifnot(fcn("doFuture") == packageVersion("doFuture"))
res <- tryCatch(fcn("no_such_package"), error = identity)
stopifnot(inherits(res, "error"))

## Imported with a different default for argument 'debug'
names <- c(
  "mdebug", "mdebugf", "mdebug_push", "mdebugf_push", "mdebugf_pop",
  "mprint", "mstr"
)
for (name in names) {
  message("- ", name, "()")
  stopifnot(
    is.function(ns[[name]]),
    identical(body(ns[[name]]), body(future_ns[[name]])),
    isTRUE(formals(ns[[name]])[["debug"]])
  )
}

## Shared environment
stopifnot(
  is.environment(ns[[".debug"]]),
  identical(ns[[".debug"]], future_ns[[".debug"]])
)

## Imported from 'future.apply'
stopifnot(identical(ns[["makeChunks"]], getNamespace("future.apply")[["makeChunks"]]))

message("*** Functions imported when package is loaded ... DONE")


message("*** queryRCmdCheck() ...")

res <- queryRCmdCheck()
print(res)
stopifnot(
  is.character(res),
  length(res) == 1L,
  res %in% c("notRunning", "checkingTests", "checkingExamples")
)

evidences <- attr(res, "evidences")
str(evidences)
stopifnot(
  is.list(evidences),
  all(c("vanilla", "tests", "pwd", "examples", "win-builder") %in%
      names(evidences)),
  all(vapply(evidences, FUN = is.logical, FUN.VALUE = FALSE)),
  all(lengths(evidences) == 1L)
)

message("*** queryRCmdCheck() ... DONE")


message("*** inRCmdCheck() ...")

res <- inRCmdCheck()
print(res)
stopifnot(is.logical(res), length(res) == 1L, !is.na(res))

## The result is cached, i.e. the second call gives the same answer
res2 <- inRCmdCheck()
stopifnot(identical(res2, res))

message("*** inRCmdCheck() ... DONE")
