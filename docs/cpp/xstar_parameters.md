# XSTAR input parameter reference

This reference covers the 59 public parameters accepted by `xstar-cpp` in xstar-tools 0.6.91.5. It follows the organization of the XSTAR Manual (Table 1 and Chapter 4), but the defaults, bounds and native behavior below are taken from `xstar_parameter_contract.hpp` and the production implementation. Values are case-sensitive parameter names; units are cgs unless otherwise stated. The atomic data are a separate required input (see the atomic-data setup guide).

## Setting parameters

Pass a HEASoft/IRAF-style `xstar.par` via `--input`, or specify one or more `key=value` arguments directly. Trailing assignments override the file; omitted quantities are initialized to native defaults. There is no interactive parameter prompting or automatic learning of the last run. Quote values containing spaces, e.g. `modelname="AGN slab"`. The parameter-file structure is illustrated below:

```text
spectrum,s,a,pow,,,"Incident spectral shape"
trad,r,a,-1,,,"Energy spectral index"
density,r,a,1e12,,,"Hydrogen density"
column,r,a,1e20,,,"Hydrogen column"
rlogxi,r,a,1,,,"log10 ionization parameter"
niter,i,a,99,,,"Thermal iterations"
modelname,s,a,AGN,,,"Model name"
```

Fields are name, type (`r` real, `i` integer, `s` string), mode, value, minimum, maximum and prompt. The native contract, not the file's optional minimum/maximum fields, defines validation. Integers must be integral; numbers must be finite. A permitted numerical range does not guarantee a physically realizable model: in particular use positive luminosity, density, temperature, and column, and positive pressure in constant-pressure mode. Retain `--parameters-out parameters.json` to audit the resolved inputs.

## Physical and incident-radiation parameters

Defaults and inclusive bounds are shown below. A dash denotes no numeric bound in the contract. See the physical model chapter for derivations and assumptions.

| Parameter | Type | Default | Allowed range | Physical meaning / use |
|---|---|---|---|---|
| `cfrac` | real | `0.0` | 0 to 1 | Global covering fraction; controls inward escape and radiation recycling. Native default is 0 (not the 1 in the legacy manual table). |
| `temperature` | real | `400.0` | 0 to 10000 | Initial gas temperature, in units of $10^4$ K; fixed when niter is nonpositive. |
| `lcpres` | integer | `0` | 0 to 1 | 0: prescribed hydrogen density; 1: constant-pressure calculation. |
| `pressure` | real | `0.03` | 0 to 1 | Gas pressure (dyn cm$^{-2}$), used for lcpres=1. |
| `density` | real | `10000.0` | 0 to 1e+21 | Inner-face hydrogen density (cm$^{-3}$); pressure mode determines density from pressure and temperature. |
| `spectrum` | string | `pow` | — | Incident spectral family: pow, bbody, brems, bremss, or file. |
| `spectrum_file` | string | `spct.dat` | — | Incident spectral table path, for spectrum=file. |
| `spectun` | integer | `0` | 0 to 2 | File ordinate convention: 0 energy, 1 photon number, 2 log10 energy. |
| `trad` | real | `-1.0` | — | Energy index for pow; source temperature for thermal spectra (see below). |
| `rlrad38` | real | `1e-06` | 0 to 1e+10 | Ionizing luminosity in units of $10^{38}$ erg s$^{-1}$ (1–1000 Ry). |
| `column` | real | `1e+17` | 0 to 1e+25 | Requested radial hydrogen column (cm$^{-2}$). |
| `rlogxi` | real | `5.0` | -10 to 10 | Logarithm of the boundary ionization parameter: $\log_{10}\xi$ for lcpres=0 or $\log_{10}\Xi$ for lcpres=1. |
| `abundtbl` | string | `xdef` | — | Reference abundance mixture (see below). |

## Elemental abundances

Each element has an independent dimensionless multiplier in the inclusive interval 0 to 100. The physical number abundance is the chosen base abundance times the multiplier: $A_Z=A_Z^{(0)}m_Z$, and $n_Z=A_Z n_{\rm H}$ for the usual hydrogen-normalized composition. A zero multiplier excludes the element. Normally keep `habund=1`; changing it does not renormalize the entire mixture. Defaults exclude Li, Be and B. The first table lists all 30 multipliers. The two numerical tables below give every supported base composition as number abundance relative to hydrogen before multiplication (not mass fractions).

