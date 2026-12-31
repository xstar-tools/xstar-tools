# XSTAR Atomic Database

The XSTAR Atomic Database (ATDB) separates atomic structure and numerical rate data from the executable that calculates the plasma state. It contains data for ions of elements H through Zn. An ATDB record encodes either structural metadata or the payload for a physical process, such as a transition between levels or photoionization into a specified parent state. A data type selects the payload layout and calculation; a rate type selects the physical use of the result. This is the distinction explained in XSTAR Manual, Chapter 12, and Mendoza et al. (2021), §2 and Appendix A.

## Storage, identity and navigation

Source ASCII records contain the data type, rate type, continuation field, and counts of real, integer and character values, followed by the payload. The XSTAR utility `bintran` converts the ASCII database to binary FITS. The installed `atdb.fits` has a primary metadata HDU plus four packed-vector extensions rather than one table per process.

| HDU | Contents | Source array |
| --- | --- | --- |
| POINTERS | Ten integers per record | `nptrs` |
| REALS | Concatenated real payloads (single precision on disk) | `rdat1` |
| INTEGERS | Concatenated integer payloads | `idat1` |
| CHARS | Concatenated character payloads | `kdat1` |

The FITS `LENGTH` keywords describe logical vector sizes. Each packed pointer block has the following fields; payload positions are one-based in the source. The Python and native readers must preserve the logical record identity and translate offsets only when accessing zero-based storage.

| Field | Meaning |
| --- | --- |
| 1 | Raw database pointer / identifier |
| 2 | Data type (ltyp) |
| 3 | Rate type (lrtyp) |
| 4 | Continuation flag |
| 5 | Real payload count |
| 6 | Integer payload count |
| 7 | Character payload count |
| 8 | Start of real payload |
| 9 | Start of integer payload |
| 10 | Start of character payload |


For nuclear charge $Z$ and bound-electron count $N$ ($1 \leq N \leq Z$), the source ion index is

$$
\mathrm{ion}=Z(Z-1)/2+Z-N+1.
$$

It identifies the ion independently of its local level index; the bare nucleus is represented by the continuum/parent convention rather than by this bound-electron sequence. Source ASCII per-ion data use this index and the data type in their filenames. Element records (rate type 11) delimit groups of ion records (12); level records (13) and process records belong to the appropriate ion or element. The record-specific integer fields encode local endpoints, not universally interchangeable global indices. Level labels carry configuration and spectroscopic term information; label text alone is not a reliable join key.

`setptrs` builds the parent and traversal topology. The principal maps are:

| Map | Role |
| --- | --- |
| `npar`, `npnxt` | Parent and next record under the source rate/parent chain |
| `npfirst`, `npfi`, `npfe` | First record by rate type, ion or element |
| `npilev`, `nlevs` | Local level records and source level counts |
| `npilini`, `nplin` | Line record and publication indexing |
| `npcon`, `npconi`, `npconi2` | Bound-free record and continuum-emissivity mapping |


These relationships determine matrix endpoints, source traversal order and output identity. `atomic_database.py` provides the packed Python representation, while `xstar_atdb_runtime.cpp` builds the native topology. The external ATDB revision and selected records matter: a record type may exist in the dispatcher without appearing in a particular database.

## Rate-type catalog

Rate types represent physical roles rather than file layouts. The first group below follows the supplied Manual §12.1.1 and Mendoza et al. §2; older conventions (02 and 23) are retained for interpreting the archived implementation guide, not asserted as current database roles.

| Code | Physical role |
| --- | --- |
| 01 | Ground-state ionization |
| 02 | Legacy level ionization/recombination |
| 03 | Bound-bound electron collision |
| 04 | Bound-bound radiative transition |
| 05 | Level-resolved bound-free collision |
| 06 | Total recombination |
| 07 | Level-resolved bound-free radiative transition |
| 08 | Total recombination with enforced normalization |
| 09 | Two-photon decay |
| 11 | Element metadata |
| 12 | Ion metadata |
| 13 | Level metadata |
| 14 | Radiative superlevel to spectroscopic level |
| 15 | Total collisional ionization |
| 23 | Legacy collisional superlevel to spectroscopic level |
| 40 | Collisional superlevel to spectroscopic level |
| 41 | Nonradiative Auger transition |
| 42 | Inner-shell photoabsorption followed by autoionization |


## Data-type catalog

