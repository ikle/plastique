#
# Atmel ATF1502 helpers
#
# Copyright (c) 2025-2026 Alexei A. Smekalkine <ikle@ikle.ru>
#
# SPDX-License-Identifier: BSD-2-Clause
#

package Atmel::F1502;

use strict;
use warnings;

require Exporter;

our @ISA = qw (Exporter);

use Atmel::F1500::Fuzzer;
use Atmel::F1500::IMC;
use Atmel::F1500::IMP;
use Atmel::F1500::MCC;
use Atmel::F1500::MCP;
use Atmel::F1500::OEC;
use Atmel::F1500::OEP;
use Atmel::F1500::PTC;
use Atmel::F1500::PTP;
use Atmel::F1500::Tools;

our @EXPORT = qw (
	ptc_read_jed

	compile

	f1502_alloc
	f1502_load
	f1502_save
	f1502_report
	f1502_update

	f1502_prepare
	f1502_build

	f1502_mcc_search
);

sub f1502_alloc () {
	my %o;

	$o{'imp'} = imp_alloc (2, 40);
	$o{'mcp'} = mcp_alloc (12, 2);
	$o{'oep'} = oep_alloc (6);
	$o{'ptp'} = ptp_alloc (5, 32);

	$o{'imc'} = imc_alloc (5, 40);
	$o{'mcc'} = mcc_alloc (12, 32);
	$o{'oec'} = oec_alloc (5, 6);
	$o{'ptc'} = ptc_alloc (96);

	return \%o;
}

sub f1502_load ($) {
	my ($db) = @_;
	my %o;

	$o{'imp'} = imp_load (2, 40, "$db/atmel/f1502/imp");
	$o{'mcp'} = mcp_load (12, 2, "$db/atmel/f1502/mcp");
	$o{'oep'} = oep_load (6,     "$db/atmel/f1502/oep");
	$o{'ptp'} = ptp_load (5, 32, "$db/atmel/f1502/ptp");

	$o{'imc'} = imc_load (5, 40, "$db/atmel/f1502/imc");
	$o{'mcc'} = mcc_load (12, 32,"$db/atmel/f1502/mcc");
	$o{'oec'} = oec_load (5, 6,  "$db/atmel/f1502/oec");
	$o{'ptc'} = ptc_load (96,    "$db/atmel/f1502/ptc");

	return \%o;
}

sub f1502_save ($$) {
	my ($o, $db) = @_;

	imp_save ($o->{'imp'}, "$db/atmel/f1502/imp");
	mcp_save ($o->{'mcp'}, "$db/atmel/f1502/mcp");
	oep_save ($o->{'oep'}, "$db/atmel/f1502/oep");
	ptp_save ($o->{'ptp'}, "$db/atmel/f1502/ptp");

	imc_save ($o->{'imc'}, "$db/atmel/f1502/imc");
	mcc_save ($o->{'mcc'}, "$db/atmel/f1502/mcc");
	oec_save ($o->{'oec'}, "$db/atmel/f1502/oec");
	ptc_save ($o->{'ptc'}, "$db/atmel/f1502/ptc");
}

sub f1502_report ($) {
	my ($o) = @_;

	imp_report ($o->{'imp'}, "# UIM Position Mapping\n\n", "\n");
	mcp_report ($o->{'mcp'}, "# MC Position Mapping\n\n", "\n");
	oep_report ($o->{'oep'}, "# GOE Position Mapping\n\n", "\n");
	ptp_report ($o->{'ptp'}, "# PT Position Mapping\n\n", "\n");

	imc_report ($o->{'imc'}, "# UIM Mapping\n\n", "\n");
	mcc_report ($o->{'mcc'}, "# MC Configuration\n\n", "\n");
	oec_report ($o->{'oec'}, "# GOE Mapping\n\n", "\n");
	ptc_report ($o->{'ptc'}, "# PT Configuration\n\n", "\n");
}

