*! version 1.1.7  2026-12-27  Eric A. Booth, Sr Researcher, Texas 2036
*! residualundoc: residual-method estimator of the undocumented population.
*! -----------------------------------------------------------------------------
*! Implements a family of residual-method estimators of the undocumented
*! (unauthorized) immigrant population, following Warren, Warren & Zheng (2023),
*! "A New Residual Approach for Estimating Undocumented Populations,"
*! International Migration Review, DOI 10.1177/01979183231195280.
*!
*! Residual identity (Warren et al. 2023):
*!    U_t = C_t - L_t
*! where C_t is survey-measured noncitizens (ACS, adjusted for undercount) and
*! L_t is the legal noncitizen population reconstructed year-by-year from
*! administrative data (DHS lawful admissions, naturalizations, mortality via
*! life tables, and derived-from-ACS emigration). Because L_t moves slowly,
*! theta_t = U_t/C_t = 1 - L_t/C_t is a slow-moving demographic quantity that
*! can be linearly interpolated between years with credible published U_t
*! anchors (e.g., Pew, MPI, CMS residual-method releases).
*!
*! Subcommands:
*!   residualundoc interp        Anchor-interpolation over time (theta interpolation)
*!   residualundoc apply         Cross-sectional: one theta across units, with an
*!                               optional benchmark vs a direct estimate
*!   residualundoc direct        Direct year-by-year residual (Warren et al.)
*!   residualundoc transport     Rate transport on odds/logit/ratio scale
*!   residualundoc triangulate   Multi-source comparison at a given year
*!
*! The interp/apply/transport/triangulate subcommands operate on aggregated
*! counts and rates. To disaggregate below the published tables, tabulate the
*! survey noncitizen counts by subgroup from ACS PUMS microdata (with replicate
*! weights for standard errors) and feed those cell counts to -apply- and
*! -transport-; see -help residualundoc- (PUMS integration) and the worked
*! example do-file.
*!
*! See -help residualundoc- for full syntax and options.
*! -----------------------------------------------------------------------------

program define residualundoc, rclass byable(onecall)
    version 15.0

    // byable(onecall) passes the by prefix to residualundoc_interp.  by: is
    // supported for interp only; the other subcommands work on one series or
    // cross-section.
    gettoken subcmd 0 : 0, parse(" ,")
    local subcmd = strtrim(`"`subcmd'"')
    if `"`subcmd'"' == "" {
        di as err "specify a subcommand (interp, apply, direct, transport, or " ///
            "triangulate), or a year variable and a noncitizen variable"
        exit 198
    }
    local known "interp apply direct transport triangulate"
    if !`: list subcmd in known' {
        // No recognized subcommand -> default to -interp-.
        local 0 `"`subcmd' `0'"'
        local subcmd "interp"
    }

    if _by() & "`subcmd'" != "interp" {
        di as err "residualundoc `subcmd' may not be combined with by; " ///
            "by: is supported with residualundoc interp only"
        exit 190
    }

    if "`subcmd'" == "interp" {
        if _by() {
            by `_byvars' `_byrc0': residualundoc_interp `0'
        }
        else residualundoc_interp `0'
    }
    else if "`subcmd'" == "apply" {
        residualundoc_apply `0'
    }
    else if "`subcmd'" == "direct" {
        residualundoc_direct `0'
    }
    else if "`subcmd'" == "transport" {
        residualundoc_transport `0'
    }
    else if "`subcmd'" == "triangulate" {
        residualundoc_triangulate `macval(0)'
    }
    return add
end
