# Atmel ATF1500 family Mapping Helpers

## Atmel::F1500::IMC — Interconnect Matrix Configuration Mapping

Device configuration helper (fuse reader):

    imc_read_jed ($cols, $rows, $path) → \%data

* `imc_read_jed` — Reads UIMs configuration. Returns a mapping from a LAB
  name to a mapping from the UIM output index to the active UIM column number
  for the given output.

Interconnect Matrix Configuration table helpers:

    imc_alloc ($cols, $rows)
    imc_load  ($cols, $rows, $path)
    imc_save  ($table, $path)
    
    imc_report ($table; $prefix, $suffix)
    
    imc_update     ($table, $other)

Function `imc_update` parses fitter report and updates UIM table. Function
`imc_revmap` parses fitter report and returns maping from matrix input source
name to selected multiplexer number.

All other helper methods are thin wrappers around the corresponding
CVS::Table methods. The `default` value is taken to be “-”. In all other
respects, they behave like the corresponding methods from the CVS::Table
module.

## Atmel::F1500::IMP — Interconnect Matrix Position Mapping

Device configuration helpers (fuse position readers):

    imp_read_jed ($path) → \%data

* `imp_read_jed` — Reads UIM position mapping. Returns a mapping from a LAB
  name to a mapping from mux number to the address in JEDEC file.

Interconnect Matrix Position Mapping table helpers:

    imp_alloc ($cols, $rows)
    imp_load  ($cols, $rows, $path)
    imp_save  ($table, $path)
    
    imp_report ($table; $prefix, $suffix)
    
    imp_update ($table, $jed)

This set of helper methods consists of thin wrappers around the corresponding
CVS::Table methods. The `default` value is taken to be “-”. The `imp_update`
updates UIP position mapping from data found in JED file. In all other
respects, they behave like the corresponding methods from the CVS::Table
module.

## Atmel::F1500::MCC — Macro Cell Configuration Mapping

Device configuration helpers (fuse and fuse position readers):

    mcc_read_jed ($path) → \%data
    mcc_read_conf ($cols, $rows, $path, $lab) → $conf

* `mcc_read_jed` — Reads MC configuration mapping. Returns a mapping from a
  LAB name to a mapping from switch pair nunber to the configuration
  bit-string in JEDEC file. At the moment, this function is used only by the
  `mcc_read_conf`.

* `mcc_read_conf` — Reads a single LAB configuration table (LAB fuses).

Macro Cell Configuration table helpers:

    mcc_alloc ($cols, $rows)
    mcc_load  ($cols, $rows, $path)
    mcc_save  ($table, $path)
    
    mcc_report ($table; $prefix, $suffix)
    
    mcc_update     ($table, $other)
    mcc_update_add ($table, $other)
    mcc_intersect  ($A, $B)

This set of helper methods consists of thin wrappers around the corresponding
CVS::Table methods. The `default` value is taken to be “-”, and the `name` is
taken to be “MC Config”. In all other respects, they behave like the
corresponding methods from the CVS::Table module.

## Atmel::F1500::MCP — Macro Cell Position Mapping

Device configuration helper (fuse position reader):

    mcp_read_jed ($path) → \%data

* `mcp_read_jed` — Reads MC position mapping. Returns a mapping from a LAB
  name to a mapping from switch pair name to the address in JEDEC file.

Macro Cell Position Mapping table helpers:

    mcp_alloc ($cols, $rows)
    mcp_load  ($cols, $rows, $path)
    mcp_save  ($table, $path)
    
    mcp_report ($table; $prefix, $suffix)
    
    mcp_update ($table, $jed)

This set of helper methods consists of thin wrappers around the corresponding
CVS::Table methods. The `default` value is taken to be “-”. The `mcp_update`
updates MC position mapping from data found in JED file. In all other
respects, they behave like the corresponding methods from the CVS::Table
module.

## Atmel::F1500::OEC — Global Output Enable Configuration Mapping

