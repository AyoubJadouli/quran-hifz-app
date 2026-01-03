# 🚀 Getting Started with Quran Hifz App & Cline

This guide will get you up and running in 10 minutes.

## ✅ Prerequisites Checklist

Before starting, ensure you have:

- [ ] **VS Code** installed
- [ ] **Cline extension** installed in VS Code
- [ ] **Flutter** 3.16+ installed (`flutter --version`)
- [ ] **Dart** 3.2+ (comes with Flutter)
- [ ] **Python** 3.11+ (for backend) (`python --version`)
- [ ] **Git** configured
- [ ] **Android Studio** or **Xcode** (for mobile development)

## 📦 Step 1: Project Setup

```bash
# Extract or clone the project
cd quran-hifz-app

# Verify structure
ls -la
# Should see: .clinerules/, memory-bank/, apps/, services/, etc.

# Install Flutter dependencies
cd apps/mobile
flutter pub get
cd ../..

# Install Python dependencies (backend)
cd services/api
pip install -r requirements.txt
cd ../..
```

## 🤖 Step 2: Initialize Cline

### Option A: Using Custom Instructions (Recommended)

1. Open VS Code
2. Open Cline extension (click Cline icon in sidebar)
3. Click settings ⚙️ (bottom of Cline panel)
4. Find "Custom Instructions"
5. Paste contents from `.clinerules/memory-bank.md`
6. Save

### Option B: Using Project Rules (Automatic)

Cline automatically loads `.clinerules/` files when project is open!

**Just open the project in VS Code** - that's it!

## 🎯 Step 3: First Conversation

Open Cline chat and type:

```
follow your custom instructions
```

Cline will:
1. ✅ Load all `.clinerules` files
2. ✅ Read entire Memory Bank
3. ✅ Confirm understanding of project
4. ✅ Show current status from `progress.md`

**Expected response:**
```
I understand the project context:
- Building: Quran Memorization App (Hifz through Passive Listening)
- Architecture: Clean Architecture (Flutter + FastAPI)
- Current Phase: [from progress.md]
- Key Constraints: Ayah atomicity, background playback critical

What would you like to work on?
```

## 🛠️ Step 4: Try a Workflow

Let's create your first feature:

```
/create-feature.md
```

Cline will guide you through creating a feature with proper structure!

Or run the test suite:

```
/run-tests.md
```

## 📚 Step 5: Understand the Structure

### Critical Files to Know

**For Development:**
```
.clinerules/flutter-architecture.md  # Architecture rules
.clinerules/native-code.md          # Kotlin/Swift patterns
.clinerules/testing-standards.md    # Testing requirements
```

**For Context:**
```
memory-bank/projectbrief.md         # What we're building
memory-bank/activeContext.md        # Current work
memory-bank/progress.md             # Status & milestones
```

**For Automation:**
```
.clinerules/workflows/create-feature.md  # New features
.clinerules/workflows/run-tests.md       # Testing
.clinerules/workflows/update-docs.md     # Documentation
```

## 🎮 Common Commands

### Starting Work
```
follow your custom instructions
```

### Creating Features
```
/create-feature.md
```

### Running Tests
```
/run-tests.md
```

### Updating Docs
```
/update-docs.md
```
OR
```
update memory bank
```

### Getting Help
```
Explain the Clean Architecture pattern we're using
```

```
Show me how to implement nested repetition
```

```
What's the best way to handle audio effects?
```

## 🔧 Development Workflow

### Typical Development Session

1. **Start Cline**
   ```
   follow your custom instructions
   ```

2. **Plan Feature** (Plan Mode)
   ```
   I want to add audio room effects. What's the approach?
   ```

3. **Implement** (Act Mode)
   ```
   /create-feature.md
   ```
   Then implement following Cline's guidance

4. **Test**
   ```
   /run-tests.md
   ```

5. **Update Docs**
   ```
   update memory bank
   ```

6. **Commit**
   ```bash
   git add .
   git commit -m "feat: add audio room effects"
   ```

## 🐛 Troubleshooting

### Cline Not Loading Rules

**Problem:** Cline doesn't seem to know project context

**Solution:**
```
follow your custom instructions
```

If still not working:
1. Check `.clinerules/` folder exists
2. Verify files are `.md` format
3. Restart VS Code

### Memory Bank Not Found

**Problem:** Cline says "memory bank files not found"

**Solution:**
```bash
ls -la memory-bank/
# Should show: projectbrief.md, productContext.md, etc.
```

If missing, files may not have been extracted properly.

### Flutter Issues

**Problem:** `flutter pub get` fails

**Solution:**
```bash
# Check Flutter installation
flutter doctor

# Clean and retry
flutter clean
flutter pub get
```

## 📖 Next Steps

### Learn the Architecture
```
open .clinerules/flutter-architecture.md
```

Read about:
- Clean Architecture layers
- Domain purity (no Flutter in domain!)
- Failure handling with Either
- Testing requirements

### Review Memory Bank
```
open memory-bank/projectbrief.md
```

Understand:
- Core objective (passive learning)
- Key features required
- Technical constraints
- Success metrics

### Explore Workflows
```
ls .clinerules/workflows/
```

Available automations:
- `create-feature.md` - Scaffold new features
- `run-tests.md` - Test suite automation
- `update-docs.md` - Documentation sync

## 🎯 First Task Suggestions

### Easy (Learn the System)
```
/run-tests.md
```
Get familiar with test output

### Medium (Create Something)
```
/create-feature.md
```
Create a simple domain entity

### Advanced (Full Feature)
```
Let's implement the speed control feature for playback
```
Cline will guide you through the full stack!

## 💡 Pro Tips

1. **Always start sessions with:**
   ```
   follow your custom instructions
   ```

2. **Use workflows** for repetitive tasks - they're battle-tested

3. **Let Cline update Memory Bank** - it knows what changed

4. **Read the rules files** - they contain hard-won wisdom

5. **Test as you go** - Cline enforces 70%+ coverage for a reason

6. **Trust the architecture** - Clean Architecture separation prevents bugs

## 🆘 Getting Help

**In Cline:**
```
Explain how [feature] should be implemented
```

```
What does .clinerules/flutter-architecture.md say about [topic]?
```

```
Review memory-bank/systemPatterns.md for [pattern]
```

**Documentation:**
- Project README: `README.md`
- Cline Docs: https://docs.cline.bot
- Memory Bank Guide: https://docs.cline.bot/features/cline-memory-bank

## ✅ Verification Checklist

You're ready when:

- [ ] Cline loads successfully
- [ ] `follow your custom instructions` works
- [ ] Cline shows project context
- [ ] Workflows accessible (`/create-feature.md` etc.)
- [ ] Memory Bank files readable
- [ ] Flutter dependencies installed
- [ ] Tests run successfully

## 🎉 You're Ready!

Start with:
```
follow your custom instructions

Let's review the current project status and plan next steps
```

Cline will guide you from here!

---

**Remember:** Cline is your AI pair programmer. Ask questions, try workflows, and let it help you build!
