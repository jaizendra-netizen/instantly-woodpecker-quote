# instantly-woodpecker-quote

A Ruby command-line tool for the comparison
[Instantly vs Woodpecker](https://www.onegtmlab.dev/tool-directory/compare/instantly-vs-woodpecker) in the OneGTMLab tool directory.
Give it the emails you send a month, the contacts you keep uploaded, and whether you need the API, webhooks, LinkedIn accounts or agency clients. It prints the cheapest plan on each vendor that covers the job, what that costs over the period, and how many API calls it takes to load your leads.
The page was verified on 25 Oct 2026 and read again on 28 Nov 2026; where it is silent the tool prints "not stated".

What the page says, and what the tool does with it:

- **Instantly** sells flat plans by emails a month and uploaded contacts, with unlimited mailboxes and warmup: Growth $47 monthly or $37.60 annual (5,000 emails, 1,000 contacts), Hyper Growth $97 or $77.60 (125,000 emails, 25,000 contacts, webhooks), Light Speed $358 or $286.30 (500,000 emails, 100,000 contacts). API v2 is on every paid plan; webhooks start on Hyper Growth. Enterprise is a custom quote and is not in the tables.
- **Woodpecker** is priced on emails sent a month, from 5,000 ($39 monthly, $26 annual, $312 a year) up to 1,000,000 ($999 monthly, $666 annual, $7,992 a year). No plan includes the API: the add-on for API, webhooks, MCP and CLI is a flat $20 a month with no annual discount. LinkedIn is $29 a month per connected account and the Agency Panel is $27 a month per client.
- **API limits:** Instantly documents 6,000 requests a minute per workspace and up to 1,000 leads per add call. Woodpecker processes one request at a time per account, queues up to 6 more for at most 15 seconds each and answers the rest with 429; its batch size for prospects is not stated, so the tool does not invent a call time.

```bash
ruby bin/instantly-woodpecker-quote --emails 40000 --contacts 8000 --api --linkedin 2 --billing annual
ruby bin/instantly-woodpecker-quote --emails 4000 --webhooks --import 12500 --billing monthly --months 3
ruby bin/instantly-woodpecker-quote --emails 90000 --clients 4 --json
```

Prices change; re-read the page before you rely on a figure. Ruby 2.7 or later, standard library only.

## Install

```bash
gem install instantly-woodpecker-quote
```

## Test

```bash
ruby test/quote_test.rb
```

The email volumes and counts in `examples/` are made up for illustration. MIT licensed.
