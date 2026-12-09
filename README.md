# Co-op Ledger · NEXTGEN_DEV

Responsive cooperative records app for English and RWF. It includes members, contributions, income, expenses, loans, meetings, projects, and issues/ideas. Members see cooperative finance totals; selected leaders can see the ledger and overdue member balances. Monthly contribution amount and due date are configurable. A partial payment leaves an outstanding balance after the due date.

## Open the demo

Serve this folder from a local web server or static HTTPS host, then open index.html. Service workers do not work from a file:// URL. With empty values in supabase/config.js, the app uses demo data saved in this browser.

## Connect the secure backend

The app now includes Supabase authentication and data-sync wiring plus the SQL schema in supabase/. To turn that on, create a Supabase project, configure email and SMS sign-in, run the schema on that new project, and copy its URL and publishable key into supabase/config.js. Follow supabase/SETUP.md for the first chairperson setup and account invitation flow.

Phone one-time codes need an SMS sender configured in the Supabase project. Email password recovery needs the recovery email template configured to show the numeric token. Never put a service-role key in browser code.

## Current limits

The Supabase schema has not been applied to a live project or security-tested here, and this folder is not deployed to the internet. Do not use real cooperative records until the project is configured and its access rules are checked with leader, member, inactive-member, and signed-out accounts.

Offline changes are queued in the current browser and sync when it reconnects. The offline copy is not encrypted by this prototype, so sign out on shared devices. Two leaders editing the same record at once can overwrite the earlier edit when changes sync.

The ID number is never collected or stored. A leader records that the physical ID was checked, then creates a single-use account invite. Members must verify an email address or phone number that matches the leader's pre-registered contact before claiming the invite.

The reminder function is included. Once deployed with an email and/or SMS provider and scheduled as described in supabase/SETUP.md, it sends a reminder on the due date and weekly while a balance remains. Until those provider details and the schedule are configured, leaders only see overdue balances in the app.
