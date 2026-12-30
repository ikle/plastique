#
# Atmel ATF15xx Product Term Fuzzer Helpers
#
# Copyright (c) 2025-2026 Alexei A. Smekalkine <ikle@ikle.ru>
#
# SPDX-License-Identifier: BSD-2-Clause
#

package Atmel::F1500::PTF;

use strict;
use warnings;

require Exporter;

our @ISA = qw (Exporter);

our @EXPORT = qw (
	f1500_pt1_search
);

use List::Util qw(all);

use Atmel::F1500::Fuzzer;
use Atmel::F1500::IMC;
use Atmel::F1500::PTC;

sub f1500_muxmap ($) {
	my ($o) = @_;
	my $rmap = imc_revmap ($o->{path}, $o->{lab});
	my %map  = reverse %$rmap;

	return [ map { "M$_ = $map{$_};" } sort {$a <=> $b} keys %map ];
}

sub f1500_muxmap_stable ($) {
	my ($o) = @_;
	my $imap = $o->{defs};
	my $omap = f1500_muxmap ($o);

	return 0 unless scalar @$omap == scalar @$imap;
	return all { $omap->[$_] eq $imap->[$_] } 0 .. $#$omap;
}

sub f1500_pt1_sample ($$$) {
	my ($o, $pos, $neg) = @_;
	my $P = $o->{name} eq 'P' ? 'M' : '!M';

	$o->{test} = [
		'F{m}.d  = ' . join (' & ', map { "$P$_" } @$pos) . ';',
		'F{m}.ck = GCK1;',
		'F{n}.d  = ' . join (' & ', map { "$P$_" } @$neg) . ';',
		'F{n}.ck = GCK1;'
	];

	return undef unless f1500_build ($o);
	return undef unless f1500_muxmap_stable ($o);

	return [ ptc_read_conf ($o->{cols}, $o->{path}, $o->{mc}, 1) ];
}

sub f1500_ptc_prepare ($) {
	my ($o) = @_;

	$o->{cols}  = 96;
	$o->{rows}  = 1;
	$o->{count} = 40;
	$o->{order} = 6;

	die "E: Cannot build PTC core\n" unless f1500_build ($o);

	$o->{defs} = f1500_muxmap ($o);
}

sub f1500_pt1_search ($) {
	my ($o) = @_;

	f1500_ptc_prepare ($o);

	$o->{cb}   = \&f1500_pt1_sample;
	$o->{name} = 'P';

	my $P = make_bit_map ($o);

	ptc_report ($P->[0], "# PT P Configuration\n\n", "\n") if defined $P;

	$o->{name} = 'N';

	my $N = make_bit_map ($o);

	ptc_report ($N->[0], "# PT N Configuration\n\n", "\n") if defined $N;

	die "E: Cannot find P-term mapping\n" unless defined $P;
	die "E: Cannot find N-term mapping\n" unless defined $N;

	ptc_update ($P->[0], $N->[0]);
	ptc_report ($P->[0], "# PT Configuration\n\n", "\n");

	return $P->[0];
}

1;
