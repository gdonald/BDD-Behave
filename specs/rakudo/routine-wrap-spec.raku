use BDD::Behave;

my class CounterWrappedFirst {
  method tick { 1 }
  method run  { self.tick }
}

my class CounterCalledFirst {
  method tick { 1 }
  method run  { self.tick }
}

my class CounterUnderSoft {
  method tick { 1 }
  method run  { self.tick }
}

my class CounterMixedInto {
  method tick { 1 }
  method run  { self.tick }
}

describe 'Routine.wrap on a method called from another method', {
  context 'given the wrap comes before any call', {
    let(:calls, {
      my $calls = 0;
      CounterWrappedFirst.^find_method('tick').wrap(method (|c) { $calls++; callsame });

      CounterWrappedFirst.new.run;
      CounterWrappedFirst.new.tick;

      $calls;
    });

    it 'sends both calls through the wrapper', {
      expect(calls()).to.be(2);
    }
  }

  context 'given the other method ran before the wrap', {
    let(:calls, {
      CounterCalledFirst.new.run;

      my $calls = 0;
      CounterCalledFirst.^find_method('tick').wrap(method (|c) { $calls++; callsame });

      CounterCalledFirst.new.run;
      CounterCalledFirst.new.tick;

      $calls;
    });

    it 'sends only the direct call through the wrapper on this Rakudo', {
      expect(calls()).to.be(1);
    }
  }

  context 'given use soft and the other method ran before the wrap', {
    let(:calls, {
      use soft;

      CounterUnderSoft.new.run;

      my $calls = 0;
      CounterUnderSoft.^find_method('tick').wrap(method (|c) { $calls++; callsame });

      CounterUnderSoft.new.run;
      CounterUnderSoft.new.tick;

      $calls;
    });

    it 'sends only the direct call through the wrapper on this Rakudo', {
      expect(calls()).to.be(1);
    }
  }
}

describe 'a role mixed into an instance whose other method already ran', {
  let(:calls, {
    my $counter = CounterMixedInto.new;
    $counter.run;

    my $calls = 0;
    my role Recording {
      method tick(|c) { $calls++; callsame }
    }
    $counter does Recording;

    $counter.run;

    $calls;
  });

  it 'sends the call from the other method through the role', {
    expect(calls()).to.be(1);
  }
}
