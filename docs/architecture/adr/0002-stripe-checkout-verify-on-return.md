# ADR 0002: Stripe Checkout, verified when the guest returns

Status: accepted (recorded retrospectively, 24 December 2026)

## Context
Card data must not touch the app, and a webhook needs extra setup.

## Decision
Redirect to Stripe Checkout. The `verify-payment` function checks the session with Stripe before
confirming. The `stripe-webhook` function is optional.

## Consequences
No card handling in the app. If the guest never returns and no webhook is set, the booking can stay
pending although it was paid.