| Z | Element | Parameter | Default |
| --- | --- | --- | --- |
| 1 | H | `habund` | 1.0 |
| 2 | He | `heabund` | 1.0 |
| 3 | Li | `liabund` | 0.0 |
| 4 | Be | `beabund` | 0.0 |
| 5 | B | `babund` | 0.0 |
| 6 | C | `cabund` | 1.0 |
| 7 | N | `nabund` | 1.0 |
| 8 | O | `oabund` | 1.0 |
| 9 | F | `fabund` | 1.0 |
| 10 | Ne | `neabund` | 1.0 |
| 11 | Na | `naabund` | 1.0 |
| 12 | Mg | `mgabund` | 1.0 |
| 13 | Al | `alabund` | 1.0 |
| 14 | Si | `siabund` | 1.0 |
| 15 | P | `pabund` | 1.0 |
| 16 | S | `sabund` | 1.0 |
| 17 | Cl | `clabund` | 1.0 |
| 18 | Ar | `arabund` | 1.0 |
| 19 | K | `kabund` | 1.0 |
| 20 | Ca | `caabund` | 1.0 |
| 21 | Sc | `scabund` | 1.0 |
| 22 | Ti | `tiabund` | 1.0 |
| 23 | V | `vabund` | 1.0 |
| 24 | Cr | `crabund` | 1.0 |
| 25 | Mn | `mnabund` | 1.0 |
| 26 | Fe | `feabund` | 1.0 |
| 27 | Co | `coabund` | 1.0 |
| 28 | Ni | `niabund` | 1.0 |
| 29 | Cu | `cuabund` | 1.0 |
| 30 | Zn | `znabund` | 1.0 |

Supported abundance tables (the native selector matches the first four letters, case-insensitively):

| Selector | Reference mixture |
|---|---|
| `xdef` | Historical XSTAR default |
| `angr` | Anders & Grevesse (1989) |
| `aspl` | Asplund et al. (2009) |
| `feld` | Feldman (1992) |
| `aneb` | Anders & Ebihara (1982) |
| `grsa` | Grevesse & Sauval (1998) |
| `wilm` | Wilms et al. (2000) |
| `lodd` | Lodders (2003) |
| `lpgp` or `lgpp` | Lodders, Palme & Gail (2009), lpgp source array |
| `lpgs` or `lgps` | Lodders, Palme & Gail (2009), lpgs source array |

Unknown selectors fall back to xdef with a warning; spell the intended choice explicitly. Some reference mixtures have intrinsic zeros, so a nonzero multiplier does not necessarily enable an element.

The following numerical values are the XSTAR 2.59g source arrays, verified against both the native and Python implementations and Tables 2–3 in XSTAR Manual §4.3.11. Zero entries are intentional, including those in `wilm`. The alias pairs `lpgp/lgpp` and `lpgs/lgps` select identical arrays. The selector names are retained exactly as implemented.

**Base number abundances, part 1 of 2**

