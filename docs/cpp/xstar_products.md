# Interpreting native XSTAR results

A completed `xstar-cpp` model produces the conventional XSTAR FITS and STEP products, with native publication controlled by `lwrite`, `lprint` and `npass`. They describe different parts of the same calculation; they are not interchangeable. This guide follows Chapter 5 of the XSTAR Manual and the native FITS writer.

## Product inventory

| Product | Contents |
|---|---|
| `xout_step.log` | Parameters, accepted radial steps, state/diagnostic summaries and completion information. |
| `xout_abund1.fits` | Radial physical state, ionic fractions and associated heating/cooling and column diagnostics. |
| `xout_spect1.fits` | Incident, directly transmitted and inward/outward emitted specific luminosities (including binned lines). |
| `xout_cont1.fits` | Same spectral coordinates and directional columns, excluding binned bound-bound lines from emitted components. |
| `xout_lines1.fits` | Selected strong lines, identities, wavelengths, inward/outward emitted integrated luminosities and optical depths. |
| `xout_rrc1.fits` | Selected radiative recombination continua, identities, threshold energies, directional integrated luminosities and depths. |
| `xoNN_detail.fits` | Zone-resolved atomic level populations and LTE comparison information. |
| `xoNN_detal2.fits` | Zone-resolved lines, emissivities, opacities and directional depths. |
| `xoNN_detal3.fits` | Zone-resolved rates and atomic diagnostics. |
| `xoNN_detal4.fits` | Zone-resolved continuum emissivity, opacity and transfer diagnostics. |

Here NN denotes the pass number (01 for the first pass). Detailed products can be very large and may contain one extension per radial zone. Use them only as needed. The regular spectrum is retained even for `lwrite=-1`; the other three spectral products require `lwrite>=0`. The abundance FITS requires `lprint>=0`. Detail products are requested with `lwrite=1` or automatically for multiple passes. The STEP log remains available irrespective of these options.

## Reading the radial solution

The STEP log is the first check for a calculation: verify the input parameters, the run/pass sequence, radius and accepted radial steps, accumulated hydrogen column, electron fraction, gas temperature and thermal diagnostics. If the radial traversal ends on the low-electron-fraction criterion, the requested column may not have been attained. Inspect final state rather than inferring success from the presence of FITS files alone.

The abundance FITS contains a PARAMETERS table and radial diagnostics, including:

| Column | Interpretation |
|---|---|
| radius, delta_r | Radius and radial step width in cm. |
| ion_parameter | Local ionization-parameter diagnostic; attenuation changes the local state. |
| x_e | Electron fraction relative to hydrogen. |
| n_p | Hydrogen density in cm$^{-3}$ (legacy column name). |
| pressure | Pressure diagnostic in dyn cm$^{-2}$. |
| temperature | Temperature diagnostic; use the FITS unit (legacy XSTAR uses $10^4$ K). |
| frac_heat_error | Fractional heating/cooling imbalance diagnostic. |

Additional ionic and thermal information depends on the published tables. Ion fractions are dimensionless: for a given element and physically distinct charge state, $N_{Z,q}=\int A_Z n_{\rm H} f_{Z,q}\,dr$. Do not simply average fractions over zones of unequal thickness or density. In a thin, uniform shell this reduces to $N_{Z,q}\simeq A_Z f_{Z,q}N_{\rm H}$. Heating/cooling diagnostics are especially useful for distinguishing a fixed-temperature run from a thermally equilibrated one. Use actual header units and distinguish local volume rates from integrated luminosities.

## Reading spectra, lines and recombination continua

Both spectral tables have columns energy, incident, transmitted, emit_inward and emit_outward. Energy is in eV, and the specific luminosities are in the legacy XSTAR numerical units of $10^{38}$ erg s$^{-1}$ erg$^{-1}$ (the FITS TUNIT may simply say erg/s/erg). The direct transmission includes attenuation but is not the total observed spectrum. The emitted columns describe reprocessing in the two directions. The appropriate direction and geometrical weighting depend on the observing configuration and covering fraction.

Let $S(E)$ denote one of the published numerical spectral columns. Conversion to luminosity per eV is

$$
L_{E,\mathrm{eV}}=10^{38}(1.602176634\times10^{-12})S(E)
\quad [\mathrm{erg\,s^{-1}\,eV^{-1}}].
$$

Integrating this quantity over energy in eV yields erg s$^{-1}$. For the incident column, the integral over the 1–1000 Ry normalization band should approximate $10^{38}$ times `rlrad38` (finite-grid quadrature and boundary conventions matter). For the directly transmitted spectrum, $S_{\rm tr}/S_{\rm inc}$ is the attenuation factor where the incident value is nonzero.

Line wavelengths are in angstroms; RRC threshold energies are in eV. Their emitted luminosities are integrated feature luminosities in units of $10^{38}$ erg s$^{-1}$, not specific luminosities. The line/RRC catalog is a selected set of features rather than a complete local atomic database. Optical depths are dimensionless. Do not add selected line luminosities again to the full spectral table, which already includes binned lines. Use the continuum table plus a separately constructed line spectrum only if deliberately replacing the binned line representation. To synthesize an instrument spectrum, apply an appropriate response and physical broadening model; the tabulated energy grid does not itself define the instrument resolution.

At distance $D$ (cm), an isotropic luminosity has flux $F=L/(4\pi D^2)$. Apply this conversion to the physically appropriate combinations of direct and emitted luminosity, accounting for viewing geometry. No distance is implicit in the luminosity columns.

## Example FITS inspection

With Astropy and NumPy installed, inspect the extensions and verify the incident normalization. The code uses the standard numerical XSTAR scale described above and integrates with a trapezoidal rule on the selected native points (not the exact source normalization quadrature).

```python
from astropy.io import fits
import numpy as np

with fits.open("run_pie/xout_abund1.fits") as hdul:
    hdul.info()
    print(hdul[2].columns)

with fits.open("run_pie/xout_spect1.fits") as hdul:
    spec = hdul["XSTAR_SPECTRA"].data
    E = np.asarray(spec["energy"], dtype=float)
    L = np.asarray(spec["incident"], dtype=float) * 1e38 * 1.602176634e-12
    band = (E >= 13.6) & (E <= 13600)
    eb, lb = E[band], L[band]
    integral = np.sum(0.5 * (lb[1:] + lb[:-1]) * np.diff(eb))
    print("Approximate ionizing luminosity [erg/s]:", integral)
```

For the example with `rlrad38=1`, compare the printed value with $10^{38}$ erg s$^{-1}$. Use the header, column names, and model parameters to verify units and avoid applying an extra $10^{38}$ scale to values already converted in a downstream tool.

## Checklist before scientific analysis

- Confirm the intended atomic-data files and accepted science revision; preserve the parameter envelope and provenance.
- Verify the resolved physical units, illumination shape, initial radius and column.
- Inspect temperature/electron-fraction and ionic profiles and the extent actually traversed.
- For equilibrium runs, inspect thermal and charge convergence; for fixed-temperature models, do not demand zero net heating.
- Test finer radial and energy resolution, active-ion thresholds and diffuse passes independently.
- Compare the actual line features and spectral bands relevant to the analysis, including attenuation and emission separately.
- Keep the original luminosity units and the conversion to the observed geometry explicit.
