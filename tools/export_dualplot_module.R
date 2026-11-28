# tools/export_dualplot_module.R
# Convert standalone dualplot package R/ files into internal module file(s)

export_dualplot_module <- function(
    src_dir = "R",
    out_dir = "module",
    files = c(
      "dualplot.R",
      "dualplot_aesthetics.R",
      "dualplot_base.R",
      "dualplot_gg.R"
    ),
    keep_exports = c("theme_monograph", "par_monograph"),
    drop_null_coalesce = FALSE,
    bundle = TRUE,
    bundle_file = "dualplot-module.R",
    header = c(
      "# Generated from dualplot package — do not edit by hand",
      "# Source: https://github.com/ryo-asashi/dualplot"
    )
) {
  if (!dir.exists(out_dir)) {
    dir.create(out_dir, recursive = TRUE)
  }

  converted <- lapply(files, function(fname) {
    src_path <- file.path(src_dir, fname)
    if (!file.exists(src_path)) {
      stop(sprintf("source file not found: %s", src_path), call. = FALSE)
    }
    lines <- readLines(src_path, warn = FALSE, encoding = "UTF-8")
    if (isTRUE(drop_null_coalesce)) {
      lines <- lines[!grepl("^`%\\|\\|%`\\s*<-", lines)]
    }
    convert_roxygen_blocks(lines, keep_exports = keep_exports)
  })
  names(converted) <- files

  if (isTRUE(bundle)) {
    bundled <- character(0L)
    for (fname in files) {
      bundled <- c(bundled, "", converted[[fname]], "")
    }
    if (length(header) > 0L) {
      bundled <- c(header, "", bundled)
    }
    out_path <- file.path(out_dir, bundle_file)
    writeLines(bundled, out_path, useBytes = FALSE)
    message("Wrote: ", out_path)
    return(invisible(out_path))
  }

  out_paths <- character(length(files))
  for (idx in seq_along(files)) {
    fname <- files[idx]
    lines <- converted[[fname]]
    if (length(header) > 0L) {
      lines <- c(header, "", lines)
    }
    out_path <- file.path(out_dir, fname)
    writeLines(lines, out_path, useBytes = FALSE)
    message("Wrote: ", out_path)
    out_paths[idx] <- out_path
  }
  invisible(out_paths)
}

convert_roxygen_blocks <- function(lines, keep_exports = character(0L)) {
  n <- length(lines)
  out <- character(0L)
  i <- 1L

  while (i <= n) {
    if (grepl("^#'", lines[i])) {
      # Collect contiguous roxygen block
      j <- i
      while (j <= n && grepl("^#'", lines[j])) {
        j <- j + 1L
      }
      block <- lines[i:(j - 1L)]

      # Find the next non-empty line to identify the target object name
      k <- j
      while (k <= n && !nzchar(trimws(lines[k]))) {
        k <- k + 1L
      }
      target_name <- NA_character_
      if (k <= n) {
        m <- regexec("^([A-Za-z0-9_.`]+)\\s*(<-|=)", trimws(lines[k]))
        reg <- regmatches(trimws(lines[k]), m)[[1L]]
        if (length(reg) >= 2L) {
          target_name <- gsub("`", "", reg[2L])
        }
      }

      if (!is.na(target_name) && target_name %in% keep_exports) {
        out <- c(out, block)
      } else {
        # Strip @export / @exportS3Method and @keywords internal, add @noRd
        block <- block[!grepl("^#'\\s*@export(S3Method)?\\b", block)]
        block <- block[!grepl("^#'\\s*@keywords\\s+internal\\b", block)]
        if (!any(grepl("^#'\\s*@noRd\\b", block))) {
          # Trim trailing empty "#'" lines before appending @noRd
          while (length(block) > 0L && grepl("^#'\\s*$", block[length(block)])) {
            block <- block[-length(block)]
          }
          block <- c(block, "#' @noRd")
        }
        out <- c(out, block)
      }
      i <- j
    } else {
      out <- c(out, lines[i])
      i <- i + 1L
    }
  }
  out
}

# Example usage:
export_dualplot_module(src_dir = "R", out_dir = "module") # -> module/dualplot-module.R
# export_dualplot_module(src_dir = "R", out_dir = "module", bundle = FALSE) # -> 4 files
