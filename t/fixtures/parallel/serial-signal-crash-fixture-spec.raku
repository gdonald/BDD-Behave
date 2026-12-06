use BDD::Behave;
use NativeCall;

sub send-signal(int32, int32 --> int32) is native is symbol('kill') {*}

describe 'serial signal crash fixture', {
  it 'dies by a real signal mid-example in the serial worker', :serial, {
    send-signal($*PID, +SIGSEGV);
    sleep 5;
  }
}