| Z | Element | xdef | angr | aspl | feld | aneb |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | H | 1.00e+0 | 1.00e+0 | 1.00e+0 | 1.00e+0 | 1.00e+0 |
| 2 | He | 1.00e-1 | 9.77e-2 | 8.51e-2 | 9.77e-2 | 8.01e-2 |
| 3 | Li | 1.00e-10 | 1.45e-11 | 1.12e-11 | 1.26e-11 | 2.19e-9 |
| 4 | Be | 1.00e-10 | 1.41e-11 | 2.40e-11 | 2.51e-11 | 2.87e-11 |
| 5 | B | 1.00e-10 | 3.98e-10 | 5.01e-10 | 3.55e-10 | 8.82e-10 |
| 6 | C | 3.70e-4 | 3.63e-4 | 2.69e-4 | 3.98e-4 | 4.45e-4 |
| 7 | N | 1.10e-4 | 1.12e-4 | 6.76e-5 | 1.00e-4 | 9.12e-5 |
| 8 | O | 6.80e-4 | 8.51e-4 | 4.90e-4 | 8.51e-4 | 7.39e-4 |
| 9 | F | 3.98e-8 | 3.63e-8 | 3.63e-8 | 3.63e-8 | 3.10e-8 |
| 10 | Ne | 2.80e-5 | 1.23e-4 | 8.51e-5 | 1.29e-4 | 1.38e-4 |
| 11 | Na | 1.78e-6 | 2.14e-6 | 1.74e-6 | 2.14e-6 | 2.10e-6 |
| 12 | Mg | 3.50e-5 | 3.80e-5 | 3.98e-5 | 3.80e-5 | 3.95e-5 |
| 13 | Al | 2.45e-6 | 2.95e-6 | 2.82e-6 | 2.95e-6 | 3.12e-6 |
| 14 | Si | 3.50e-5 | 3.55e-5 | 3.24e-5 | 3.55e-5 | 3.68e-5 |
| 15 | P | 3.31e-7 | 2.82e-7 | 2.57e-7 | 2.82e-7 | 3.82e-7 |
| 16 | S | 1.60e-5 | 1.62e-5 | 1.32e-5 | 1.62e-5 | 1.89e-5 |
| 17 | Cl | 3.98e-7 | 3.16e-7 | 3.16e-7 | 3.16e-7 | 1.93e-7 |
| 18 | Ar | 4.50e-6 | 3.63e-6 | 2.51e-6 | 4.47e-6 | 3.82e-6 |
| 19 | K | 8.91e-8 | 1.32e-7 | 1.07e-7 | 1.32e-7 | 1.39e-7 |
| 20 | Ca | 2.10e-6 | 2.29e-6 | 2.19e-6 | 2.29e-6 | 2.25e-6 |
| 21 | Sc | 1.66e-9 | 1.26e-9 | 1.41e-9 | 1.48e-9 | 1.24e-9 |
| 22 | Ti | 1.35e-7 | 9.77e-8 | 8.91e-8 | 1.05e-7 | 8.82e-8 |
| 23 | V | 2.51e-8 | 1.00e-8 | 8.51e-9 | 1.00e-8 | 1.08e-8 |
| 24 | Cr | 7.08e-7 | 4.68e-7 | 4.37e-7 | 4.68e-7 | 4.93e-7 |
| 25 | Mn | 2.51e-7 | 2.45e-7 | 2.69e-7 | 2.45e-7 | 3.50e-7 |
| 26 | Fe | 2.50e-5 | 4.68e-5 | 3.16e-5 | 3.24e-5 | 3.31e-5 |
| 27 | Co | 1.26e-7 | 8.32e-8 | 9.77e-8 | 8.32e-8 | 8.27e-8 |
| 28 | Ni | 2.00e-6 | 1.78e-6 | 1.66e-6 | 1.78e-6 | 1.81e-6 |
| 29 | Cu | 3.16e-8 | 1.62e-8 | 1.55e-8 | 1.62e-8 | 1.89e-8 |
| 30 | Zn | 1.58e-8 | 3.98e-8 | 3.63e-8 | 3.98e-8 | 4.63e-8 |

**Base number abundances, part 2 of 2**

