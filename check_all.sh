#!/usr/bin/env bash

mix dialyzer &&
    mix format --check-formatted &&
    mix test
# SPDX-License-Identifier: Apache-2.0
