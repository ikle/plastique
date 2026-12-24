#
# Module to work with Atmel ATF1500 family UIMs
#
# Copyright (c) 2025-2026 Alexei A. Smekalkine <ikle@ikle.ru>
#
# SPDX-License-Identifier: BSD-2-Clause
#

package Atmel::F1500::IMC;

use strict;
use warnings;

require Exporter;

our @ISA = qw (Exporter);

our @EXPORT = qw (
	imc_read_jed
	imc_alloc
	imc_load
	imc_save
	imc_report
	imc_update
	imc_revmap
);

use CVS::Table;

#
# Returns map from jed config for single mux to column number
#
# We assume that the value in JED consists of `cols' bits, the active
# column is marked with zero, all others with one.
#
# Note, this is a private function used by imc_read_jed.
#
sub imc_make_umap ($) {
	my ($cols) = @_;
	my %umap;

	for (my $i = 0; $i < $cols; ++$i) {
		my $key = '';

		for (my $j = 0; $j < $cols; ++$j) {
			$key .= $j == $i ? '0' : '1';
		}

		$umap{$key} = $i;	# print "$key => $i\n";
	}

	return %umap;
}

#
# Reads UIMs configuration
#
# Returns a mapping from a LAB name to a mapping from the UIM output index
# to the active UIM column number for the given output.
#
sub imc_read_jed ($$$) {
	my ($cols, $rows, $path) = @_;
	my %umap = imc_make_umap ($cols);
	my %data;

	open my $jed, '<', "$path.jed" or die "E: Cannot open $path.jed\n";

	for my $line (<$jed>) {
		if ($line =~ /L\d+\s([01]{5})\s*\*\s*NOTE Mux-(\d+) of block ([A-Z])/) {
			my ($map, $mux, $lab) = ($1, $2, $3);

			die "E: Mux $mux not in table\n" if $mux >= $rows;

			$data{$lab}{$mux} = $umap{$map} if defined $umap{$map};
		}
	}

	return \%data;
}

#
# Creates a table of `cols' columns and `rows' rows filled with the default
# value (hyphen -- unknown connection).
#
sub imc_alloc ($$) {
	my ($cols, $rows) = @_;

	return table_alloc ($cols, $rows, '-');
}

#
# Loads UIM table from the specified CSV file. If the file cannot be
# opened, returns an empty table.
#
sub imc_load ($$$) {
	my ($cols, $rows, $path) = @_;

	return table_load ($cols, $rows, $path, '-');
}

#
# Saves the UIM table to the specified file.
#
sub imc_save ($$) {
	my ($table, $path) = @_;

	return table_save ($table, $path);
}

#
# Generates and prints a report of the known UIM configuration and its
# coverage.
#
sub imc_report ($;$$) {
	my ($table, $prefix, $suffix) = @_;

	return table_report ($table, '-', $prefix, $suffix);
}

#
# Parses fitter report and updates UIM table
#
sub imc_update ($$$) {
	my ($table, $path, $jed) = @_;
	my $lab;

	open my $fit, '<', "$path.fit" or die "E: Cannot open $path.fit\n";

	for my $line (<$fit>) {
		if ($line =~ /: MUX (\d+)\s+Ref\s+\(([^)]+)/) {
			my ($mux, $name, $i) = ($1, $2, undef);

			$name = "F$1" if $name =~ /^[A-Z](\d+)fb$/;
			$name = "P$1" if $name =~ /^[A-Z](\d+)p$/;

			die "E: Mux $mux without LAB\n" unless defined $lab;

			$i = $jed->{$lab}{$mux};

			die "E: Mux $mux without column\n" unless defined $i;

			my $old = $table->[$mux][$i];

			die "E: Mapping conflict for mux $mux at $i column\n"
			unless ($old eq '-' or $old eq $name);

			$table->[$mux][$i] = $name;
		}
		elsif ($line =~ /^Multiplexer assignment for block ([A-Z])/) {
			$lab = $1;
		}
	}
}

sub imc_revmap ($$) {
	my ($path, $lab) = @_;
	my $cur;
	my %map;

	open my $fit, '<', "$path.fit" or die "E: Cannot open $path.fit\n";

	for my $line (<$fit>) {
		if ($line =~ /: MUX (\d+)\s+Ref\s+\(([^)]+)/) {
			my ($mux, $name) = ($1, $2);

			$name = "F$1" if $name =~ /^[A-Z](\d+)fb$/;
			$name = "P$1" if $name =~ /^[A-Z](\d+)p$/;

			$map{$name} = $mux if $cur eq $lab;
		}
		elsif ($line =~ /^Multiplexer assignment for block ([A-Z])/) {
			$cur = $1;
		}
	}

	return \%map;
}

1;