| Z | Element | grsa | wilm | lodd | lpgp | lpgs |
| --- | --- | --- | --- | --- | --- | --- |
| 1 | H | 1.00e+0 | 1.00e+0 | 1.00e+0 | 1.00e+0 | 1.00e+0 |
| 2 | He | 8.51e-2 | 9.77e-2 | 7.92e-2 | 8.41e-2 | 9.69e-2 |
| 3 | Li | 1.26e-11 | 0.00e+0 | 1.90e-9 | 1.26e-11 | 2.15e-9 |
| 4 | Be | 2.51e-11 | 0.00e+0 | 2.57e-11 | 2.40e-11 | 2.36e-11 |
| 5 | B | 3.55e-10 | 0.00e+0 | 6.03e-10 | 5.01e-10 | 7.26e-10 |
| 6 | C | 3.31e-4 | 2.40e-4 | 2.45e-4 | 2.45e-4 | 2.78e-4 |
| 7 | N | 8.32e-5 | 7.59e-5 | 6.76e-5 | 7.24e-5 | 8.19e-5 |
| 8 | O | 6.76e-4 | 4.90e-4 | 4.90e-4 | 5.37e-4 | 6.06e-4 |
| 9 | F | 3.63e-8 | 0.00e+0 | 2.88e-8 | 3.63e-8 | 3.10e-8 |
| 10 | Ne | 1.20e-4 | 8.71e-5 | 7.41e-5 | 1.12e-4 | 1.27e-4 |
| 11 | Na | 2.14e-6 | 1.45e-6 | 1.99e-6 | 2.00e-6 | 2.23e-6 |
| 12 | Mg | 3.80e-5 | 2.51e-5 | 3.55e-5 | 3.47e-5 | 3.98e-5 |
| 13 | Al | 2.95e-6 | 2.14e-6 | 2.88e-6 | 2.95e-6 | 3.27e-6 |
| 14 | Si | 3.55e-5 | 1.86e-5 | 3.47e-5 | 3.31e-5 | 3.86e-5 |
| 15 | P | 2.82e-7 | 2.63e-7 | 2.88e-7 | 2.88e-7 | 3.20e-7 |
| 16 | S | 2.14e-5 | 1.23e-5 | 1.55e-5 | 1.38e-5 | 1.63e-5 |
| 17 | Cl | 3.16e-7 | 1.32e-7 | 1.82e-7 | 3.16e-7 | 2.00e-7 |
| 18 | Ar | 2.51e-6 | 2.57e-6 | 3.55e-6 | 3.16e-6 | 3.58e-6 |
| 19 | K | 1.32e-7 | 0.00e+0 | 1.29e-7 | 1.32e-7 | 1.45e-7 |
| 20 | Ca | 2.29e-6 | 1.58e-6 | 2.19e-6 | 2.14e-6 | 2.33e-6 |
| 21 | Sc | 1.48e-9 | 0.00e+0 | 1.17e-9 | 1.26e-9 | 1.33e-9 |
| 22 | Ti | 1.05e-7 | 6.46e-8 | 8.32e-8 | 7.94e-8 | 9.54e-8 |
| 23 | V | 1.00e-8 | 0.00e+0 | 1.00e-8 | 1.00e-8 | 1.11e-8 |
| 24 | Cr | 4.68e-7 | 3.24e-7 | 4.47e-7 | 4.37e-7 | 5.06e-7 |
| 25 | Mn | 2.45e-7 | 2.19e-7 | 3.16e-7 | 2.34e-7 | 3.56e-7 |
| 26 | Fe | 3.16e-5 | 2.69e-5 | 2.95e-5 | 2.82e-5 | 3.27e-5 |
| 27 | Co | 8.32e-8 | 8.32e-8 | 8.13e-8 | 8.32e-8 | 9.07e-8 |
| 28 | Ni | 1.78e-6 | 1.12e-6 | 1.66e-6 | 1.70e-6 | 1.89e-6 |
| 29 | Cu | 1.62e-8 | 0.00e+0 | 1.82e-8 | 1.62e-8 | 2.09e-8 |
| 30 | Zn | 3.98e-8 | 0.00e+0 | 4.27e-8 | 4.17e-8 | 5.02e-8 |

## Numerical, diagnostic and output parameters

| Parameter | Type | Default | Allowed range | Physical meaning / use |
|---|---|---|---|---|
| `modelname` | string | `XSTAR Default` | — | Descriptive model label; not an output directory. |
| `nsteps` | integer | `3` | 1 to 1000 | Radial geometric step limiter; larger values resolve geometry more finely. |
| `niter` | integer | `0` | — | Thermal/charge iteration control: zero fixed state, negative charge only, positive thermal plus charge. |
| `lwrite` | integer | `0` | -1 to 1 | Spectral/detail FITS publication control (see below). |
| `lprint` | integer | `0` | -1 to 6 | STEP diagnostics and abundance FITS control (see below). |
| `lstep` | integer | `0` | — | Legacy integer control retained in the interface; not an independent radial step-size control. |
| `emult` | real | `0.5` | 1e-06 to 1e+06 | Maximum approximate optical-depth increment per eligible continuum bin. |
| `taumax` | real | `5.0` | 1 to 10000 | Exclude already highly opaque continuum bins from adaptive step restriction. |
| `xeemin` | real | `0.1` | 1e-06 to 0.5 | Low electron-fraction termination threshold. |
| `critf` | real | `1e-07` | 1e-24 to 0.1 | Relative ion-population threshold (fraction of parent element) for the active ion/level calculation. |
| `vturbi` | real | `1.0` | 0 to 30000 | Microturbulent velocity in km s$^{-1}$; affects line optical depth and line transfer. |
| `radexp` | real | `0.0` | -3 to 3; also below -99 | Radial hydrogen-density exponent; values strictly below -99 select density.dat. |
| `ncn2` | integer | `9999` | 999 to 999999 | Number of continuum-grid points; controls spectral sampling and cost. |
| `loopcontrol` | integer | `0` | 0 to 30000 | Grid/workflow index carried as legacy metadata. |
| `npass` | integer | `1` | 1 to 10000 | Number of alternating radial transfer passes; prefer odd values. |
| `mode` | string | `ql` | — | Legacy parameter-handling mode string; no interactive learning in native CLI. |

