#!/usr/bin/env raku

use v6.d;

$*OUT.out-buffer = False;

%*ENV<AUTHOR_TESTING> = 1;

chdir $*PROGRAM.parent;

my $jobs = %*ENV<TEST_JOBS> // max(2, ($*KERNEL.cpu-cores // 2) - 2);

my @all-stages = (
  { :name<prove6>, :cmd[
      'prove6',
      "-j$jobs",
      '-Ilib',
      '-Ispecs/lib',
      't'
  ] },
  { :name<behave>, :cmd[
      'raku',
      '-Ilib',
      '-Ispecs/lib',
      'bin/behave',
      '--parallel', $jobs.Str,
      '--parallel-mode', 'queue'
  ] },
);

my $only = @*ARGS[0];

# Anything after the stage name is passed on to that stage's command, so a run
# can ask for coverage without a second entry point.
my @extra = @*ARGS.elems > 1 ?? @*ARGS[1 .. *] !! ();

my @stages = $only.defined
  ?? @all-stages.grep({ .<name> eq $only })
  !! @all-stages;

unless @stages {
  note "Unknown stage '$only'. Available: @all-stages.map(*<name>).join(', ')";
  exit 2;
}

if @extra.elems && @stages.elems > 1 {
  note "Extra arguments need a stage name: ./test.raku <stage> @extra.join(' ')";
  exit 2;
}

@stages[0]<cmd>.append: @extra if @extra.elems;

my %durations;
my $total-start = now;

sub format-ts(--> Str) {
  my $d = DateTime.now;
  sprintf '%04d-%02d-%02d %02d:%02d:%02d',
  $d.year, $d.month, $d.day,
  $d.hour, $d.minute, $d.second.Int;
}

END {
  if %durations {
    say '';
    say '==> Runtimes';
    for @stages -> $s {
      next unless %durations{$s<name>}:exists;
      printf "  %-9s %7.2fs\n", $s<name>, %durations{$s<name>};
    }
    printf "  %-9s %7.2fs\n", 'total', (now - $total-start).Num;
  }
}

for @stages -> $s {
  my @cmd = $s<cmd>.list;
  say "==> [{format-ts()}] @cmd.join(' ')";
  my $start = now;
  my $proc  = run(|@cmd);
  %durations{$s<name>} = (now - $start).Num;
  exit $proc.exitcode unless $proc.exitcode == 0;
  say '';
}
