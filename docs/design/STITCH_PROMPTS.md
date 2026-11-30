# Stitch prompts — UI redesign

How to use:
1. In Stitch, start a project and paste **Prompt 0 (style)** first, together with Prompt 1. Generate.
2. For every next screen, paste: `Use exactly the same visual style, colors, fonts and components as the previous screens.` + the screen prompt.
3. Do the screens in the order below (customer first, then staff, then the rest).
4. Send me a screenshot per screen and tell me the screen number. If Stitch offers **code (HTML/Tailwind) or Figma export**, send that too: I'll match spacing and colours more exactly.
5. Optional: regenerate the best ones in **dark mode** ("Same screen in dark mode").

Sample data in the prompts is the app's demo data, so the designs map 1:1 to what's built.

---

## Prompt 0 — Style (paste with the first screen)

> Design system for "Queue", a mobile-first app that lets people skip physical waiting lines at barbers, salons, clinics, hospitals and banks in Pakistan. Mood: calm, modern, trustworthy, fast. Not playful, not corporate-grey. Clean white/very light surfaces, one confident primary colour (deep teal #0F766E) with a warm accent (amber #F59E0B) used sparingly for "your turn" moments. Rounded corners 16px on cards, 12px on buttons, soft shadows, generous spacing (8px grid). Typography: Inter (or similar geometric sans) — large bold numbers for token numbers and wait times are the hero of the UI. Status colours with icons, never colour alone: green = available/served, amber = your turn/called, red = urgent/closed, grey = inactive. Big tap targets (min 48px) because staff use it quickly on tablets. Must also work right-to-left for Urdu. Material 3 friendly components (Flutter). Show realistic data, no lorem ipsum.

---

## Customer app (mobile, 390×844)

### Prompt 1 — Login
> Mobile login screen. App name "Queue" with a small logo mark (abstract: three dots in a row turning into a check). Headline "Skip the line." Sub-text "Join queues and book from your phone." Phone number field with Pakistan flag and +92 prefix, big primary button "Send code". After that state (show as second frame): 6-box OTP input, "Verify" button, "Change number" link, resend timer "Resend in 0:24". Small language switch in the top corner: "English | اردو".

### Prompt 2 — Home / discover
> Mobile home screen "Find a place". Top: greeting "Hi Usman", search bar "Search barbers, clinics, banks…", horizontal category chips with icons (All, Barber, Salon, Clinic, Hospital, Bank, Lab) and a chip "Shortest wait first". If the user has an active ticket, a prominent card at the top: "Your ticket 017 · Fade Barbers · 2 ahead of you · ~15 min" with a progress ring, tap to open. Then a list of place cards, each with: photo/initial avatar, name ("Fade Barbers"), type + area ("Barber · Gulberg"), "2 waiting", and on the right a big wait badge ("32–48 min", or green "No wait", or grey "Closed"). Show 4 cards: Fade Barbers 32–48 min, City Clinic No wait, Green Valley Hospital 10–15 min, Glow Salon Closed. Bottom navigation: Home, My tickets, Profile.

### Prompt 3 — Business page + join
> Mobile business page for "Fade Barbers", Gulberg, Lahore. Header with cover image, name, rating 4.6, address "Main Boulevard, Gulberg", status pill "Open today 09:00–21:00". Service cards: "Haircut · Rs 800 · 2 waiting · 32–48 min" with two buttons "Join queue" (primary) and "Book" (outline); "Beard trim · Rs 400 · No wait" with "Join queue". Second frame: a bottom sheet "Who would you like?" listing "Anyone available — usually the shortest wait — 32–48 min", "Chair 1 (Ali) — 32–48 min", "Chair 2 (Bilal) — 16–24 min", "Chair 3 — Not working now". For clinics add a subtle red info banner: "This app is not an emergency service. In an emergency, call 1122."

### Prompt 4 — Live ticket (the hero screen)
> Mobile live ticket screen. Huge token number "017" in the centre on a card, label "Your token", business "Fade Barbers · Haircut · With Chair 2". Below: "2 people ahead of you" with a simple visual of 3 dots (two filled, one highlighted = you), "Estimated wait 16–24 min", small text "Updated just now". A "Check in when you arrive" card with buttons "Scan QR" and "Enter code". Bottom: outline red button "Leave queue". Second frame, "It's your turn" state: full-width amber/teal celebration card "It's your turn! Please go to Chair 2", countdown "Please arrive within 9 minutes", token 017 still visible.

### Prompt 5 — Book an appointment
> Mobile booking screen "Book an appointment · Haircut · Fade Barbers". Horizontal day chips: Today, Tomorrow, Wed 3 Dec, Thu 4 Dec… Below a grid of time slots (09:00, 09:30, 10:00 … 20:30) as pill buttons; some disabled ("Full"), one selected. Sticky bottom button "Book Tomorrow at 10:00". Second frame: the ticket screen in "Booked" state: "Appointment Tomorrow at 10:00", buttons "Reschedule" and "Cancel appointment", note "Arrive a few minutes early. You'll be called at your time."

---

## Staff & owner (tablet, 1280×800 landscape)

### Prompt 6 — Staff console (most important for businesses)
> Tablet staff console for a barber shop, landscape. Top bar: "Fade Barbers · Gulberg", counter selector "Chair 1 · Open", segmented control "Open | Paused | Closed", icons for Beds, Reports, Setup, language, sign out. Left 60%: "Now serving" big card with token "001", name "Walk-in Bilal", "Haircut · In service · 12 min", action buttons in one row: "Complete" (primary, large), "Recall", "Skip", "No-show", "Transfer". When nobody is being served, the card is instead a huge "Call next" button. Right 40%: "Waiting (5)" list with token avatars, name, service, small tags ("for Chair 2", "Not checked in", web globe icon for online joins, "Booked 14:30"), and a ⋮ menu per row. Floating button "Add walk-in". Optimised for one-tap use by a busy barber.

### Prompt 7 — Hospital: triage + bed board
> Tablet screen for a hospital "Green Valley Hospital · Main Campus". Top summary chips: "6 available · 1 occupied · 1 cleaning". Two ward sections: "General Ward · General · 1/6 occupied" and "ICU · 0/3 occupied". Each bed is a tile with icon + status label: G-1 Available (green), G-2 Occupied "Nadia S. · since 10:12" (blue), G-5 Cleaning (amber), ICU-3 Out of service (grey), ICU-1 "Held for Imran K." (violet). Under each ward a "Waitlist (2)" list with position number, patient name, triage chip "T2", and "Bed G-5 held". Also show a small queue panel with triage chips T1 (red) to T5 and an "Urgent flag ❗" icon. Calm clinical look, high clarity.

### Prompt 8 — Reports dashboard
> Tablet/web analytics dashboard "Reports · Gulberg". Segmented filter: Today | Last 7 days | Last 30 days. KPI tiles row: Served 412, Average wait 14 min, No-show rate 6%, Average service time 19 min, Revenue Rs 286,400, Left without service 9% (37). Sentence below: "People who left had waited 23 min on average". Charts: bar chart "Arrivals by hour" (peak labelled), stacked bar chart "Served and no-shows per day" with legend, "Wait estimates" tiles (Within the range we showed 81%, Average estimate error 4 min). Tables: "By service" (Haircut, Beard trim: served, no-shows, avg wait, avg service, revenue) and "Staff" (Chair 1, Chair 2: served, avg service, speed "12% faster", no-shows, revenue). Clean, data-dense but readable.

### Prompt 9 — Business setup (settings)
> Tablet settings screen "Business setup · Fade Barbers" with tabs: Services, Counters, Hours, Staff, Settings. Show the Settings tab: toggles "Require check-in", "Customers can choose who serves them", segmented "Assign the next customer: Manually | Automatically", dropdown "Mark as no-show after 10 min". A "Public page" card: link field "queue.app/b/fade-barbers", toggle "Show in search", buttons "Open page" "Copy link", and a printable QR "Scan to join the queue". A "Waiting-room screen" card with "Open screen", "Copy link", "Reset link".

### Prompt 10 — Register a business (onboarding)
> Mobile onboarding flow "Register your business", 3 steps with a progress indicator: 1) business name + type chips (Barber, Salon, Clinic, Hospital, Bank, Lab, Other), 2) branch/area + address with map pin, 3) "You're almost live" summary with "Waiting for approval — you can finish setting up meanwhile" and a checklist: Add services ✓, Add counters, Set hours, Invite staff. Friendly, encouraging.

