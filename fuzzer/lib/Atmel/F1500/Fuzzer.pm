#
# ATF1500 Family Fuzzer Helpers
#
# Copyright (c) 2025-2026 Alexei A. Smekalkine <ikle@ikle.ru>
#
# SPDX-License-Identifier: BSD-2-Clause
#

package Atmel::F1500::Fuzzer;

use strict;
use warnings;

require Exporter;

our @ISA = qw (Exporter);

our @EXPORT = qw (
	f1500_prepare
	f1500_compile
	f1500_build
	make_base
	make_bit_map
	pin_opt_sample
	make_test_sample
);

use File::Basename	qw (dirname);
use File::Copy		qw (copy);
use File::Path		qw (mkpath);

use Atmel::F1500::MCC;
use Atmel::F1500::Tools;
use MAP::Fuzzer;

#
# Set up config object defaults
#
sub f1500_prepare ($) {
	my ($o) = @_;

	$o->{path} = 'work/test' unless defined $o->{path};

	$o->{lab} = chr (ord ('A') + (($o->{mc} - 1) >> 4))
	if (not defined $o->{lab} and defined $o->{mc});
}

#
# Compile PLD source without optimization
#
# Depends: `path` and `dev` config fields MUST be set
#
sub f1500_compile ($) {
	my ($o) = @_;

	return compile ($o->{path}, $o->{dev}, '-strategy', 'Optimize', 'off');
}

#
# Substitue MC number in expressions
#
sub f1500_map_mc ($$) {
	my ($o, $list) = @_;
	my $m = $o->{mc} // 1;		# MC number, by default MC1
	my $n = (($m - 1) ^ 1) + 1;	# MC sibling number
	my %v = ( m => $m, n => $n );	# variables to substitute

	return map { s/\{([mn])\}/$v{$1}/gr } @$list;  # v5.14 for /r
}

#
# Get PLD Header
#
sub get_head ($) {
	my ($o) = @_;

	return "$0-base.pld" if -e "$0-base.pld";

	my $D = dirname ($0);

	return "$D/base.pld" if -e "$D/base.pld";

	die "E: Cannot find PLD header\n";
}

#
# Make PLD base, return opened file
#
sub make_base ($) {
	my ($o) = @_;
	my $head = get_head ($o);
	my $path = $o->{path};

	mkpath (dirname ($path));
	copy ($head, "$path.pld") or die "E: Cannot copy $head to $path.pld\n";

	open my $test, '>>', "$path.pld" or die "E: Cannot open $path.pld\n";

	if (defined $o->{props}) {
		print $test "\n";

		for my $prop (@{$o->{props}}) {
			print $test "Property Atmel {$prop};\n";
		}
	}

	if (defined $o->{pins}) {
		print $test "\n/* pin mapping */\n\n";

		print $test "$_\n" for @{$o->{pins}};
	}

	if (defined $o->{base}) {
		print $test "\n/* base expressions */\n\n";

		print $test "$_\n" for @{$o->{base}};
	}

	if (defined $o->{defs}) {
		print $test "\n/* test definitions */\n\n";

		print $test "$_\n" for @{$o->{defs}};
	}

	if (defined $o->{test}) {
		print $test "\n/* test expressions */\n\n";

		print $test "$_\n" for f1500_map_mc ($o, $o->{test});
	}

	return $test;
}

#
# Make PLD sample code and compile it
#
sub f1500_build ($) {
	my ($o) = @_;
	my $test = make_base ($o);

	return (close ($test) and f1500_compile ($o));
}

#
# Generate and compile pin option test
#
sub make_opt_sample ($$$) {
	my ($o, $pos, $neg) = @_;
	my $start = defined $o->{start} ? $o->{start} : 0;
	my $count = $o->{count};
	my $lab   = $o->{lab};
	my $path  = $o->{path};
	my $dev   = $o->{dev};
	my $opt   = $o->{opt};

	my $test  = make_base ($o);
	my $base  = (ord ($lab) - ord ('A')) * $count + 1;

	my @a = map { 'P' . ($base + $_) } grep { $_ >= $start } @{$pos};

	return compile ($path, $dev, '-strategy', $opt, '=', 'off') if scalar @a == 0;
	return compile ($path, $dev, '-strategy', $opt, '=', @a);
}

#
# Generate pin option sample
#
# my %conf = (
#	'path'	=> 'work/test',		# test files prefix
#	'dev'	=> 'P1502C44',		# target device for fitter
#	'opt'	=> 'output_fast',	# fitter option
#	'lab'	=> 'A',			# LAB name to test
#);
#
sub pin_opt_sample ($$$) {
	my ($o, $pos, $neg) = @_;
	my $path = $o->{path};
	my $cols = $o->{cols};
	my $rows = $o->{rows};
	my $lab  = $o->{lab};

	return undef unless make_opt_sample ($o, $pos, $neg);
	return mcc_read_conf ($cols, $rows, $path, $lab);
}

#
# Generate and compile test sample
#
sub make_test_sample ($$$) {
	my ($o, $pos, $neg) = @_;
	my $path = $o->{path};
	my $dev  = $o->{dev};
	my $cols = $o->{cols};
	my $rows = $o->{rows};
	my $lab  = $o->{lab};

	my $test = make_base ($o);

	my $li = ord ($lab) - ord ('A');
	my $ns = $li * 16 + 1;
	my $ms = ($li ^ 1) * 16 + 1;

	if (defined $o->{on}) {
		print $test "\n/* on expressions */\n\n";

		for my $i (@{$pos}) {
			my ($n, $m) = ($ns + $i, $ms + $i);

			for my $line (@{$o->{on}}) {
				my $s = $line;

				$s =~ s/\{n\}/$n/g;
				$s =~ s/\{m\}/$m/g;

				print $test "$s\n";
			}
		}
	}

	if (defined $o->{off}) {
		print $test "\n/* off expressions */\n\n";

		for my $i (@{$neg}) {
			my ($n, $m) = ($ns + $i, $ms + $i);

			for my $line (@{$o->{off}}) {
				my $s = $line;

				$s =~ s/\{n\}/$n/g;
				$s =~ s/\{m\}/$m/g;

				print $test "$s\n";
			}
		}
	}

	return undef unless f1500_compile ($o);
	return mcc_read_conf ($cols, $rows, $path, $lab);
}

1;
