# frozen_string_literal: true

require "minitest/autorun"
require_relative "../lib/instantly_woodpecker_quote"

class QuoteTest < Minitest::Test
  Q = InstantlyWoodpeckerQuote

  def need(**kw)
    Q::Need.new(**{ emails: 4_000, contacts: 0, api: false, webhooks: false, linkedin: 0, clients: 0, billing: :monthly, months: 1, import: 0 }.merge(kw))
  end

  def test_small_job_uses_entry_plans
    q = Q.quote(need)
    assert_equal "Instantly Growth", q[:instantly][:name]
    assert_in_delta 47.0, q[:instantly][:cost], 0.001
    assert_equal "Woodpecker 5,000 emails", q[:woodpecker][:name]
    assert_in_delta 39.0, q[:woodpecker][:cost], 0.001
  end

  def test_woodpecker_api_costs_twenty_more_a_month
    q = Q.quote(need(api: true, months: 3))
    assert_in_delta 39.0 * 3 + 20.0 * 3, q[:woodpecker][:cost], 0.001
    assert_in_delta 47.0 * 3, q[:instantly][:cost], 0.001
  end

  def test_webhooks_push_instantly_to_hyper_growth
    q = Q.quote(need(webhooks: true))
    assert_equal "Instantly Hyper Growth", q[:instantly][:name]
    assert_in_delta 97.0, q[:instantly][:cost], 0.001
    assert_in_delta 59.0, q[:woodpecker][:cost], 0.001
  end

  def test_contacts_cap_moves_instantly_up
    assert_equal "Instantly Hyper Growth", Q.quote(need(contacts: 5_000))[:instantly][:name]
  end

  def test_annual_uses_the_printed_yearly_total
    q = Q.quote(need(billing: :annual))
    assert_in_delta 312.0, q[:woodpecker][:cost], 0.001
    assert_in_delta 37.60 * 12, q[:instantly][:cost], 0.001
    assert_equal 12, q[:instantly][:months_paid]
  end

  def test_linkedin_and_agency_add_ons
    q = Q.quote(need(linkedin: 2, clients: 3))
    assert_in_delta 39.0 + 2 * 29.0 + 3 * 27.0, q[:woodpecker][:cost], 0.001
    refute_empty q[:instantly][:notes]
  end

  def test_over_the_top_plan
    q = Q.quote(need(emails: 600_000))
    assert_nil q[:instantly][:name]
    assert_equal "Woodpecker 1,000,000 emails", q[:woodpecker][:name]
    assert_nil Q.quote(need(emails: 2_000_000))[:woodpecker][:name]
  end

  def test_import_calls
    q = Q.quote(need(import: 12_500))
    assert_equal 13, q[:import][:instantly_calls]
    assert_equal 1, q[:import][:instantly_minutes]
    assert_nil q[:import][:woodpecker_calls]
  end

  def test_validation
    assert_raises(ArgumentError) { Q.quote(need(emails: 0)) }
    assert_raises(ArgumentError) { Q.quote(need(billing: :weekly)) }
    assert_raises(ArgumentError) { Q.quote(need(import: -1)) }
  end

  def test_render_names_the_source_and_unknowns
    text = Q.render(Q.quote(need(import: 100)))
    assert_includes text, "instantly-vs-woodpecker"
    assert_includes text, "not stated"
  end
end
