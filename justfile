set minimum-version := '1.59.0'

[private]
default:
    @just --list

# Run all tests and checks
verify:
    npx rumdl check .

# Format all files
format:
    npx rumdl fmt
    npx prettier --write --ignore-unknown .
