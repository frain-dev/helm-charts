#!/usr/bin/env ruby
# Assert the exact public archive and protect existing catalog entries.
require 'date'
require 'yaml'

def load_entries(path)
  YAML.safe_load(File.read(path), permitted_classes: [Date, Time], aliases: true).fetch('entries')
end

mode, path, version, digest, url, previous_path = ARGV
abort 'expected entry or addition mode' unless %w[entry addition].include?(mode)

entries = load_entries(path)
matches = entries.fetch('convoy').select { |item| item.fetch('version') == version }
abort "expected one convoy #{version} entry" unless matches.length == 1

expected = matches.first
abort "wrong digest or URL for convoy #{version}" unless expected['digest'] == digest && expected['urls'] == [url]

if mode == 'addition'
  previous = load_entries(previous_path)
  abort "refusing to replace convoy #{version}" if previous.fetch('convoy').any? { |item| item.fetch('version') == version }
  # Compare structured entries rather than the serialized order or timestamp.
  existing = entries.merge('convoy' => entries.fetch('convoy') - [expected])
  abort 'existing chart entries changed' unless previous.keys.sort == existing.keys.sort &&
    previous.all? do |name, list|
      candidate = existing.fetch(name)
      list.size == candidate.size && (list - candidate).empty? && (candidate - list).empty?
    end
end
