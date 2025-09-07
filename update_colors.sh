#!/bin/bash

# Update color references in Swift files
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftBackgroundFallback/\.Thrift.backgroundFallback/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftPrimaryFallback/\.Thrift.primaryFallback/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftSecondaryFallback/\.Thrift.secondaryFallback/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftAccentFallback/\.Thrift.accentFallback/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftTextFallback/\.Thrift.textFallback/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftTertiaryFallback/\.Thrift.tertiaryFallback/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftSurfaceFallback/\.Thrift.surfaceFallback/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftDisabledFallback/\.Thrift.disabledFallback/g' {} \;

# Update original colors
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftBackground/\.Thrift.background/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftPrimary/\.Thrift.primary/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftSecondary/\.Thrift.secondary/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftAccent/\.Thrift.accent/g' {} \;
find ./ThriftHub -type f -name "*.swift" -exec sed -i '' 's/\.thriftText/\.Thrift.text/g' {} \;

echo "Color references updated successfully!" 