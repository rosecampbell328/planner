mkdir -p src out
for f in Shared/*.swift Widget/*.swift App/*.swift; do sed -e 's/^@main$//' -e 's/@Environment(\\.widgetFamily) private var family/var family = WidgetFamily.systemMedium/' "$f" > src/$(basename $f); done
swiftc -swift-version 5 -target arm64-apple-macos14.0 src/*.swift verify-tmp/main.swift -o vt && ./vt
