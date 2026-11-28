Gem::Specification.new do |s|
  s.name = "instantly-woodpecker-quote"
  s.version = "1.0.0"
  s.summary = "Ruby CLI: cheapest Instantly plan beside Woodpecker's email plan plus API, LinkedIn and agency add-ons, from the published rules on the OneGTMLab comparison page."
  s.description = "Give it your monthly emails, uploaded contacts and whether you need the API, webhooks, LinkedIn accounts or agency clients. It prints the cheapest Instantly plan (API on every paid plan, webhooks from Hyper Growth) beside the cheapest Woodpecker email plan plus its $20 API add-on, $29 LinkedIn accounts and $27 agency clients, and the API calls to load your leads. Figures come from the OneGTMLab Instantly vs Woodpecker page; where it is silent the tool prints not stated."
  s.authors = ["Jainendra Ojha"]
  s.email = ["account@onegtmlab.dev"]
  s.license = "MIT"
  s.homepage = "https://www.onegtmlab.dev/tool-directory/compare/instantly-vs-woodpecker"
  s.metadata = { "source_code_uri" => "https://github.com/jaizendra-netizen/instantly-woodpecker-quote", "homepage_uri" => "https://www.onegtmlab.dev/tool-directory/compare/instantly-vs-woodpecker" }
  s.required_ruby_version = ">= 2.7"
  s.files = Dir["lib/**/*.rb", "bin/*", "LICENSE", "README.md"]
  s.bindir = "bin"
  s.executables = ["instantly-woodpecker-quote"]
end
