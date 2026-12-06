use BDD::Behave;
use NativeCall;

sub send-signal(int32, int32 --> int32) is native is symbol('kill') {*}

describe 'signal crash fixture', {
  it 'dies by a real signal mid-example', {
    send-signal($*PID, +SIGSEGV);
    sleep 5;
  }
}