## Selecting the incident spectrum

The luminosity scale is always the energy integral over 1–1000 Ry (approximately 13.6 eV–13.6 keV), not the bolometric luminosity. The code normalizes the chosen spectral shape to `rlrad38`. Use the spectral family and `trad` consistently:

| Spectrum | Shape of energy luminosity per unit energy | Meaning of trad |
|---|---|---|
| `pow` | $L_E\propto E^{\alpha}$ | Energy index $\alpha$; photon index $\Gamma=1-\alpha$ |
| `bbody` | $L_E\propto E^3/[\exp(E/kT_s)-1]$ | Positive source temperature in $10^7$ K |
| `brems` | $L_E\propto \exp(-E/kT_s)$ | Positive source temperature in $10^7$ K |
| `bremss` | $L_E\propto \exp(-E/kT_s)$ | Positive $kT_s$ in keV |
| `file` | Interpolated supplied shape | Not used for shape |

Native aliases include `powerlaw`, `power-law`, `blackbody`, `black-body`, and `bremsstrahlung` (the latter uses keV). The input bremsstrahlung family is an exponential shape, not a complete plasma bremsstrahlung calculation with composition-dependent Gaunt factors. Gas `temperature` is distinct from source `trad`.

For a custom spectrum, create a plain-text file with the number of points on the first line and one energy/ordinate pair per subsequent line:

```text
7
1.0       1.0e1
13.6      7.35e-1
100.0     1.0e-1
1000.0    1.0e-2
13600.0   7.35e-4
100000.0  1.0e-4
1000000.0 1.0e-5
```

First column: photon energy in eV, positive and strictly increasing. Second column: arbitrary proportional spectral values in the chosen units. Specify `spectun=0` for energy per unit energy, `1` for photons per unit energy (the code multiplies by energy), or `2` for the base-10 logarithm of the energy ordinate. For the first two conventions use positive flux values to permit log interpolation. Supply at least two points and nonzero coverage of the ionizing normalization band; extend the table over energies relevant to heating and ionization. The code interpolates logarithmically and does not extrapolate the supplied spectrum beyond its energy coverage. Use an absolute file path to avoid ambiguity.

## Choosing geometry, density and temperature

For constant density (`lcpres=0, radexp=0`), specify the illuminated-face hydrogen density. For a radial gradient, select exponent $a=$ `radexp`, such that $n_{\rm H}(r)=n_0(r/r_0)^a$. Positive exponents increase density outwards. For $a<-1$, the column to infinite radius is finite; do not request a larger column than the profile can supply. Constant pressure (`lcpres=1`) instead updates the density with gas temperature; omit the density-law option unless its interaction has been independently qualified for the intended model. Choose positive pressure. The native density conversion is approximately $P/(kT)$; it should not be interpreted as a general dynamical gas-plus-radiation pressure equation.

Except with a tabulated density profile, the inner radius is derived, not independently prescribed. For lcpres=0, rlogxi is the logarithm of $\xi=L/(n_{\rm H}r^2)$ in erg cm s$^{-1}$. At the illuminated face,
$r_0=\sqrt{L/(n_{\rm H,0}\xi_0)}$.
For example, $L=10^{38}$ erg s$^{-1}$, $n_{\rm H,0}=10^{12}$ cm$^{-3}$, $\log\xi_0=2$ imply $r_0=10^{12}$ cm. A column of $10^{20}$ cm$^{-2}$ then corresponds to a constant-density thickness of $10^8$ cm.

For lcpres=1, rlogxi instead specifies the logarithm of the dimensionless pressure ionization parameter $\Xi=L/(4\pi r^2cP)$ and the initial radius is $r_0=\sqrt{L/(4\pi cP10^{\mathrm{rlogxi}})}$. Thus the same rlogxi value has a different meaning when switching pressure modes.

To specify a tabulated radial density profile, set `radexp=-100` and place a file named `density.dat` in the directory given by `--input-dir`. Supply radius in cm and hydrogen density in cm$^{-3}$, one pair per line, no header, with increasing positive radii and positive densities. For the example inner radius above:

```text
1.0000e12 1.000e12
1.0010e12 9.900e11
1.0100e12 9.000e11
1.1000e12 5.000e11
```

The first row overrides the radius and density derived from ordinary inputs; later rows prescribe the radial boundaries and densities. Choose the first row to yield the intended physical ionization parameter and provide coverage of the whole modeled region. File exhaustion can also end the model. The special sentinel is strictly below -99 (not -99 itself); other accepted exponents lie between -3 and +3.

