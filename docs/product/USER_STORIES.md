# User stories

*Written from the implemented features.*

| # | Story | Acceptance check |
| --- | --- | --- |
| 1 | As a guest, I search villas by country, guests, price and free dates. | Only matching villas are listed. |
| 2 | As a guest, I see booked days. | Booked days are disabled; check-out day stays free. |
| 3 | As a guest, I book and pay. | Booking starts as pending and becomes confirmed after payment is verified. |
| 4 | As a guest, I change or cancel my booking. | Change is made from My bookings; dates cannot overlap another stay. |
| 5 | As a guest, I review a finished stay. | One review per finished, confirmed booking. |
| 6 | As an admin, I block dates. | Guests cannot book blocked days. |
| 7 | As an admin, I refund a paid booking. | Refund goes through Stripe and is recorded. |
