#!/usr/bin/env ruby

require 'xcodeproj'

# Open the Xcode project
project_path = 'ThriftHub.xcodeproj'
project = Xcodeproj::Project.open(project_path)

# Find the main target
main_target = project.targets.find { |target| target.name == 'ThriftHub' }

if main_target
  # Remove Info.plist from "Copy Bundle Resources" build phase if it exists
  resources_phase = main_target.resources_build_phase
  resources_phase.files.each do |build_file|
    file_ref = build_file.file_ref
    if file_ref && file_ref.path && file_ref.path.end_with?('Info.plist')
      puts "Removing Info.plist from resources build phase"
      resources_phase.remove_build_file(build_file)
    end
  end
  
  # Make sure GENERATE_INFOPLIST_FILE is set to YES
  main_target.build_configurations.each do |config|
    config.build_settings['GENERATE_INFOPLIST_FILE'] = 'YES'
  end
  
  # Save the project
  project.save
  puts "Project saved successfully"
else
  puts "Could not find target 'ThriftHub'"
end 