For a thermal-equilibrium calculation set a positive `niter` (e.g. 99); the input temperature is a starting guess. A negative value, e.g. -99, fixes the gas temperature but iterates charge neutrality. Zero skips the thermal/charge iteration and holds the input temperature and source electron fraction (normally 1.0 for ordinary native input); it is NOT a thermal-equilibrium setting. Use the negative option for fixed-temperature ionization studies. Check convergence in the output, not simply process exit status.

## Radial and transfer convergence

The radial controller limits a step using the remaining hydrogen column, geometric scale $r/n_{\rm steps}$ and absorption optical-depth increment in illuminated continuum bins. `emult` decreases the permitted opacity increment when reduced; `taumax` controls which highly attenuated bins stop constraining it. `nsteps` is not the maximum number of zones. The actual number of zones depends on density, spectral opacity, ionization and termination conditions. The code can stop before the requested column at small electron fraction (`xeemin`); inspect the final column, temperature and electron fraction.

The source energy grid places approximately 98% of `ncn2` points logarithmically from 0.1 eV to 400 keV, and the remaining approximately 2% on a coarser logarithmic hard-energy extension to about 1 MeV. This follows the ported ener routine rather than the older 40-keV description.

Reduce `emult`, increase `nsteps`, and increase `ncn2` separately to test convergence of the quantities of interest. Lower `critf` when weak ions are important, and check their stability. Use `npass=1` for a first model; compare with 3 or 5 for significant diffuse radiation. Odd pass counts finish on an outward pass; the native executable warns for an even final inward pass. Higher values may increase runtime, memory and detail files considerably.

## Output switches

| Setting | Native effect |
|---|---|
| `lwrite=-1` | Spectral FITS retained; no separate line, RRC, or continuum FITS. |
| `lwrite=0` | Spectrum, lines, RRC, and continuum FITS. |
| `lwrite=1` | Same four products plus four detailed FITS files per pass. |
| `lprint=-1` | Abundance FITS omitted; STEP log retained. |
| `lprint=0` to `6` | Abundance FITS retained; 0 basic, 1 product sections, 2 additional line/rate diagnostics, 3 continuum diagnostics, 4–6 expanded atomic/level diagnostics. |
| `npass>1` | Four detailed products per pass even when lwrite is not positive. |

These are independent controls. For example, `lwrite=-1 lprint=-1 npass=1` still writes the spectrum and STEP log. `lprint` does not control the atomic physics. Consult the native output interpretation chapter for product details. Use a separate output directory for every model.

## Worked command-line models

The following examples assume the XSTAR atomic database and coheat data are installed and discoverable (or add `--data-dir /path/to/data`). They illustrate parameter choices, not a claim that these particular example runs have been numerically qualified.

A constant-density photoionized shell, with thermal and charge equilibrium:

```bash
xstar-cpp --output-dir run_pie \
  spectrum=pow trad=-1 rlrad38=1 \
  density=1e12 lcpres=0 column=1e20 rlogxi=2 \
  temperature=10 niter=99 cfrac=0 npass=1 \
  abundtbl=aspl vturbi=100 lwrite=0 lprint=0
```

A fixed-temperature ionization calculation at $10^6$ K:

```bash
xstar-cpp --output-dir run_fixed \
  spectrum=pow trad=-1 rlrad38=1 \
  density=1e12 column=1e20 rlogxi=0 \
  temperature=100 niter=-99 lcpres=0
```

Same first model with a custom incident spectrum (save the supplied example as `spct.dat`):

```bash
xstar-cpp --output-dir run_sed \
  spectrum=file spectrum_file="$PWD/spct.dat" spectun=0 \
  rlrad38=1 density=1e12 column=1e20 rlogxi=2 \
  niter=99 temperature=10
```

A constant-pressure model (initial temperature $10^5$ K, $P=0.03$ dyn cm$^{-2}$ and $\Xi_0=10$):

```bash
xstar-cpp --output-dir run_pressure \
  lcpres=1 pressure=0.03 temperature=10 niter=99 \
  spectrum=pow trad=-1 rlrad38=1e-6 \
  column=1e19 rlogxi=1
```

For each model, inspect `xout_step.log` and the abundance/spectral FITS files. Confirm the expected initial radius, boundary normalization, final column, thermal and charge solution, and the presence of all requested products. Repeat with tighter resolution and an appropriate number of passes before using the spectra quantitatively.
