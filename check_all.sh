#!/usr/bin/env sh
mix format --check-formatted && mix dialyzer && mix test