---

## Public, no-app & TV

### Prompt 11 — Public business page (mobile web, no app)
> Mobile web page (looks like a website, no app chrome) for "Fade Barbers" opened from a QR code at the shop. Top: small "Powered by Queue", business name, "Open now", live "2 waiting". Service cards with wait times and a big "Join queue" button. A dialog/sheet: "Join the queue — no app needed", fields "Your name" and "Phone (optional, for WhatsApp updates)", button "Join queue". Second frame: guest ticket page with token "018", "2 people ahead of you", "16–24 min", note "Keep this page open or save the link", button "Copy ticket link", "Leave queue".

### Prompt 12 — Waiting-room TV screen
> 1920×1080 TV display for a waiting room, dark theme, readable from 5 metres. Header "Fade Barbers · Gulberg" and clock "14:32". Left: "Now serving" grid of large tiles, each with a huge token number and counter name ("017 → Chair 1", "018 → Chair 2"); the most recently called tile highlighted with the accent colour and subtle glow. Right: "Up next" token chips (019, 020, 021, 022), "5 waiting", and a white card with a QR code "Scan to check in · Code: K7P4QM". No personal names anywhere.

### Prompt 13 — Platform admin (low priority)
> Web admin screen "Platform admin". Section "Waiting for approval" with business cards (name, type, area, owner phone, buttons "Approve" and "Suspend"). Section "All businesses" as a table with status pills (Approved, Suspended) and actions. Simple, efficient.

---

## Urdu check (after the main screens)

> Same screen as before in Urdu, right-to-left layout. Use Noto Nastaliq Urdu for Urdu text, keep numbers and token numbers in Western digits. Example texts: "قطار" (Queue), "قطار میں شامل ہوں" (Join queue), "آپ کی باری ہے" (It's your turn), "آپ سے آگے 2 افراد" (2 people ahead of you).
