# Setting Up Documentation Enforcement

This guide explains how to set up the strict documentation requirements for Continuity.

---

## What's Being Enforced

Every feature requires:
1. **Module documentation** (`@moduledoc`) for all modules
2. **Function documentation** (`@doc`) for all public functions
3. **Type specifications** (`@spec`) for all public functions
4. **Examples** in documentation for complex functions
5. **No warnings** during `mix docs` generation

---

## Setup Instructions

### Option 1: Automatic Setup (Recommended)

Run this command from the project root:

```bash
# Make the git hook executable
chmod +x .githooks/pre-commit

# Configure git to use the .githooks directory
git config core.hooksPath .githooks
```

**That's it!** Now every commit will run all checks automatically.

### Option 2: Manual Setup

If Option 1 doesn't work for your system:

```bash
# Copy the pre-commit hook to git's hooks directory
cp .githooks/pre-commit .git/hooks/pre-commit

# Make it executable
chmod +x .git/hooks/pre-commit
```

---

## What Happens When You Commit

The pre-commit hook runs **5 checks automatically**:

```
1. ✓ Code compilation (with warnings treated as errors)
2. ✓ Code formatting (must pass mix format)
3. ✓ Tests (all tests must pass)
4. ✓ Documentation generation (mix docs)
5. ✓ No documentation warnings
```

If **any check fails**, your commit is rejected until you fix it.

---

## Workflow Examples

### Example 1: Missing Documentation

```bash
$ git commit -m "Add user model"

→ Checking code compilation... ✓
→ Checking code formatting... ✓
→ Running tests... ✓
→ Generating and validating documentation...
✗ Documentation generation failed

This usually means missing @doc or @moduledoc
See DOCUMENTATION_STANDARDS.md for requirements
```

**Fix:** Add `@moduledoc` and `@doc` to your code. See [DOCUMENTATION_STANDARDS.md](docs/DOCUMENTATION_STANDARDS.md)

```bash
$ git add lib/continuity/user.ex
$ git commit -m "Add user model"

→ All pre-commit checks passed! ✓
```

### Example 2: Test Failure

```bash
$ git commit -m "Add new feature"

→ Checking code compilation... ✓
→ Checking code formatting... ✓
→ Running tests...
✗ Tests failed
```

**Fix:** Fix your tests, then commit again.

### Example 3: All Checks Pass

```bash
$ git commit -m "Add project CRUD"

→ Checking code compilation... ✓
→ Checking code formatting... ✓
→ Running tests... ✓
→ Generating and validating documentation... ✓
→ Checking for documentation warnings... ✓

✓ All pre-commit checks passed!
Documentation requirements met. Ready to commit.
```

---

## Bypassing the Hook (Not Recommended)

If you absolutely need to skip the hook:

```bash
git commit --no-verify -m "Skip checks (emergency only)"
```

**DO NOT USE THIS FOR NORMAL DEVELOPMENT!**

---

## Manual Checks

You can run the checks manually anytime:

```bash
# Format code
mix format

# Compile with warnings as errors
mix compile --warnings-as-errors

# Run tests
mix test

# Generate documentation
mix docs

# View documentation
open doc/index.html
```

Or use the convenience alias:

```bash
# Runs all checks (same as pre-commit hook)
mix precommit
```

---

## Troubleshooting

### "Hook not running when I commit"

Make sure the hook is executable:
```bash
chmod +x .githooks/pre-commit
chmod +x .git/hooks/pre-commit
```

Verify git is configured correctly:
```bash
git config core.hooksPath
# Should output: .githooks
```

### "Documentation generation fails"

This usually means missing documentation:

1. Run `mix compile` to see the warnings
2. Check [DOCUMENTATION_STANDARDS.md](docs/DOCUMENTATION_STANDARDS.md) for examples
3. Add `@moduledoc` and `@doc` to your code
4. Run `mix docs` to verify
5. Try committing again

### "Tests pass locally but fail in hook"

The hook runs with fresh database:
```bash
mix test  # Creates clean DB each time
```

If tests pass in hook but fail in IDE, you may have:
- Test data pollution
- Order-dependent tests
- Missing seeds

Fix by running: `mix ecto.reset && mix test`

---

## For Rails Developers

This is similar to Rails' pre-commit hooks but enforces documentation as a **first-class requirement**.

In Rails, you might use:
```bash
# Rails pre-commit
bundle exec rubocop
bundle exec rspec
```

In Elixir/Phoenix:
```bash
# Continuity pre-commit
mix compile --warnings-as-errors
mix test
mix docs  # <- NEW! Required in Elixir
```

The key difference: **Documentation is enforced at commit time**, not just as optional best practice.

---

## Why This Matters

✅ **For You (Learning Elixir):**
- Forces you to think about code clarity
- ExDoc examples show your code in action
- Better understanding when you review later

✅ **For Maintainability:**
- Code is self-documenting
- Future developers (including you!) understand intent
- New team members can learn from docs

✅ **For Quality:**
- Encourages thoughtful API design
- Catches incomplete features early
- Makes code reviews easier

---

## Commands Reference

```bash
# Setup (one-time)
git config core.hooksPath .githooks
chmod +x .githooks/pre-commit

# Manual checks
mix format
mix compile --warnings-as-errors
mix test
mix docs

# View docs
open doc/index.html

# Commit with all checks
git commit -m "Your message"

# Skip checks (emergency only - don't use!)
git commit --no-verify -m "Skip checks"
```

---

## Documentation Examples

See [DOCUMENTATION_STANDARDS.md](docs/DOCUMENTATION_STANDARDS.md) for complete examples:

- Module documentation template
- Function documentation patterns
- Changeset documentation
- Schema documentation
- Context module examples
- Common mistakes and fixes

---

## Next Steps

1. **Run the setup command:**
   ```bash
   git config core.hooksPath .githooks
   chmod +x .githooks/pre-commit
   ```

2. **Try your first commit:**
   ```bash
   git add .
   git commit -m "Setup documentation enforcement"
   ```

3. **Watch the checks run!** 🚀

4. **Read the documentation standards:**
   ```bash
   open docs/DOCUMENTATION_STANDARDS.md
   # or
   cat docs/DOCUMENTATION_STANDARDS.md
   ```

---

## Questions?

- **"How do I document a function?"** → See [DOCUMENTATION_STANDARDS.md](docs/DOCUMENTATION_STANDARDS.md)
- **"What goes in @moduledoc?"** → See examples in DOCUMENTATION_STANDARDS.md
- **"How do I write good examples?"** → Check the "Pattern" sections
- **"What if my function is too complex to document?"** → It's probably too complex to use!

---

**Remember:** Documentation is not a chore—it's how you communicate your code to future you and your teammates!

