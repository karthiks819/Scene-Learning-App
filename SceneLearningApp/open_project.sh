#!/bin/bash

# SceneLearningApp - Quick Launch Script
# This opens the Xcode project automatically

PROJECT_PATH="/Users/karthik.solleti/Desktop/swiftUI/SceneLearningApp/SceneLearningApp.xcodeproj"

echo "🚀 Opening SceneLearningApp in Xcode..."
echo ""

if [ -d "$PROJECT_PATH" ]; then
    open "$PROJECT_PATH"
    echo "✅ Xcode project opened successfully!"
    echo ""
    echo "📋 Next Steps:"
    echo "  1. Select a simulator (top bar in Xcode)"
    echo "  2. Press Cmd+R to run"
    echo "  3. Watch the console for scene lifecycle logs (Cmd+Shift+Y)"
    echo ""
    echo "📖 Documentation:"
    echo "  - README.md - Overview and concepts"
    echo "  - LEARNING_PATH.md - Complete learning roadmap"
    echo "  - ARCHITECTURE_GUIDE.md - Deep dive into UIScene"
else
    echo "❌ Project not found at: $PROJECT_PATH"
    exit 1
fi
