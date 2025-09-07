#!/usr/bin/env ruby

require 'xcodeproj'

project_path = 'ThriftHub.xcodeproj'
project = Xcodeproj::Project.open(project_path)

target = project.targets.find { |t| t.name == 'ThriftHub' }

if target.nil?
  puts "Target 'ThriftHub' not found"
  exit 1
end

# Find all Info.plist files in resources build phase
resources_phase = target.build_phases.find { |phase| phase.isa == 'PBXResourcesBuildPhase' }
plist_files = []

resources_phase.files.each do |build_file|
  if build_file.display_name && build_file.display_name.include?('Info.plist')
    plist_files << build_file
  end
end

if plist_files.empty?
  puts "No Info.plist files found in resources build phase"
else
  puts "Found #{plist_files.count} Info.plist references in resources build phase"
  
  # Remove all Info.plist files from resources
  plist_files.each do |file|
    resources_phase.remove_build_file(file)
    puts "Removed #{file.display_name}"
  end
  
  # Save the project
  project.save
  puts "Project saved successfully"
end

# List all files in resources phase after changes
puts "\nFiles in resources build phase after changes:"
resources_phase.files.each do |build_file|
  puts "- #{build_file.display_name}" if build_file.display_name
end
