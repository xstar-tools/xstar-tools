# XSTAR Physics: physical model and interpretation

This chapter explains the physical assumptions, equations, units and interpretation of the native XSTAR calculation. It is based on the XSTAR Manual (Release 2.5x, 20 December 2025, Chapters 4, 5 and 11), Kallman & Bautista (2001), and the atomic and spectroscopic papers listed at the end. The port preserves the qualified XSTAR 2.59g science baseline; these continuous equations explain the model, while the native source defines the precise discrete rates, cutoffs, transfer factors and numerical ordering.

## Geometry, radiation field and ionization parameter

XSTAR models gas irradiated by a central source. In the one-dimensional spherical description, the gas occupies radial shells beginning at an illuminated radius $r_0$. The hydrogen density $n_{\rm H}$, electron density $n_e$, gas temperature $T$ and individual ionic and level populations describe the state of each shell. The incident spectral shape is prescribed, while the gas modifies the radiation by absorption and emission. Ionization and level populations are in steady statistical equilibrium, and thermal equilibrium can be solved locally. These are not hydrodynamic or time-dependent equations.

Let $L_E$ be energy luminosity per unit photon energy. The ionizing luminosity is defined by

$$
L=\int_{1\,\mathrm{Ry}}^{1000\,\mathrm{Ry}} L_E\,dE
  =10^{38}\,\mathrm{rlrad38}\;\mathrm{erg\,s^{-1}},
$$

where 1 Ry is approximately 13.6 eV. For a specified shape $s(E)$,

