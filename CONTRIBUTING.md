# Contributing to Audityzer-PRO

Thank you for your interest in contributing to Audityzer-PRO! This document provides guidelines and instructions for contributing.

## Code of Conduct

Be respectful, inclusive, and professional in all interactions.

## Development Setup

### Prerequisites
- Node.js 18+ or 20+
- Docker & Docker Compose
- Git

### Local Development

1. **Clone the repository**
```bash
git clone https://github.com/rigoryanych/Audityzer-PRO.git
cd Audityzer-PRO
```

2. **Start development environment**
```bash
docker-compose up
```

3. **Access the application**
- App: http://localhost:3000
- PostgreSQL: localhost:5432
- Redis: localhost:6379

## Development Workflow

### 1. Create a Feature Branch
```bash
git checkout -b feature/your-feature-name
```

### 2. Make Your Changes
- Follow the project code style
- Write tests for new features
- Update documentation as needed

### 3. Run Tests Locally
```bash
npm test
npm run lint
```

### 4. Commit Your Changes
```bash
git add .
git commit -m "feat: add your feature description"
```

### 5. Push and Create Pull Request
```bash
git push origin feature/your-feature-name
```

## Commit Message Guidelines

Use conventional commit format:
- `feat:` for new features
- `fix:` for bug fixes
- `docs:` for documentation
- `test:` for tests
- `chore:` for maintenance

Example:
```
feat: add user authentication
fix: resolve database connection issue
```

## Pull Request Process

1. **Ensure all checks pass:**
   - ✅ Automated tests pass
   - ✅ Code quality passes
   - ✅ Security scans pass

2. **Update documentation** if applicable

3. **Request review** from maintainers

4. **Address feedback** from reviewers

5. **Merge** when approved

## Testing Requirements

All new code must include:
- Unit tests with Jest
- Integration tests if applicable
- 80%+ code coverage

Run tests:
```bash
npm test
```

## Code Quality

- Use TypeScript for type safety
- Follow ESLint rules
- Format code with Prettier
- Comment complex logic

Run linting:
```bash
npm run lint
```

## Security

- Never commit secrets or credentials
- Use .env.example for configuration templates
- Run security scans: `npm audit`
- Keep dependencies updated

## Documentation

Update the following when relevant:
- README.md
- DEPLOYMENT.md
- Inline code comments
- Architecture diagrams

## CI/CD Pipeline

Your PR will automatically:
1. Run tests (Node.js 18 & 20)
2. Check code quality (ESLint, SonarCloud)
3. Scan for security vulnerabilities
4. Validate Docker build

## Getting Help

- Check existing issues and PRs
- Review DEPLOYMENT.md for setup help
- Ask in GitHub Discussions
- Review CI/CD logs for errors

## License

By contributing, you agree that your contributions will be licensed under the same license as the project.

## Questions?

Feel free to open an issue or contact the maintainers!

Happy coding! 🚀