The table covers **every dispatch slot 1–102** in the project's source-correspondence registry (`ucalc.py`), plus type 103 reported in the archived implementation guide. The supplied XSTAR Manual §12.1.2 and Mendoza et al. Appendix A describe the modern subsets; other named formats are retained from the archived guide and source registry. Unassigned slots are shown explicitly rather than inventing processes. A rate exit in the reference classification describes a source metadata, reserved or bypass branch; it is not by itself a C++ support assessment.

### Native C++ support and production use (v0.6.91.5)

The last column is audited directly against the shipped C++ source (science revision `0.6.90.5.5`), not inferred from the manual, Python dispatcher, or a historical prototype. The production path in `xstar_standalone.cpp` calls `lower_atdb_in_memory` in `xstar_atdb_runtime.cpp`. That function builds source pointer chains and selects records from elements with positive physical abundance. Its `kActiveTypes` set admits **78 data-type codes**; the lowerer and native fixed-state evaluator divide these into the following categories:

- **Native typed:** 32 codes from `kLegacyActiveTypes` (including type 49). The lowerer maps them to the corresponding native opcode, whose case is present in `local_zone_engine.cpp`.
- **Native generic:** 41 rate-capable codes handled by native C++ opcode 200 (`SOURCE_UCALC_GENERIC`), with explicit data-type cases in both the lowerer and evaluator. These are not Python fallbacks.
- **Native alias:** types 52 and 91 use native opcodes 59 and 50, respectively, while retaining the original data-type identity.
- **Admitted; zero-rate:** types 26 and 32, plus type 6 (level metadata). All three are admitted and lowered, but the generic evaluator performs an explicit source-compatible zero-rate exit; they are not additional rate formulas.
- **Metadata (RT):** consumed through the structural rate-type (RT) chains rather than the native rate evaluator. Types 13 and 14 describe element and ion records (RT 11 and 12); types 6 and 83 describe levels (RT 13). The native `build_pointers` and `level_table` readers use the rate type and appropriate payload, not a separate data-type dispatch. Type 78 is historically described as Auger level metadata; the source has no type-78-specific handler, so only a structurally valid metadata record under RT 11–13 could be consumed through those generic readers.
- **Not admitted:** the code is absent from the native executable data-type set. An encountered nonmetadata record of that data type in a selected element is rejected as unsupported, not silently evaluated as zero. A metadata record under RT 11–13 is exempt from that rejection; this is not blanket support for arbitrary payloads. Type 103 is outside the admitted set and is retained for historical reference only.

There are therefore 75 rate-capable codes (32 typed + 41 generic + 2 aliases) and three admitted zero-rate codes, not 78 independently nonzero physical rate kernels. Type 49 also has a record-level source early-exit path (opcode 201) when the initial local endpoint is invalid or outside the permitted bound levels, or the real payload is empty. This is the accepted Mn/Type-49 science-refreeze behavior; valid type-49 records still use the typed kernel.

**Use is conditional.** A native rate-capable label means it can participate in the production calculation when an appropriate record exists in the external `atdb.fits` and passes the abundance, ion/level-selection, caller and source branch gates. It does not show that the installed database contains that type, that a particular model visits it, or that its rate is nonzero. This source audit does not claim a fresh runtime inventory: the external ATDB and a matched production run were not supplied for this documentation update.