Device configuration helper (fuse reader):

    oec_read_jed ($cols, $path) → \%data

* `oec_read_jed` — Reads GOE configuration. Returns a mapping from GOE index
  to the active GOE column number for the given output.

Global Output Enable Mapping table helpers:

    oec_alloc ($cols, $rows)
    oec_load  ($cols, $rows, $path)
    oec_save  ($table, $path)
    
    oec_report ($table; $prefix, $suffix)
    
    oec_update ($table, $path, $jed)

This set of helper methods consists of thin wrappers around the corresponding
CVS::Table methods. The `default` value is taken to be “-”. The `oec_update`
parses fitter report and updates GOE table from data found in JED file. In
all other respects, they behave like the corresponding methods from the
CVS::Table module.

## Atmel::F1500::OEP — Global Output Enable Position Mapping

Device configuration helper (fuse position reader):

    oep_read_jed ($path) → \%data

* `oep_read_jed` — Reads GOE position mapping. Returns a mapping from a GOE
  index to the address in JEDEC file.

Global Output Enable Position Mapping single-row table helpers:

    oep_alloc ($cols)
    oep_load  ($cols, $path)
    oep_save  ($row, $path)
    
    oep_report ($row; $prefix, $suffix)
    
    oep_update ($row, $jed)

This set of helper methods consists of thin wrappers around the corresponding
CVS::Row methods. The `default` value is taken to be “-”. The `oep_update`
updates GOE position mapping from data found in JED file. In all other
respects, they behave like the corresponding methods from the CVS::Row
module.

## Atmel::F1500::PTC — Product Term Configuration Mapping

Device configuration helper (fuse reader):

    ptc_read_jed ($path) → \%data
    ptc_read_conf ($cols, $path, $mc, $pt) → \@row

* `ptc_read_jed` — Reads PTs configuration. Returns a mapping from a MC
  number to a mapping from PT number to the string of configuration bits read
  from the suplied JEDEC file.

* `ptc_read_conf` — Reads a single PT configuration table (PT fuses).

Product Term Configuration Mapping single-row table helpers:

    ptc_alloc ($cols)
    ptc_load  ($cols, $path)
    ptc_save  ($row, $path)
    
    ptc_report ($row; $prefix, $suffix)
    
    ptc_update ($row, $other)

This set of helper methods consists of thin wrappers around the corresponding
CVS::Row methods. The `default` value is taken to be “-”. The `ptc_update`
updates PT mapping from another PTC row (possibly incomplete). In all other
respects, they behave like the corresponding methods from the CVS::Row
module.

## Atmel::F1500::PTP — Product Term Position Mapping

Device configuration helper (fuse position reader):

    ptp_read_jed ($path) → \%data

* `ptp_read_jed` — Reads PT position mapping. Returns a mapping from a MC
  number to a mapping from PT number to the address in JEDEC file.

Product Term Position Mapping table helpers:

    ptp_alloc ($cols, $rows)
    ptp_load  ($cols, $rows, $path)
    ptp_save  ($table, $path)
    
    ptp_report ($table; $prefix, $suffix)
    
    ptp_update ($table, $jed)

This set of helper methods consists of thin wrappers around the corresponding
CVS::Table methods. The `default` value is taken to be “-”. The `ptp_update`
updates PT position mapping from data found in JED file. In all other
respects, they behave like the corresponding methods from the CVS::Table
module.

## Atmel::F1500::Tools — Source Compilation and Fitter Tools

Public interface:

    cupl    ($path)                 → bool
    fit     ($path; $device, @opts) → bool
    compile ($path; $device, @opts) → bool

* `cupl` — Compile CUPL source without expression optimisation, returns true
  on success.
* `fit` — Fit compiled CUPL source to specified device, returns true on
  success.
* `compile` — Compile CUPL source (w/o optimisation) if source exists and/or
  fit compiled CUPL source to specified device, returns true on success.

