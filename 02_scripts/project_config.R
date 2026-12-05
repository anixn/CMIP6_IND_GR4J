# project_config.R -- the one authoritative source for project-wide settings.
#
# Toolkit WORKFLOW R3: periods, thresholds and seeds must have one
# authoritative source and must not be duplicated in scripts. Every setup file
# sources this file; downstream modules read the prefixed aliases created there.
#
# Nothing here depends on the repository root, so it is safe to source from the
# project root or from inside 02_scripts/.

## ---- Analysis periods (out-of-sample discipline) --------------------------
# 1981 is the warm-up year; parameters are fitted 1982-2000; scoring is
# 2001-2014. Never score a model on data used to fit it.
proj_period_start <- as.Date("1981-01-01")
proj_period_end   <- as.Date("2014-12-31")
proj_calib_start  <- as.Date("1981-01-01")   # warm-up included
proj_calib_end    <- as.Date("2000-12-31")
proj_valid_start  <- as.Date("2001-01-01")
proj_valid_end    <- as.Date("2014-12-31")

## ---- Random seed for every bootstrap (catchment-level) --------------------
proj_seed <- 20261118L

## ---- Projection windows ---------------------------------------------------
# Two window sets are used deliberately:
#   proj_windows_agg  -- forcing aggregation over the downloaded SSP block
#                        (starts in 2015, includes 2015-2020);
#   proj_windows      -- analysis windows with one year of real warm-up.
# The archive has no 2061-2080 files, so the far window starts in 2082 and
# that period is excluded, never interpolated.
proj_windows_agg <- list(
   near = c(as.Date("2015-01-01"), as.Date("2040-12-31")),
   mid  = c(as.Date("2041-01-01"), as.Date("2060-12-31")),
   long = c(as.Date("2081-01-01"), as.Date("2100-12-31"))
)

proj_windows <- data.frame(
   window     = c("2021-2040", "2041-2060", "2082-2100"),
   start      = as.Date(c("2021-01-01", "2041-01-01", "2082-01-01")),
   end        = as.Date(c("2040-12-31", "2060-12-31", "2100-12-31")),
   warm_start = as.Date(c("2020-01-01", "2040-01-01", "2081-01-01")),
   stringsAsFactors = FALSE
)

proj_scenarios <- c("ssp126", "ssp245", "ssp370", "ssp585")
