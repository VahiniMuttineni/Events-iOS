require 'xcodeproj'

project_path = 'App.xcodeproj'
project = Xcodeproj::Project.open(project_path)
target = project.targets.find { |t| t.name == 'App' }

puts "Removing package product dependencies..."
# Remove Swift Package Product Dependencies (e.g., Capacitor, Cordova via SPM)
target.package_product_dependencies.each do |item|
  puts "Removing #{item.display_name}"
  item.remove_from_project
end

puts "Removing package links from Frameworks build phase..."
# Remove the actual links in the "Link Binary With Libraries" phase
frameworks_phase = target.frameworks_build_phase
frameworks_phase.files.each do |build_file|
  if build_file.product_ref && build_file.product_ref.isa == 'XCSwiftPackageProductDependency'
    puts "Removing build file for #{build_file.product_ref.display_name}"
    frameworks_phase.remove_build_file(build_file)
  end
end

puts "Removing package references..."
# Remove the remote package references from the project root
project.root_object.package_references.each do |pkg|
  puts "Removing package reference: #{pkg.repositoryURL}"
  pkg.remove_from_project
end

project.save
puts "Project saved successfully."
