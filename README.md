# ZUC Reservations

Single-page reservation tracker for Zhingalala's Unlimited Christmas (Edition 4).

- Goal counter (200 reservations), per-day counts for 25th & 26th Dec, veg/non-veg, advance collected.
- Paste a WhatsApp booking message into the form to auto-fill it.
- Data lives in Supabase; the page refreshes every 8 seconds so all devices stay in sync.
- Access is protected by a staff PIN checked inside the database.

Setup: run `supabase/schema.sql` in the Supabase SQL editor (set the PIN first).
Change dates, goal or prices at the top of the `<script>` in `index.html`.
