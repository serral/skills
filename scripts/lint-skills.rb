#!/usr/bin/env ruby
# Copied from ~/.agents/scripts/lint-skills.rb on 2026-12-08. Keep in sync with that file.
# Lints every skills/*/SKILL.md against the Agent Skills specification
# (rules from https://agentskills.io/specification).
#
# All skills (hard rules): frontmatter between --- lines parses as YAML;
#   name is 1-64 chars, lowercase a-z0-9 with single hyphens, equals the
#   directory name; description is a non-empty string of at most 1024 chars.
# Own skills (dir starts with "s-", or listed in OWNED_EXTRA): also allowed
#   keys only (name description license compatibility metadata allowed-tools),
#   license present, compatibility string of 1-500 chars, metadata a Hash of
#   String => String, description starts with "serral-skill:", at most 500 lines.
# Third-party skills get only the hard rules (their copies are managed upstream).
#
# Usage: ruby scripts/lint-skills.rb [SKILLS_DIR]   (default: skills/)
# Exit status: 1 if any skill fails, else 0.
require "yaml"

OWNED_EXTRA = %w[opnsense-api].freeze
ALLOWED_KEYS = %w[name description license compatibility metadata allowed-tools].freeze
NAME_RE = /\A[a-z0-9]+(-[a-z0-9]+)*\z/

if ARGV.include?("-h") || ARGV.include?("--help")
  puts "Usage: ruby scripts/lint-skills.rb [SKILLS_DIR]"
  puts "Checks each SKILLS_DIR/*/SKILL.md against https://agentskills.io/specification."
  puts "SKILLS_DIR defaults to skills/ in the repo root. Exit 1 if any skill fails."
  exit 0
end

def lint(dir, path)
  errs = []
  text = File.read(path, encoding: "UTF-8")
  lines = text.lines
  close = lines.each_index.find { |i| i > 0 && lines[i].rstrip == "---" }
  return ["frontmatter must start with a --- line"] unless lines.first&.rstrip == "---"
  return ["frontmatter has no closing --- line"] unless close
  begin
    fm = YAML.safe_load(lines[1...close].join)
  rescue Psych::Exception => e # syntax errors and disallowed types (e.g. dates)
    return ["frontmatter YAML error: #{e.message.lines.first.strip}"]
  end
  return ["frontmatter is not a mapping"] unless fm.is_a?(Hash)

  own = dir.start_with?("s-") || OWNED_EXTRA.include?(dir)
  name = fm["name"]
  if !name.is_a?(String) || name.empty? then errs << "name missing or not a string"
  else
    errs << "name longer than 64 chars" if name.length > 64
    errs << "name #{name.inspect} is not lowercase a-z0-9 with single hyphens" unless name.match?(NAME_RE)
    errs << "name #{name.inspect} does not equal directory name" unless name == dir
  end
  desc = fm["description"]
  if !desc.is_a?(String) || desc.strip.empty? then errs << "description missing, empty or not a string"
  else
    errs << "description longer than 1024 chars (#{desc.length})" if desc.length > 1024
  end
  return errs unless own

  extra = fm.keys.map(&:to_s) - ALLOWED_KEYS
  errs << "unknown frontmatter keys: #{extra.join(', ')}" unless extra.empty?
  errs << "license missing" unless fm.key?("license")
  if fm.key?("compatibility")
    c = fm["compatibility"]
    errs << "compatibility must be a string of 1-500 chars" unless c.is_a?(String) && (1..500).cover?(c.length)
  end
  if fm.key?("metadata")
    m = fm["metadata"]
    ok = m.is_a?(Hash) && m.all? { |k, v| k.is_a?(String) && v.is_a?(String) }
    errs << "metadata must be a mapping of strings to strings" unless ok
  end
  errs << "description must start with \"serral-skill:\"" if desc.is_a?(String) && !desc.start_with?("serral-skill:")
  errs << "SKILL.md has #{lines.length} lines (max 500)" if lines.length > 500
  errs
end

root = ARGV.first || File.join(File.expand_path("..", __dir__), "skills")
files = Dir.glob(File.join(root, "*", "SKILL.md")).sort
failed = 0
files.each do |path|
  dir = File.basename(File.dirname(path))
  errs = lint(dir, path)
  if errs.empty? then puts "OK   #{dir}"
  else
    failed += 1
    errs.each { |e| puts "FAIL #{dir}: #{e}" }
  end
end
puts "#{files.length} skills, #{failed} failed"
exit(failed.zero? ? 0 : 1)