sub f1502_update ($$) {
	my ($o, $path) = @_;

	imp_update ($o->{'imp'},        imp_read_jed (       $path));
	mcp_update ($o->{'mcp'},        mcp_read_jed (       $path));
	oep_update ($o->{'oep'},        oep_read_jed (       $path));
	ptp_update ($o->{'ptp'},        ptp_read_jed (       $path));

	imc_update ($o->{'imc'}, $path, imc_read_jed (5, 40, $path));
}

my @C44 = (
	'Property Atmel {JTAG off};',
	"Pin [44, 43, 1, 2] = [OE1, GCK1, GCLR, GCK2];\t/* Input-only pins\t*/",
	"Pin [4..9,   11..14, 16..21] = [P1..P16];\t/* MC1..MC16  I/O pins\t*/",
	"Pin [41..36, 34..31, 29..24] = [P17..P32];\t/* MC17..MC32 I/O pins\t*/",
);

my @C44_clk = (
	'Property Atmel {JTAG off};',
	"Pin [44, 43, 1, 2] = [OE1, GCK1, GCLR, GCK2];\t/* Input-only pins\t*/",
	"Pin [4..9,   11..14, 16..21] = [P1..P16];\t/* MC1..MC16  I/O pins\t*/",
	"Pin [41..36, 34..31, 29..24] = [GCK3,P18..P32];\t/* MC17..MC32 I/O pins\t*/",
);

my @C44_fb = (
	'Property Atmel {JTAG off};',
	"Pin [44, 43, 1, 2] = [OE1, GCK1, GCLR, GCK2];\t/* Input-only pins\t*/",
	"Pin [4..9,   11..14, 16..21] = [P1..P16];\t/* MC1..MC16  I/O pins\t*/",
	"Pin [41..36, 34..31, 29..24] = [P17..P32];\t/* MC17..MC32 I/O pins\t*/",
	"Pinnode [601..632] = [F1..F32];\t\t\t/* MC1..MC32 Feedbacks\t*/",
);

sub f1502_pins_expand ($) {
	my ($c) = @_;

	return unless defined $c->{pins} and ref ($c->{pins}) eq '';

	$c->{pins} = \@C44	if $c->{pins} eq 'C44';
	$c->{pins} = \@C44_clk	if $c->{pins} eq 'C44-clock';
	$c->{pins} = \@C44_fb	if $c->{pins} eq 'C44-fb';
}

sub f1502_prepare ($) {
	my ($o) = @_;

	f1500_prepare ($o);

	$o->{dev}  = 'P1502C44'  unless defined $o->{dev};
	$o->{pins} = 'C44-fb'    unless defined $o->{pins};

	f1502_pins_expand ($o);
}

sub f1502_build ($) {
	my ($o) = @_;

	f1502_prepare ($o);

	my $test = make_base ($o);

	return (close ($test) and f1500_compile ($o));
}

sub make_mcc_sample ($$$) {
	my ($o, $pos, $neg) = @_;
	my $mcc = make_test_sample ($o, $pos, $neg);

	return undef unless defined $mcc;

	f1502_update ($o->{conf}, $o->{path});
	return $mcc;
}

sub f1502_mcc_search ($$) {
	my ($o, $c) = @_;

	$c->{cb}    = \&make_mcc_sample unless defined $c->{cb};
	$c->{cols}  = 12;
	$c->{rows}  = 32;
	$c->{count} = 16 unless defined $c->{count};
	$c->{order} = 5  unless defined $c->{order};

	$c->{path}  = 'work/test'   unless defined $c->{path};
	$c->{dev}   = 'P1502C44'    unless defined $c->{dev};
	$c->{conf}  = $o;

	f1502_pins_expand ($c);

	my $mcc = make_bit_map ($c);

	mcc_report ($mcc, "# MC Configuration\n\n", "\n") if defined $mcc;
	return $mcc;
}

1;
