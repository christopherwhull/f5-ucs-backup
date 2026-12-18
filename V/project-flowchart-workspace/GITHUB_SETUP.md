# GitHub Setup Instructions

The `project-flowchart` skill is ready to push to GitHub. Here's how to set it up:

## Prerequisites

1. GitHub account with git configured locally
2. Personal Access Token (PAT) for authentication
   - Go to GitHub → Settings → Developer settings → Personal access tokens
   - Create token with `repo` scope
   - Copy the token (you'll need it once)

## Option 1: Create New Repository (Recommended)

```bash
cd project-flowchart-workspace/project-flowchart

# Set remote
git remote add origin https://github.com/YOUR_USERNAME/project-flowchart.git

# Rename branch if needed (GitHub defaults to 'main', we're on 'master')
git branch -M master main

# Push
git push -u origin main
```

Replace `YOUR_USERNAME` with your GitHub username.

When prompted for password, use your Personal Access Token.

## Option 2: Push to Existing Repository

```bash
cd project-flowchart-workspace/project-flowchart

# Set remote to existing repo
git remote add origin https://github.com/YOUR_USERNAME/EXISTING_REPO.git

# Push
git push -u origin master
```

## GitHub Repository Setup (via web)

Recommended settings for the project-flowchart repo:

1. **Repository Settings**
   - Visibility: Public
   - Description: "ITIL 4-aligned project governance flowcharts and planning skill for Claude"
   - Topics: `claude`, `skill`, `project-management`, `governance`, `itil`
   - Add `.gitignore`: Python
   - Add `LICENSE`: MIT (recommended for open-source skills)

2. **Branches**
   - Set `main` as default branch
   - Enable branch protection for `main` (optional)

3. **Issues & Discussions** (optional)
   - Enable Issues for bug reports
   - Enable Discussions for feature requests

4. **Code Security**
   - Enable Dependabot (for dependencies if any)

## First Push

```bash
cd project-flowchart-workspace/project-flowchart

# Verify remote is set
git remote -v

# Push
git push -u origin main
```

## After Push

Once pushed to GitHub:

1. Update README.md with repository URL:
   ```markdown
   ## Repository
   https://github.com/YOUR_USERNAME/project-flowchart
   ```

2. Update SKILL.md with repository link

3. Consider adding GitHub Actions CI/CD:
   - Markdown linting for documentation
   - Skill validation on PR

## Managing the Skill

### Pull Updates
```bash
cd project-flowchart-workspace/project-flowchart
git pull origin main
```

### Create Feature Branch
```bash
git checkout -b feature/your-feature-name
# Make changes...
git add -A
git commit -m "feat: add new feature"
git push -u origin feature/your-feature-name
# Create Pull Request on GitHub
```

### Create Release
```bash
# Tag a version
git tag -a v1.0.0 -m "Release v1.0.0: Initial release"
git push origin v1.0.0
```

## Authenticating with GitHub

### Using Personal Access Token

When prompted for password after `git push`:
- Username: your GitHub username
- Password: your Personal Access Token (not your actual password)

### Store Credentials (Optional)

To avoid entering credentials repeatedly:

**Windows (Git Credential Manager):**
```bash
git config --global credential.helper manager-core
```

**macOS (Keychain):**
```bash
git config --global credential.helper osxkeychain
```

After configuring, the first push will prompt for credentials, then they'll be stored.

## Troubleshooting

### "fatal: remote origin already exists"
```bash
git remote remove origin
git remote add origin https://github.com/YOUR_USERNAME/project-flowchart.git
```

### "Authentication failed"
- Verify Personal Access Token is correct
- Check token hasn't expired
- Ensure token has `repo` scope

### "Branch 'master' set up to track remote 'origin/master'"
GitHub defaults to `main`, but we're on `master`. Either:
- Rename locally: `git branch -M master main`
- Or keep master and configure remote tracking

## Next Steps

1. Push to GitHub
2. Share the repository URL with your team
3. Document in Claude.ai settings where teammates can access the skill
4. Consider creating a GitHub Pages site for skill documentation

---

Need help? Check the [GitHub documentation](https://docs.github.com/en) or reply to this setup guide.
