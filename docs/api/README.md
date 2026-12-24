# API

The app has no own REST server. It uses the Supabase client, database functions (RPC) and Edge Functions.

## Edge Functions (`supabase/functions/`)
| Function | Purpose | Caller |
| --- | --- | --- |
| `create-checkout` | Start a Stripe Checkout session | signed-in guest |
| `verify-payment` | Check the session and confirm the booking | signed-in guest |
| `refund-booking` | Refund through Stripe | admin |
| `notify-booking` | Send booking emails | signed-in user |
| `stripe-webhook` | Optional payment webhook (signature checked) | Stripe |

## Main database functions
`get_booked_ranges(villa_id)`, `get_available_villa_ids(from, to)`, `cancel_booking`,
`change_booking_dates`, `is_admin()`, admin list, block and stats functions.
Definitions: `supabase/setup.sql` and `supabase/migrations/`.

## Tables
`villas`, `bookings`, `favorites`, `reviews`, `booking_messages`, `blocked_dates`, `admins`.
