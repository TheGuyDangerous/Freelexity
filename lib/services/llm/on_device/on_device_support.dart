import 'dart:ffi';

/// Whether llama.cpp is in the app for the CPU it runs on.
///
/// llamadart publishes Android libraries for arm64-v8a and x86_64 only, so
/// the armeabi-v7a APK (32-bit ARM phones) and 32-bit x86 emulators have
/// none, and loading a model there can only fail.
bool onDeviceInferenceSupported([Abi? abi]) =>
    !const {Abi.androidArm, Abi.androidIA32}.contains(abi ?? Abi.current());