| Type | Payload or process | Reference / source classification | xstar-cpp support / use |
| --- | --- | --- | --- |
| 01 | radiative recombination rate coefficient (Aldrovandi & Pequignot) | Manual / Atoms | Native typed |
| 02 | H0 charge-exchange recombination rate coefficient (Kingdon & Ferland) | Manual / Atoms | Native typed |
| 03 | autoionization rate (Hamilton, Sarazin & Chevalier; historical source type) | Historical / source | Native generic |
| 04 | bound-bound radiative line data (Mendoza; Raymond & Smith; historical source type) | Historical / source | Native generic |
| 05 | two-photon collisional transition data (historical source type) | Historical / source | Native generic |
| 06 | level data / level attributes | Manual / Atoms | Metadata + zero-rate |
| 07 | dielectronic recombination rate coefficient (Aldrovandi & Pequignot) | Manual / Atoms | Native typed |
| 08 | dielectronic recombination rate coefficient (Arnaud & Raymond; historical source type) | Historical / source | Native generic |
| 09 | H0 charge exchange (Kingdon & Ferland; includes the source He/H0 convention where applicable) | Historical / source | Native typed |
| 10 | H+ charge-transfer ionization (Kingdon & Ferland) | Historical / source | Native typed |
| 11 | two-photon radiative data (historical source type) | Historical / source | Native generic |
| 12 | photoionization of excited levels: hydrogenic (historical source type) | Historical / source | Native generic |
| 13 | element data / metadata | Historical / source; rate exit | Metadata (RT 11) |
| 14 | ion data; current manual: ionization potential and ion identity | Manual / Atoms; rate exit | Metadata (RT 12) |
| 15 | photoionization: Barfield, Koontz & Huebner | Historical / source | Native generic |
| 16 | collisional ionization: Arnaud & Raymond | Historical / source | Native generic |
| 17 | hydrogenic collisional excitation: Cota | Historical / source | Native generic |
| 18 | hydrogenic radiative recombination: Cota | Historical / source | Native generic |
| 19 | photoionization: HULLAC | Historical / source | Native generic |
| 20 | H+ charge-transfer ionization (Kingdon & Ferland total-rate form) | Historical / source | Native generic |
| 21 | H charge exchange: Dalgarno & Butler (literal current `ucalc.f90`; historical `kdesc` text is stale) | Historical / source | Native generic |
| 22 | dielectronic recombination rate coefficient: Storey | Manual / Atoms | Native generic |
| 23 | photoionization of excited levels: Clark | Historical / source | Native generic |
| 24 | Auxiliary Clark photoionization record | Historical / source; rate exit | Not admitted |
| 25 | collisional ionization: Raymond & Smith | Historical / source | Native generic |
| 26 | Historical Cota hydrogenic collisional ionization | Historical / source; rate exit | Admitted; zero-rate |
| 27 | hydrogenic photoionization | Historical / source | Native generic |
| 28 | bound-bound collisional line data: Mendoza; Raymond & Smith | Historical / source | Native generic |
| 29 | Reserved scaled-hydrogenic collisional-ionization label | Historical / source; rate exit | Not admitted |
| 30 | total hydrogenic radiative recombination (Gould & Thakur) | Manual / Atoms | Native typed |
| 31 | line data without explicit levels | Historical / source | Native generic |
| 32 | Historical Cota collisional ionization | Historical / source; rate exit | Admitted; zero-rate |
| 33 | bound-bound collisional line data: HULLAC | Historical / source | Native generic |
| 34 | bound-bound radiative line data: Mendoza; Raymond & Smith | Historical / source | Native generic |
| 35 | tabulated BKH photoionization | Historical / source | Native generic |
| 36 | hydrogenic excited-level photoionization without explicit level | Historical / source | Native generic |
| 37 | Badnell Fe 3p/q dielectronic-recombination data (historical source type) | Historical / source | Native generic |
| 38 | total radiative recombination coefficient: Badnell / AMDPP | Manual / Atoms | Native typed |
| 39 | total dielectronic recombination coefficient: Badnell / AMDPP | Manual / Atoms | Native typed |
| 40 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 41 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 42 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 43 | Historical total photoionization table | Historical / source; rate exit | Not admitted |
| 44 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 45 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 46 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 47 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 48 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 49 | partial inner-shell photoionization cross sections (OP format) | Manual / Atoms | Native typed; conditional exit |
| 50 | bound-bound line radiation rates (OP/CHIANTI-compatible format) | Manual / Atoms | Native typed |
| 51 | electron-impact effective collision strengths (OP/CHIANTI Burgess-Tully format) | Manual / Atoms | Native typed |
| 52 | Verner photoionization form; source alias of 59 (rate type 7) | Historical / source | Native alias to 59 |
| 53 | TOPbase/OP partial photoionization cross sections | Manual / Atoms | Native typed |
| 54 | Radiative probability computed using quantum-defect or hydrogenic theory | Manual / Atoms | Native typed |
| 55 | hydrogenic photoionization cross sections, Bautista format | Historical / source | Native generic |
| 56 | tabulated electron-impact effective collision strengths, Bautista format | Manual / Atoms | Native typed |
| 57 | effective ion charge used for collisional-ionization rates | Manual / Atoms | Native typed |
| 58 | Historical hydrogenic recombination/cascade form | Historical / source; rate exit | Not admitted |
| 59 | Verner partial photoionization cross sections | Manual / Atoms | Native typed |
| 60 | analytic H-like effective collision strengths (Callaway/Calloway form) | Manual / Atoms | Native typed |
| 61 | Historical Bautista collision form for non-hydrogenic ions | Historical / source; rate exit | Not admitted |
| 62 | analytic H-like effective collision strengths (Callaway/Calloway alias family) | Manual / Atoms | Native typed |
| 63 | collisional transition probability Cik computed by quantum-defect theory or hydrogenic approximation | Manual / Atoms | Native typed |
| 64 | hydrogenic photoionization cross sections, Bautista format | Historical / source | Native generic |
| 65 | effective ion charge used for collisional-ionization rates | Historical / source | Native generic |
| 66 | fits to fine-structure collision strengths for He-like ions | Manual / Atoms | Native typed |
| 67 | effective collision strengths for He-like ions (Keenan et al.) | Manual / Atoms | Native generic |
| 68 | He-like effective collision strengths (Zhang & Sampson) | Manual / Atoms | Native typed |
| 69 | He-like LS collision-strength fit (Kato & Nakazaki) | Manual / Atoms | Native typed |
| 70 | coefficients for recombination and photoionization cross sections of superlevels; recombination table stored in log form | Manual / Atoms | Native generic |
| 71 | radiative transition rates from superlevels to spectroscopic levels | Manual / Atoms | Native typed |
| 72 | autoionization rates for satellite levels | Manual / Atoms | Native typed |
| 73 | effective-collision-strength fit for satellite levels of He-like ions | Manual / Atoms | Native typed |
| 74 | delta-function photoionization contributions used to reproduce dielectronic recombination | Manual / Atoms | Native typed |
| 75 | autoionization data for Fe XXIV satellite levels | Manual / Atoms | Native generic |
| 76 | two-photon radiation/decay rate; `ucalc.f90` also constructs the normalized two-photon continuum side effect | Manual / Atoms | Native typed |
| 77 | collisional transition rates from superlevels to spectroscopic levels (partner of Type 71) | Manual / Atoms | Native typed |
| 78 | Auger level data / metadata (historical source type) | Historical / source; rate exit | No rate handler; see metadata note |
| 79 | fluorescence line data | Historical / source | Native generic |
| 80 | ground-state collisional-ionization rates for Fe and Ni | Historical / source; rate exit | Not admitted |
| 81 | Fe XIX collision strengths (Bhatia) | Manual / Atoms | Native generic |
| 82 | Fe UTA radiative decay rates | Manual / Atoms | Native generic |
| 83 | Fe UTA level data | Manual / Atoms; rate exit | Metadata (RT 13) |
| 84 | Binned Fe K-shell cross section with spectator-Auger structure | Historical / source; rate exit | Not admitted |
| 85 | Iron-K photoionization cross sections with spectator-Auger resonances summed | Manual / Atoms | Native generic |
| 86 | radiative and Auger widths of K-vacancy levels / Iron-K Auger data | Manual / Atoms | Native typed |
| 87 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 88 | damped-excess photoionization cross section leaving the parent ion in `superlevel_[K]` (inner-shell resonance-excitation opacity) | Manual / Atoms | Native typed |
| 89 | SAF bound-bound radiative line data; same Type-50 arithmetic | Historical / source | Native generic |
| 90 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 91 | APED line radiative data; source alias of 50 | Manual / Atoms | Native alias to 50 |
| 92 | APED collision strengths | Manual / Atoms | Native generic |
| 93 | Historical OP power-law photoionization form 1 | Historical / source; rate exit | Not admitted |
| 94 | Historical OP power-law photoionization form 2 | Historical / source; rate exit | Not admitted |
| 95 | collisional-ionization rates (Bryans et al.; total and level-to-level forms) | Manual / Atoms | Native typed |
| 96 | Fe XXIV satellite emission/autoionization data from Safranova | Historical / source | Native generic |
| 97 | inner-shell collisional-ionization rates (Palmeri 2016) | Historical / source | Native generic |
| 98 | CHIANTI 2016 electron-impact effective collision strengths | Manual / Atoms | Native generic |
| 99 | coefficients for recombination and photoionization cross sections of superlevels; linear recombination table; current source dispatch uses the Type-70/calt70 family | Manual / Atoms | Native typed |
| 100 | Reserved or undocumented dispatch slot | Unassigned; rate exit | Not admitted |
| 101 | SPEX tabulated electron-collision data, analogous to Type 56 | Historical / source | Native generic |
| 102 | SPEX analytic electron-collision data, analogous to Type 51 | Historical / source | Native generic |
| 103 | CHIANTI radiative rates (reported in the archived guide; not in supplied Chapter 12 or 1–102 source registry) | Archived only | Not supported (archived) |


