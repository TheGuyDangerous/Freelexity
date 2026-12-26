import 'dart:ffi';

bool onDeviceInferenceSupported([Abi? abi]) =>
    !const {Abi.androidArm, Abi.androidIA32}.contains(abi ?? Abi.current());
