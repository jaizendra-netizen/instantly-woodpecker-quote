#!/bin/sh
# Example inputs are made up for illustration.
set -e
cd "$(dirname "$0")/.."
ruby bin/instantly-woodpecker-quote --emails 40000 --contacts 8000 --api --linkedin 2 --billing annual
ruby bin/instantly-woodpecker-quote --emails 4000 --webhooks --import 12500 --billing monthly --months 3
ruby bin/instantly-woodpecker-quote --emails 90000 --clients 4 --json
