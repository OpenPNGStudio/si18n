#!/bin/sh
# SPDX-License-Identifier: BSD-2-Clause
c3c build compiler

./build/compiler ./sample/en.json build/en.trn
./build/compiler ./sample/en.json ./sample/sk.json build/sk.trn