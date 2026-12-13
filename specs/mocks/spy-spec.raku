use BDD::Behave;

my class SpyGreeter {
  method hello($name) { "hello, $name" }
  method bye          { 'bye'         }
}

my class SpyCounter {
  method tick { 1 }
  method run  { self.tick }
}

describe 'spy() with no arguments', {
  it 'returns an anonymous double that records calls', {
    my $s = spy();
    $s.poke('hi');
    expect($s.received('poke')).to.be-truthy;
    expect($s.call-count('poke')).to.be(1);
  }
}

describe 'spy with a name', {
  it 'behaves like a permissive double', {
    my $s = spy('Logger');
    $s.warn('careful');
    expect($s.received('warn')).to.be-truthy;
    expect($s.warn).to.be(Any);
  }
}

describe 'spy with stubs', {
  it 'returns the stubbed values for known methods', {
    my $s = spy('User', name => 'alice');
    expect($s.name).to.be('alice');
    expect($s.email).to.be(Any);
  }
}

describe 'spy on a real instance', {
  it 'preserves the real implementation while recording calls', {
    my $g = SpyGreeter.new;
    spy($g);

    expect($g.hello('alice')).to.be('hello, alice');
    expect($g.bye).to.be('bye');

    expect($g).to.have-received('hello');
    expect($g).to.have-received('bye');
  }

  it 'leaves sibling instances unaffected', {
    my $g     = SpyGreeter.new;
    my $other = SpyGreeter.new;
    spy($g);

    $other.hello('bob');

    expect($g).not.to.have-received('hello');
  }
}

describe 'a spy on a method already called from another method', {
  let(:counter, { SpyCounter.new });

  before-each {
    SpyCounter.new.run;
    spy(counter);
    counter.run;
  }

  it 'records the call made from the other method', {
    expect(counter).to.have-received('tick').once;
  }
}

describe 'a spy on an instance that already has a stub', {
  let(:greeter, { SpyGreeter.new });

  before-each {
    allow(greeter).to.receive('hello').and-return('stubbed');
    spy(greeter);
    greeter.bye;
  }

  it 'records calls to the methods of the original class', {
    expect(greeter).to.have-received('bye');
  }
}
