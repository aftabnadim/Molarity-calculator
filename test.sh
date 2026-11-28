#!/bin/bash
# Compiles and runs the calculation unit tests.
set -e
cd "$(dirname "$0")"; mkdir -p build
swiftc Sources/Logic.swift Tests/main.swift -o build/mol_tests && ./build/mol_tests
