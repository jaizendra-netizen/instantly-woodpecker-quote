# frozen_string_literal: true

# Plan and API arithmetic for the OneGTMLab comparison "Instantly vs Woodpecker".
# Every figure is what that page states (verified 25 Oct 2026, read again 28 Nov 2026).
# Where the page is silent the value is nil and the report prints "not stated".
module InstantlyWoodpeckerQuote
  SOURCE = "https://www.onegtmlab.dev/tool-directory/compare/instantly-vs-woodpecker"
  READ = "page verified 25 Oct 2026, read 28 Nov 2026"

  # Instantly: flat plans by emails a month and uploaded contacts, unlimited mailboxes.
  # api: API v2 is on every paid plan. webhooks: from Hyper Growth. yearly = price a month when billed annually.
  INSTANTLY = [
    { name: "Instantly Growth", monthly: 47.0, annual: 37.60, emails: 5_000, contacts: 1_000, webhooks: false },
    { name: "Instantly Hyper Growth", monthly: 97.0, annual: 77.60, emails: 125_000, contacts: 25_000, webhooks: true },
    { name: "Instantly Light Speed", monthly: 358.0, annual: 286.30, emails: 500_000, contacts: 100_000, webhooks: true }
  ].freeze
  # Enterprise (500,000+ emails) is a custom quote and is not in the table.

  # Woodpecker: priced on emails sent per month; annual_total is the yearly price the page prints.
  WOODPECKER = [
    { name: "Woodpecker 5,000 emails", monthly: 39.0, annual: 26.0, annual_total: 312.0, emails: 5_000 },
    { name: "Woodpecker 50,000 emails", monthly: 79.0, annual: 52.67, annual_total: 632.0, emails: 50_000 },
    { name: "Woodpecker 100,000 emails", monthly: 119.0, annual: 79.33, annual_total: 952.0, emails: 100_000 },
    { name: "Woodpecker 250,000 emails", monthly: 219.0, annual: 146.0, annual_total: 1_752.0, emails: 250_000 },
    { name: "Woodpecker 500,000 emails", monthly: 499.0, annual: 332.67, annual_total: 3_992.0, emails: 500_000 },
    { name: "Woodpecker 1,000,000 emails", monthly: 999.0, annual: 666.0, annual_total: 7_992.0, emails: 1_000_000 }
  ].freeze

  # Woodpecker add-ons, a month. No plan includes the API: it comes with the $20 add-on (API, webhooks, MCP, CLI),
  # flat, with no annual discount. Webhooks need the same add-on. LinkedIn is per connected account.
  WOODPECKER_API_ADDON = 20.0
  WOODPECKER_LINKEDIN = 29.0
  WOODPECKER_AGENCY_CLIENT = 27.0

  # API limits
  INSTANTLY_PER_MIN = 6_000        # documented per workspace (100 a second)
  INSTANTLY_LEADS_PER_CALL = 1_000 # POST /api/v2/leads/add
  WOODPECKER_QUEUE = 6             # one request at a time, up to 6 wait at most 15 s each, the rest get 429
  WOODPECKER_QUEUE_SECONDS = 15

  Need = Struct.new(:emails, :contacts, :api, :webhooks, :linkedin, :clients, :billing, :months, :import, keyword_init: true)

  module_function

  def validate!(n)
    raise ArgumentError, "emails must be a positive integer" unless n.emails.is_a?(Integer) && n.emails.positive?
    raise ArgumentError, "contacts must be 0 or more" unless n.contacts.is_a?(Integer) && n.contacts >= 0
    raise ArgumentError, "linkedin accounts must be 0 or more" unless n.linkedin.is_a?(Integer) && n.linkedin >= 0
    raise ArgumentError, "clients must be 0 or more" unless n.clients.is_a?(Integer) && n.clients >= 0
    raise ArgumentError, "import must be 0 or more" unless n.import.is_a?(Integer) && n.import >= 0
    raise ArgumentError, "months must be positive" unless n.months.is_a?(Integer) && n.months.positive?
    raise ArgumentError, "billing must be annual or monthly" unless %i[annual monthly].include?(n.billing)
    n
  end

  def ceil_div(a, b) = (a + b - 1) / b

  def months_paid(n) = n.billing == :annual ? 12 : n.months

  # Cheapest Instantly plan that covers the emails, uploaded contacts and, when asked, webhooks.
  def instantly_plan(n)
    plan = INSTANTLY.find { |p| p[:emails] >= n.emails && p[:contacts] >= n.contacts && (!n.webhooks || p[:webhooks]) }
    return { status: "over every listed plan: Enterprise is a custom quote, not in the page's tables" } unless plan

    price = plan[n.billing]
    notes = []
    notes << "LinkedIn steps are not native: the page lists integrations with tools such as HeyReach" if n.linkedin.positive?
    notes << "workspaces for clients start on Hyper Growth; the page gives no separate price" if n.clients.positive?
    { name: plan[:name], months_paid: months_paid(n), monthly_rate: price,
      cost: (price * months_paid(n)).round(2), status: "ok", notes: notes }
  end

  # Cheapest Woodpecker email plan plus the add-ons the job needs.
  def woodpecker_plan(n)
    plan = WOODPECKER.find { |p| p[:emails] >= n.emails }
    return { status: "over 1,000,000 emails a month, the top listed plan" } unless plan

    m = months_paid(n)
    base = n.billing == :annual ? plan[:annual_total] : plan[:monthly] * m
    api = (n.api || n.webhooks) ? WOODPECKER_API_ADDON * m : 0.0
    linkedin = n.linkedin * WOODPECKER_LINKEDIN * m
    agency = n.clients * WOODPECKER_AGENCY_CLIENT * m
    notes = []
    notes << "agency API endpoints need both the API and Agency add-ons; the page prices only the $27 client panel" if n.clients.positive? && n.api
    { name: plan[:name], months_paid: m, plan_cost: base.round(2), api_addon: api.round(2),
      linkedin: linkedin.round(2), agency: agency.round(2),
      cost: (base + api + linkedin + agency).round(2), status: "ok", notes: notes }
  end

  # Calls and time to load n.import leads by API.
  def import_load(n)
    return nil if n.import.zero?

    calls = ceil_div(n.import, INSTANTLY_LEADS_PER_CALL)
    { instantly_calls: calls, instantly_minutes: ceil_div(calls, INSTANTLY_PER_MIN),
      woodpecker_calls: nil, woodpecker_note: "batch size and call time not stated; one request at a time, up to #{WOODPECKER_QUEUE} queued for #{WOODPECKER_QUEUE_SECONDS} s each, the rest get 429" }
  end

  def quote(n)
    validate!(n)
    { source: SOURCE, read: READ, instantly: instantly_plan(n), woodpecker: woodpecker_plan(n), import: import_load(n) }
  end

  def money(v) = v.nil? ? "not stated" : format("$%.2f", v)

  def render(q)
    out = ["Source: #{q[:source]} (#{q[:read]})", ""]
    i = q[:instantly]
    out << if i[:name]
             "#{i[:name]}: #{money(i[:cost])} for #{i[:months_paid]} months (#{money(i[:monthly_rate])} a month), API included"
           else
             "Instantly: #{i[:status]}"
           end
    Array(i[:notes]).each { |x| out << "  - #{x}" }
    w = q[:woodpecker]
    if w[:name]
      out << "#{w[:name]}: #{money(w[:cost])} for #{w[:months_paid]} months (plan #{money(w[:plan_cost])}, API add-on #{money(w[:api_addon])}, LinkedIn #{money(w[:linkedin])}, agency #{money(w[:agency])})"
    else
      out << "Woodpecker: #{w[:status]}"
    end
    Array(w[:notes]).each { |x| out << "  - #{x}" }
    if q[:import]
      m = q[:import]
      out << ""
      out << "Lead import by API: Instantly #{m[:instantly_calls]} calls, about #{m[:instantly_minutes]} minute(s) at 6,000 a minute; Woodpecker #{m[:woodpecker_note]}"
    end
    out.join("\n")
  end
end
