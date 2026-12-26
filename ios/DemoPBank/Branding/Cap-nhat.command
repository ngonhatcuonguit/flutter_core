#!/bin/zsh
set -eu
cd "${0:A:h}/../../.."
exec xcrun swift tool/store_branding.swift --interactive