$$
L_E(E)=\frac{L s(E)}{\int_{1\,\mathrm{Ry}}^{1000\,\mathrm{Ry}} s(E')\,dE'}.
$$

The shape may extend outside this band; those photons can contribute to the rates and energy balance. An unattenuated directed central radiation field has energy flux $F_E=L_E/(4\pi r^2)$. For a general field, $J_E=(4\pi)^{-1}\int I_E\,d\Omega$ is the angle-averaged intensity; $4\pi J_E$ replaces the directed flux in rate integrals.

The conventional XSTAR ionization parameter is

$$
\xi=\frac{4\pi F}{n_{\rm H}}=\frac{L}{n_{\rm H}r^2},
\qquad [\xi]=\mathrm{erg\,cm\,s^{-1}}.
$$

Here $F$ is the unattenuated ionizing energy flux at the given distance; the local attenuated field is used for rates. This definition uses hydrogen density, not electron density. In constant-density mode (including analytic radial density laws), the parameter `rlogxi` sets $\log_{10}\xi_0$ and

$$
r_0=\left(\frac{L}{n_{\rm H,0}\,10^{\mathrm{rlogxi}}}\right)^{1/2}.
$$

A related dimensionless pressure ionization parameter is $\Xi=F/(cP)=L/(4\pi r^2 cP)$. With $P\simeq n_{\rm H}kT$, $\Xi\simeq\xi/(4\pi c kT)$. These are different definitions. In the native constant-pressure branch (`lcpres=1`), `rlogxi` instead sets $\log_{10}\Xi_0$, with

$$
r_0=\left(\frac{L}{4\pi cP\,10^{\mathrm{rlogxi}}}\right)^{1/2}.
$$

Do not reuse the same logarithmic value indiscriminately when switching density and pressure modes. A tabulated density profile overrides the ordinarily derived initial radius and density.

A power-law spectral index $\alpha$ refers to the energy spectrum $L_E\propto E^\alpha$. The photon spectrum is $L_E/E\propto E^{-\Gamma}$, with photon index $\Gamma=1-\alpha$. A blackbody has the Planck shape $L_E\propto E^3/(e^{E/kT_s}-1)$. Its source temperature $T_s$ is independent of the gas temperature. For a thermal exponential incident spectrum, $L_E\propto e^{-E/kT_s}$. See the input parameter reference for the exact native temperature units and table-file conventions.

## Density, column and composition

The radial hydrogen column and shell volume are

$$
N_{\rm H}(r)=\int_{r_0}^{r} n_{\rm H}(r')\,dr',
\qquad dV=4\pi r^2\,dr .
$$

The latter is the full spherical volume; escaping luminosities additionally depend on the directional transfer/covering prescription. For a constant-density gas, $\Delta r=N_{\rm H}/n_{\rm H}$. If `radexp` specifies a density law $n_{\rm H}(r)=n_0(r/r_0)^a$, then

$$
N_{\rm H}(r)=
\begin{cases}
n_0 r_0\dfrac{(r/r_0)^{a+1}-1}{a+1},&a\ne-1,\\
n_0r_0\ln(r/r_0),&a=-1.
\end{cases}
$$

For $a<-1$, the maximum available column is $n_0r_0/[-(a+1)]$. A tabulated density profile can instead prescribe $n_{\rm H}(r)$. In constant-pressure mode the native source estimates the hydrogen density by

$$
n_{\rm H}\simeq\frac{P}{kT},
$$

using its legacy numerical Boltzmann constant. The more general ideal gas pressure is $P_{\rm gas}=kT(n_e+\sum_Z n_Z)$, and radiation and magnetic pressures may be significant in real plasmas. The native pressure mode should not be confused with a general total-pressure or force-balance calculation.

For element $Z$, its number abundance relative to hydrogen is $A_Z$, and $n_Z=A_Z n_{\rm H}$. Let $f_{Z,q}=n_{Z,q}/n_Z$ be the fraction in charge state $q$:

$$
\sum_{q=0}^{Z}f_{Z,q}=1,
\qquad n_e=\sum_Z n_Z\sum_{q=0}^{Z}q f_{Z,q}.
$$

The latter is charge neutrality, with electron fraction $x_e=n_e/n_{\rm H}$. Abundance factors change elemental numbers, not just line intensities: they also change cooling, opacity and electron density. Changing abundances therefore generally requires recomputing equilibrium.

## Ionization equilibrium and rate processes

For bound state $i$ with threshold $\chi_i$ and photoionization cross section $\sigma_i(E)$, the photoionization rate per ion is

$$
\Gamma_i=\int_{\chi_i}^{\infty}
\frac{4\pi J_E}{E}\,\sigma_i(E)\,dE .
$$

For a directed incident field replace $4\pi J_E$ by $F_E$. With energy in erg, $J_E$ in intensity per erg and cross sections in cm$^2$, $\Gamma_i$ is in s$^{-1}$. If using an eV grid, convert the photon energy in the denominator to erg consistently.

In the simplest adjacent-charge approximation, the balance is

$$
n_q(\Gamma_q+n_e C_q)=n_{q+1}n_e\alpha_{q+1},
$$

where $C_q(T)$ is the collisional ionization coefficient and $\alpha_{q+1}(T,n_e)$ the total recombination coefficient, in cm$^3$ s$^{-1}$. Pure collisional ionization equilibrium is the limit of negligible irradiation and other noncollisional processes. A photoionized gas need not be at the temperature associated with its ionization stage in collisional equilibrium.

The full XSTAR calculation includes level-dependent rates and processes that cannot always be described by adjacent charges: inner-shell photoionization and Auger ejection, radiative recombination, dielectronic recombination, collisional ionization, three-body recombination and charge transfer where available in the database. For example, inner-shell absorption may create a vacancy that decays radiatively or through Auger electron emission. A competing radiative branch has fluorescence yield

$$
\omega=\frac{\sum_r A_r}{\sum_r A_r+\sum_a A_a},
$$

where the sums run over radiative and autoionizing decay channels. These channels change charge balance, heating and the fluorescent spectrum.

Radiative recombination is the inverse of photoionization. For Maxwellian electrons the Milne detailed-balance relation gives the characteristic differential recombination spectrum for capture into a state with edge $\chi$:

$$
\frac{d\alpha^{\rm RR}}{dE}\propto
E^2\sigma_{\rm PI}(E)
\exp[-(E-\chi)/(kT)],\quad E\ge\chi .
$$

The proportionality includes statistical weights and temperature-dependent normalization; use database cross sections and rates rather than treating this shape as an absolute coefficient. If $n_p$ is the density in the parent charge state, the angle-integrated recombination-continuum emissivity per unit energy is $\epsilon_E^{\rm RRC}=n_e n_p E\,d\alpha^{\rm RR}/dE$. Recombination edges can thus measure electron temperatures: a cool photoionized plasma produces relatively narrow RRC features. Dielectronic recombination proceeds by resonant capture with simultaneous excitation of the ion followed by radiative stabilization; the competition with autoionization and collisional processes makes it sensitive to temperature and, for some rates, density.

## Statistical equilibrium of atomic levels

The population of a bound level is set by influx from other levels and charge states and the reverse losses. If $R_{ij}$ is the total rate per particle from state $i$ to state $j$, the steady rate equations have the form

$$
0=\sum_{j\ne i} n_jR_{ji}
   -n_i\sum_{j\ne i}R_{ij}.
$$

The coupled equations are closed by conservation of the element's total population and charge neutrality. XSTAR uses level-resolved atomic records, and solves selected ion/level systems rather than assuming all populations are Boltzmann distributed. Avoid counting a representation of a continuum parent twice when interpreting the atomic records.

For electron-impact excitation from lower level $l$ to upper level $u$, with statistical weights $g_l,g_u$, separation $\Delta E$, and Maxwellian effective collision strength $\Upsilon(T)$, the usual coefficients are

$$
\begin{aligned}
q_{lu}&=\frac{8.629\times10^{-6}\,\Upsilon(T)}{g_l\sqrt T}
e^{-\Delta E/kT},\\
q_{ul}&=\frac{8.629\times10^{-6}\,\Upsilon(T)}{g_u\sqrt T}.
\end{aligned}
$$

Temperature is in K and coefficients are in cm$^3$ s$^{-1}$. The per-particle collisional rates are $n_e q$. Spontaneous decay contributes the Einstein coefficient $A_{ul}$ (s$^{-1}$); radiative excitation and stimulated emission depend on the radiation field. For a two-level ion with negligible pumping and trapping, $n_u(A_{ul}+n_e q_{ul})=n_l n_e q_{lu}$. Its critical density is approximately $A_{ul}/q_{ul}$. At low density the emission scales as $n_l n_e$; above the critical density collisional de-excitation competes with radiation. Real multilevel ions have multiple connected channels.

Local thermodynamic equilibrium (LTE) is a useful limiting check, not the assumed state. Boltzmann level ratios are $n_u/n_l=(g_u/g_l)\exp(-\Delta E/kT)$, and LTE ionization obeys the Saha relation

$$
\frac{n_{q+1}n_e}{n_q}=
\left(\frac{2\pi m_e kT}{h^2}\right)^{3/2}
\frac{2U_{q+1}(T)}{U_q(T)}e^{-\chi_q/kT},
$$

where $U_q$ is the internal partition function. At high density collisional coupling, three-body recombination and the treatment of high-lying levels become important. The XSTAR atomic database provides different record types and fits for these processes (Bautista & Kallman 2001; Mendoza et al. 2021). The numerical tables are not interchangeable with a single classical formula.

## Spectroscopic levels, superlevels and satellite lines

The full XSTAR ion model distinguishes resolved spectroscopic levels, aggregate superlevels and continuum-parent levels (Manual §11.4.3; Bautista & Kallman 2001). The first determine identifiable line transitions and recombination edges. Superlevels represent the net recombination and subsequent cascade through many high-lying levels that would be impractical to solve individually. For H-like and He-like ions the effective superlevel transitions can account for density- and temperature-dependent cascade feeding into the resolved states; types 70/99 give bound-free closure and types 71/77 give radiative/collisional feeding. Other ions may use simplified effective recombination routes. Autoionizing satellite states couple capture and autoionization to radiative stabilization, supplying dielectronic satellite emission. The continuum-parent row connects adjacent charge stages in the same population matrix; it is not a separate conserved species.

For a transition from upper state $u$ to lower state $l$ with energies in eV, $\lambda[\mathrm{\mathring A}]\simeq12398.4/(E_u-E_l)$; database wavelengths may instead be adopted from evaluated spectroscopic data. The intrinsic angle-integrated line power density is $n_u A_{ul}h\nu$ before transfer. An effective cascade or trapping coefficient is not necessarily a bare Einstein A value. At high density, inverse processes and collisional redistribution may bring the level distribution towards Boltzmann equilibrium.

### He-like triplet diagnostics

For He-like ions such as C V, O VII, Mg XI and Ca XIX, the resonance line $r$ originates in the singlet P state, the intercombination lines $i$ in the triplet P states and the forbidden line $f$ in the metastable triplet S state. All decay to the singlet ground state. The ratios

$$
R=f/i,\qquad G=(f+i)/r
$$

are sensitive to density, radiative pumping, excitation and recombination cascades. Increasing density or an appropriate UV pumping field can transfer population from the metastable state to the intercombination upper states and reduce $R$. Resonance scattering or line opacity, changes in ion fractions, and recombination versus collisional excitation can alter $G$. The ratios therefore are not unique density or temperature indicators without a radiation/transfer model. The archived He-like validation program illustrates these interactions; its prototype benchmark status is superseded by the accepted science qualification.

## Heating, cooling and thermal equilibrium

When `niter` is positive the solution couples ionization, energy balance and charge neutrality. In equilibrium the net local electron energy gain vanishes,

$$
\mathcal H(T,n_e,J_E,\{n_i\})-
\mathcal C(T,n_e,J_E,\{n_i\})=0 .
$$

Heating and cooling are rates per volume (erg cm$^{-3}$ s$^{-1}$). For direct single-electron photoionization with threshold $\chi_i$, the kinetic-energy heating contribution is

$$
\mathcal H_i^{\rm PI}=n_i\int_{\chi_i}^{\infty}
\frac{4\pi J_E}{E}\sigma_i(E)(E-\chi_i)\,dE .
$$

Energy partition for inner-shell and Auger processes requires the actual branching and electron-energy data. Photoexcitation followed by collisional de-excitation and free-free absorption can supply further heating. Electron-impact excitation, collisional ionization, recombination and free-free radiation contribute cooling. The code accounts for radiative escape and redistribution in its approximate transport; total photon energy and electron kinetic-energy bookkeeping are not identical.

An optically thin, nonrelativistic estimate of the frequency-integrated free-free cooling is

$$
\mathcal C_{\rm ff}\simeq 1.426\times10^{-27}
\bar g_{\rm ff} T^{1/2} n_e\sum_q q^2n_q .
$$

Here the densities are in cm$^{-3}$, $T$ in K and $\bar g_{\rm ff}$ is an appropriate averaged Gaunt factor. The spectral emissivity contains $T^{-1/2}e^{-E/kT}g_{\rm ff}(E,T)$; inverse bremsstrahlung is the corresponding absorption process. This approximate integral is useful for interpretation, not a replacement for the source continuum rates.

For nonrelativistic electrons and photon energies well below $m_ec^2$, an illustrative Thomson-limit Compton energy exchange is

$$
\mathcal H_C-\mathcal C_C=
\frac{n_e\sigma_T}{m_ec^2}
\int_0^\infty (E-4kT)\,4\pi J_E\,dE .
$$

The corresponding Compton temperature is

$$
kT_C=\frac{\int E J_E\,dE}{4\int J_E\,dE}.
$$

Hard photons heat gas below $T_C$; hotter electrons can cool through inverse Compton exchange. Native XSTAR uses its Compton heating/cooling data and source rate handling; the Thomson-limit equation alone does not specify its treatment at hard energies. Including energy exchange in thermal balance does not mean that the emergent spectrum is computed by a full frequency-redistributing scattering solver.

A thermal root may be nonunique or unstable. At fixed pressure and fixed external radiation field, a small temperature increase is locally restored if the derivative of net cooling with respect to temperature along the pressure constraint is positive at equilibrium. Examine roots reached from different initial temperatures when a heating/cooling curve is multivalued. A successful process exit is not proof that every shell is on the intended physical branch. A fixed-temperature run (`niter<0`) is useful for sampling heating/cooling and charge equilibrium without choosing a thermal root; `niter=0` also skips charge iteration.

## Opacity, emission and escaping radiation

The optical depth through gas is

$$
\tau_E=\int\kappa_E(r)\,dr,\qquad
\kappa_E=\sum_i n_i\sigma_i(E)+\kappa_E^{\rm lines}
+\kappa_E^{\rm ff}+\kappa_E^{\rm sc},
$$

where the absorption/removal coefficient $\kappa_E$ is in cm$^{-1}$. The direct transmitted luminosity in the absence of source terms is $L_E^{\rm tr}=L_E^{\rm inc} e^{-\tau_E}$. An emission coefficient $\epsilon_E$ denotes power emitted per volume per energy integrated over solid angle. For purely outward radial luminosity with a local source term an illustrative transport equation is

$$
\frac{dL_E}{dr}=-\kappa_E L_E+4\pi r^2\epsilon_E.
$$

The spherical XSTAR escape calculation distinguishes inward and outward components; this single-stream equation is not its full transfer prescription.

For a line of frequency $\nu_{ul}$, its intrinsic integrated emissivity is $\epsilon_{ul}=n_u A_{ul}h\nu_{ul}$. If $f_{lu}$ is the absorption oscillator strength, a normalized profile $\int\phi_\nu d\nu=1$ gives the bound-bound absorption coefficient

$$
\kappa_\nu^{lu}=\frac{\pi e^2}{m_ec}f_{lu}
\left(n_l-\frac{g_l}{g_u}n_u\right)\phi_\nu.
$$

The second term represents stimulated emission. Doppler broadening (thermal and microturbulent motion) controls line-center opacity; increasing `vturbi` generally lowers the line-center depth for the same column. The Gaussian velocity dispersion follows $\sigma_v=(kT/m_i+v_{\rm turb}^2)^{1/2}$ with ion mass $m_i$ and turbulent dispersion $v_{\rm turb}$; the corresponding frequency dispersion is $\sigma_\nu=\nu_0\sigma_v/c$. Natural broadening gives Lorentzian wings; the convolution with a Gaussian is a Voigt profile. Narrow-line transfer is treated separately from the finite continuum grid. In particular, do not infer a resolved physical line width simply from a single binned spectrum. The velocity control is microturbulence, not a prescribed bulk flow.

Radiative recombination continua, free-free emission, bound-bound lines, and two-photon emission where present in the atomic data shape the emitted spectrum. Photoionization edges depress the transmitted radiation. The Fe L-shell line complex is an example of diagnostic blends requiring level-resolved rates (Kallman et al. 1996); Fe K features require inner-shell vacancies, fluorescence, Auger yields and charge-dependent energies (Kallman et al. 2004). Their relative strengths depend on both ion balance and transfer, not just elemental abundance.

## Escape probabilities and covering fraction

XSTAR uses an approximate escape-probability approach for lines and continuum emission. Let $C$ be `cfrac`, and let $\tau_-$ and $\tau_+$ be inward and outward depths from an emitting location. The native line escape approximation in the local zone engine is conventionally expressed using a one-direction factor $p(\tau)$:

$$
p(\tau)=
\begin{cases}
\dfrac{1-e^{-2\tau}}{4\tau},&0<\tau<1,\\[4pt]
\dfrac{1}{2\tau\sqrt\pi
[1.2+0.5\sqrt{\ln\tau}/(1+\tau/10^5)]},&\tau\ge1,
\end{cases}
$$

with the optically thin limit $p(0)=1/2$ (the implementation uses a small-depth branch). The native directional weights have the form

$$
\begin{aligned}
p_-&=(1-C)p(\tau_-),\\
p_+&=(1-C)p(\tau_+)+2C p(\tau_-+\tau_+).
\end{aligned}
$$

For recombination-continuum escape, the native continuum factor uses $p_c(\tau)=\tfrac12\max(e^{-\tau},10^{-12})$ with corresponding directional weighting. This is a source-specific form, not the historical continuum escape fit printed in older documentation. Line trapping reduces effective radiative escape; continuum destruction and competing transitions can also affect the effective rates.

At $C=0$ both inward and outward directions can escape; at $C=1$ inward escape vanishes and the covering contribution is recycled in the outward prescription. The parameter affects the solution (including radiation pumping and opacity treatment) and is not simply an observer's independent partial-covering fraction. For an unresolved observation, an external geometrical model may combine unabsorbed, directly transmitted and reprocessed flux. For instance, for an independently specified line-of-sight covering fraction $f_{\rm obs}$, the direct component is proportional to $[(1-f_{\rm obs})+f_{\rm obs} e^{-\tau_E}]L_E^{\rm inc}$. Add an appropriate emitted component separately without double counting.

The line-escape treatment assumes complete redistribution within a local resonance region (Manual §11.1 and §11.5.1): a trapped photon may escape by being redistributed into less opaque line wings. After local escape, continuum absorption can still remove it on the way to the boundary. The two-stream approximation transports diffuse radiation radially inward and outward, not over a resolved angular field. The incident, inward and outward continuum contributions must therefore be interpreted with the model geometry rather than as independent observed spectra.

In the source covering prescription, radiative excitation is weighted by $1-C$; the Thomson contribution to continuum extinction is likewise approximately $kappa_T=(1-C)n_esigma_T$ (Manual §11.4.2 and §11.6.1). This recovers the classical unresolved spherical limit at $C=1$ and includes the scattering extinction term at $C=0$. It does not solve multiple electron scattering with a frequency redistribution kernel. In strong pumping models, an energy grid that undersamples narrow absorption features can change excitation rates even when the broadband luminosity is converged.

## Discretization, convergence and applicability

The source advances across the gas in radial zones, using a temperature/electron-fraction controller, active-ion selection, level/rate calculations, opacity and emissivity construction, and approximate transfer. In illuminated eligible continuum bins, the radial step is limited roughly by

$$
\Delta r\le\min\left(
\frac{N_{\rm H,target}-N_{\rm H,done}}{n_{\rm H}},
\frac{r}{n_{\rm steps}},
\min_{E\,\mathrm{eligible}}\frac{\mathrm{emult}}{\kappa_E}
\right).
$$

The native code imposes numerical floors and source-specific eligibility gates (including accumulated depth and non-negligible incident flux), so this expression is a physical interpretation, not exact pseudocode. The `taumax` cutoff prevents bins already highly opaque from forcing tiny steps; `xeemin` can stop the traversal in nearly neutral gas. `critf` limits the active ion population calculation. `ncn2` controls energy-grid resolution. The first outward pass has no precomputed far-side optical-depth profile. Subsequent passes alternate directions and improve the approximate diffuse field using the previous pass; prefer odd `npass` and check pass-to-pass stability.

The approximation is most useful for steady irradiated gas with continuum and line transfer within the assumptions of the one-dimensional model. As a diagnostic for scattering importance,

$$
\tau_T=\sigma_T N_e,
\qquad \sigma_T\simeq 6.6525\times10^{-25}\;\mathrm{cm^2},
$$

where $N_e=\int n_e\,dr$. For $N_e=4.5\times10^{23}$ cm$^{-2}$, $\tau_T\simeq0.30$. Large electron-scattering depths, severe line overlap, strong frequency redistribution, strongly neutral or molecular regions, dust, large-scale velocity gradients, non-Maxwellian electrons, hydrodynamics and time-dependent ionization require care or other physical models. The code is not a full multidimensional radiative-transfer calculation. A large allowed input range is not an accuracy guarantee.

For scientific use, compare the requested and accumulated column, thermal and charge convergence, dominant ion fractions, spectral normalization and optical depths. Independently tighten radial and spectral resolution, test the active-ion threshold, and increase the number of passes where diffuse radiation is important. Check stability of the particular lines, continua and absorption ratios used in analysis, not just total runtime or output file presence.

## Constants, units and references

| Quantity | Value |
|---|---|
| Boltzmann constant $k$ | $1.380649\times10^{-16}$ erg K$^{-1}$ |
| Planck constant $h$ | $6.62607015\times10^{-27}$ erg s |
| Speed of light $c$ | $2.99792458\times10^{10}$ cm s$^{-1}$ |
| Electron rest energy $m_ec^2$ | approximately 511 keV |
| Electron volt | $1.602176634\times10^{-12}$ erg |
| Rydberg | approximately 13.6057 eV |
| Energy-wavelength relation | $E[\mathrm{eV}]\lambda[\mathrm{angstrom}]\simeq12398.4$ |

The accepted production source may use rounded legacy constants for numerical reproducibility. Use the above for physical interpretation and unit conversion.

These sources motivate the physical model and data:

- XSTAR Team (2025), *XSTAR Manual*, Release 2.5x, 20 December 2025, Chapters 4 (inputs), 5 (outputs), and 11 (physical principles).
- Kallman, T. & Bautista, M. (2001), *Photoionization and High-Density Gas*, ApJS, 133, 221.
- Bautista, M. A. & Kallman, T. R. (2001), *The XSTAR Atomic Database*, ApJS, 134, 139.
- Kallman, T. R. et al. (1996), *Photoionization Equilibrium Modeling of Iron L Line Emission*, ApJ, 465, 994.
- Kallman, T. R. et al. (2004), *Photoionization Modeling and the K Lines of Iron*, ApJS, 155, 675.
- Mendoza, C. et al. (2021), *The XSTAR Atomic Database*, Atoms, 9, 12, DOI: 10.3390/atoms9010012.

For routine-level implementation mapping and the evidence hierarchy, see the following science chapters on rate-data semantics, XSTAR references and source correspondence.