### Checking the types present in a specific calculation

For a real-model inventory, the low-level diagnostic production interface supports `--emit-lowered-case`. With a native parameter envelope (for example, saved via the public frontend's `--parameters-out` option), use:

```bash
xstar_cpp run-production --parameters parameters.json \
  --output-dir run_atdb_audit --emit-lowered-case
awk -F, 'NR>1 {print $6}' \
  run_atdb_audit/standalone_diagnostics/lowered_program/records.csv \
  | sort -n | uniq -c
```

The sixth field of this CSV is the original data type; the fifth is the lowered opcode. The output counts **admitted records for the selected model**, not nonzero physical contributions. It excludes structural records not lowered into the rate program. The fixed-state diagnostic interface can additionally write `visited_records.csv` using `xstar_fixed_state_write_visited_report_v1`; these are traversal counts derived from the execution plan rather than evidence that every rate was nonzero. Per-record rate and matrix diagnostics at a matched local state are needed to distinguish actual nonzero contributions from source-zero or inactive records.

**C++ source references:** `xstar_atdb_runtime.cpp`: `kActiveTypes`, `kLegacyActiveTypes`, `build_pointers`, `level_table`, `lower_record`, `lower_atdb_in_memory`; `xstar_local_zone_engine.h`: `xstar_fixed_opcode_v1`; `local_zone_engine.cpp`: native opcode switch, generic data-type switch, execution-plan traversal counts and visited-report writer; `xstar_standalone.cpp`: production entry point and `write_program_diagnostics`. All reside in `src/xstar_tools/xstar/cpp/`.

## Representative record payloads and units

The following examples illustrate why record-specific decoding is required. Here $i$ and $k$ denote lower/initial and upper/final level indices as applicable, $g$ is statistical weight, and $A$ is a radiative or autoionization probability in s$^{-1}$. Temperatures and energies must be interpreted per format; the source commonly uses temperature in units of $10^4$ K internally, while some data tables store K or log K. One megabarn (Mb) is $10^{-18}$ cm$^2$ and one Rydberg is approximately 13.6 eV.

| Data/rate type (typical) | Selected payload features |
| --- | --- |
| 06/13 | Level energy (eV), statistical weight, effective quantum number and ionization limit; quantum/level/ion identifiers and configuration |
| 13/11; 14/12 | Element and ion identity; type 14 includes ionization potential (eV) |
| 49, 53/7 | Energy offsets (Ry) and partial cross sections (Mb); initial state and destination parent indices |
| 50/4 | Wavelength (Å), weighted oscillator strength, Einstein A (s−1); lower/upper level, Z, ion index |
| 51/3; 98/3 | Scaled collision strengths and energy separation (Ry); transition class and endpoints |
| 56/3 | Temperature grid (log K) and effective collision-strength samples |
| 59/7 | Verner threshold, fit energy scale and cross-section scale; shape parameters and parent identity |
| 70, 99/7 | Density and temperature grids, recombination coefficient surface and photoionization pairs; type 70 logarithmic, type 99 linear recombination convention |
| 71/14; 77/40 | Density/temperature-dependent effective radiative or collisional superlevel transitions and wavelength |
| 72; 86 | Autoionizing level energy and decay rates; K-vacancy radiative and Auger widths for 86 |
| 74/7 | Resonance energies and strengths used to reproduce dielectronic recombination |
| 76/9 | Two-photon decay probability and transition endpoints |
| 95/15 or 5 | Collisional-ionization threshold and scaled fit coefficients |


Do not infer an exact array layout from these abbreviated descriptions: consult the record decoder, applicable canonical branch and source data. For instance, the manual and paper differ in some indexing and unit annotations (including type 74); the qualified decoder and numerical source behavior control. The historical guide's type 103 annotation is not verified for the supplied baseline.

## From record to physical result

The execution chain is packed header and payload → parent/rate chain → local endpoint and radiation/escape context → `ucalc` (or native equivalent) → rates and heating/cooling quantities → matrix insertions and emissivity/opacity side effects. `ucalc` is not a table of universal constants: two records with the same data type can yield different outputs because of local $T$, $n_e$, radiation and optical depth or their rate-type usage. A forward/inverse pair can contribute two gains and two diagonal losses to the kinetic matrix. Comparing only a returned coefficient without its endpoints, sign, units, and live context is insufficient. See the source architecture and physical model for the full population and transfer sequence.

**References:** XSTAR Manual, Release 2.5x, Chapters 11–12 (supplied edition); Bautista & Kallman (2001), *ApJS* 134, 139; Mendoza et al. (2021), *Atoms* 9, 12, [doi:10.3390/atoms9010012](https://doi.org/10.3390/atoms9010012); archived *XSTAR atomic database, source architecture, physics, and implementation roadmap* (v0.3.200, §§3–6); current `atomic_database.py`, `ucalc.py`, and native ATDB runtime. The archived prototype implementation claims are not carried forward as current status.
