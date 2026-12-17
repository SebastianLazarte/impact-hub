# frozen_string_literal: true

require "test_helper"
require "open3"

# Hard rules that Packwerk cannot see: Packwerk checks references between packs,
# but Rails, the database and HTTP clients are gems, not packs.
class BoundariesTest < ActiveSupport::TestCase
  IMPACT = Rails.root.join("packs/impact")
  FORBIDDEN = /\b(ActiveRecord|ApplicationRecord|ActiveJob|ActionController|Rails|Net::HTTP|Faraday|Llm\w*)\b/

  test "IH-7: impact code references no Rails, database, network or LLM constant" do
    offenders = Dir[IMPACT.join("app/**/*.rb")].filter_map do |path|
      hits = File.readlines(path).each_with_index.filter_map do |line, i|
        next if line.lstrip.start_with?("#")

        "#{Pathname(path).relative_path_from(Rails.root)}:#{i + 1}: #{line.strip}" if line.match?(FORBIDDEN)
      end
      hits.presence
    end.flatten

    assert_empty offenders, "impact must stay pure Ruby:\n#{offenders.join("\n")}"
  end

  # The tests above run with Rails loaded, so a call such as `.blank?` would pass them.
  # Here the pack is loaded and run by a plain Ruby process with nothing else required.
  test "IH-7: the impact pack loads and assesses a point in plain Ruby, without Rails" do
    script = <<~RUBY
      dir = #{IMPACT.join("app/services").to_s.inspect}
      require File.join(dir, "impact.rb")
      Dir[File.join(dir, "impact/*.rb")].sort.each { require _1 }
      abort "Rails or ActiveSupport is loaded" if defined?(ActiveSupport) || defined?(Rails)
      fact = ->(value) { Impact::Fact.new(value: value, source: "measured") }
      point = Impact::HazardPoint.new(application: :pedestrian, vehicle_mass_kg: fact.("4000"), max_load_kg: fact.("600"),
        speed_kmh: fact.("8"), impact_angle_deg: fact.("37.5"), clearance_mm: Impact::Fact.unknown)
      barrier = Impact::Barrier.new(name: "B", application: :pedestrian, deflection_mm: 450, ratings: { 45 => 20_000, 90 => 12_000 })
      a = Impact::Rules.assess(point, [ barrier ])
      puts [ a.energy.joules, a.outcome, a.verdicts.map(&:kind) ].inspect
    RUBY
    out, err, status = Open3.capture3({ "RUBYOPT" => nil }, RbConfig.ruby, "-e", script)

    assert status.success?, "impact must run without Rails:\n#{err}"
    assert_match(/\A\[\d+, :needs_site_check, \[:check_space\]\]\n\z/, out)
  end

  test "IH-7: the impact pack declares no dependencies and enforces it strictly" do
    package = YAML.load_file(IMPACT.join("package.yml"))

    assert_equal "strict", package["enforce_dependencies"]
    assert_empty Array(package["dependencies"])
  end
end
