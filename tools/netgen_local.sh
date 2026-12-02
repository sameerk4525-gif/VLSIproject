#!/usr/bin/env bash
# Launcher for the locally-built netgen (no system install / no sudo needed).
# Uses the netgenexec wish-stand-in + relative tclnetgen.so loader.
PREFIX=/home/sameer-khan/Desktop/VLSI/VLSI_CourseProject_Codex/tools/local/usr/lib/netgen
export NETGEN_LIB_DIR="$PREFIX/tcl"
exec "$PREFIX/tcl/netgenexec" -- "$@"
