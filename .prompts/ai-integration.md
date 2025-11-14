# AI Integration Prompts

## Using AI with Dotfiles

This guide helps you work effectively with AI assistants (like Claude, ChatGPT, or GitHub Copilot) when maintaining and extending your dotfiles.

## Providing Context to AI

### Initial Context
When starting a conversation about dotfiles modifications:

```
I have a dotfiles system with the following structure:
- Shell: ZSH with Oh-My-ZSH
- Tools: ASDF for versions, Docker for databases
- Organization: Modular config files in shell/zsh/config/
- Principles: Fast startup, security first, cross-platform

I need help with: [specific task]
```

### Reference Relevant Prompts
```
Please follow the guidelines in .prompts/component-prompts/[component].md
The reasoning and patterns are documented there.
```

## Effective Prompting Strategies

### 1. Be Specific About Requirements
❌ "Add a new tool"
✅ "Add support for the Rust toolchain including cargo configuration, shell completions, and project templates"

### 2. Provide Current State
```
Current configuration:
- File: shell/zsh/config/tools.zsh
- Contains: Docker, Kubernetes, Terraform configs
- Performance: Shell starts in 180ms

I want to add: AWS CLI v2 with SSO support
Constraints: Keep startup under 200ms
```

### 3. Ask for Reasoning
```
For each suggestion, please explain:
1. Why this approach was chosen
2. Performance implications
3. Security considerations
4. Cross-platform compatibility
```

## Common AI Tasks

### Code Review
```
Review this shell function for:
- Performance issues
- Security problems
- Error handling
- Cross-platform compatibility
- Best practices

[paste function]
```

### Optimization
```
This function is slow. Profile and optimize it while maintaining functionality:
[paste function]

Current execution time: Xms
Target: Under Yms
```

### Debugging
```
This script fails with error: [error message]
Environment: macOS 13, ZSH 5.9
When: During [specific operation]
Expected: [what should happen]

[paste relevant code]
```

### Creating New Components
```
Create a new init script following the template in .prompts/extension-templates/new-init-script.md

Purpose: Set up Python development environment
Requirements:
- Install pyenv
- Configure virtual environments
- Set up linting tools
- Add helper functions
```

## Prompt Templates

### Adding a Feature
```
Following the dotfiles principles in .prompts/system-design.md:

Add [feature description] with these requirements:
- Must work on macOS and Linux
- Should have minimal performance impact
- Include error handling
- Provide user feedback
- Be idempotent

Current relevant files:
[list files that might be affected]
```

### Fixing an Issue
```
Issue: [describe problem]
Symptoms: [what happens]
Expected: [what should happen]
Environment: [OS, shell version, relevant tools]

Relevant files:
[paste file contents or paths]

Please diagnose and provide a fix that:
1. Solves the immediate problem
2. Prevents similar issues
3. Maintains compatibility
4. Includes tests
```

### Performance Optimization
```
Goal: Optimize shell startup time

Current metrics:
- Total startup: Xms
- Slowest operations: [list from profiling]

Constraints:
- Maintain all functionality
- Keep lazy loading where appropriate
- Don't break cross-platform compatibility

Please analyze and optimize:
[paste relevant configurations]
```

## Working with AI Code Suggestions

### Reviewing AI Output
Always check AI-generated code for:

1. **Security Issues**
   - Hardcoded secrets
   - Unsafe file permissions
   - Command injection risks

2. **Performance Impact**
   - Synchronous network calls
   - Repeated expensive operations
   - Missing caching

3. **Error Handling**
   - Unhandled edge cases
   - Poor error messages
   - Missing cleanup

4. **Style Consistency**
   - Naming conventions
   - Comment format
   - Function structure

### Testing AI Suggestions
```bash
# 1. Syntax check
shellcheck suggested-script.sh
zsh -n suggested-script.sh

# 2. Isolated test
docker run -it -v $PWD:/test ubuntu:latest
# Test in container

# 3. Performance test
time zsh -i -c "source suggested-config.zsh; exit"

# 4. Cross-platform test
# Test on both macOS and Linux
```

## AI Prompt Library

### Shell Function Generator
```
Create a ZSH function that:
- Name: [function-name]
- Purpose: [what it does]
- Input: [expected arguments]
- Output: [what it returns/prints]
- Error cases: [what could go wrong]

Follow the template in .prompts/extension-templates/new-function.md
Include: help text, argument parsing, error handling, and examples
```

### Configuration Analyzer
```
Analyze this configuration for:
1. Security vulnerabilities
2. Performance bottlenecks
3. Cross-platform issues
4. Redundancies
5. Missing error handling

[paste configuration]

Suggest improvements with reasoning for each.
```

### Troubleshooting Assistant
```
Help debug this issue:

Error: [exact error message]
Context: [when it happens]
System: [environment details]

I've tried:
1. [what you attempted]
2. [results]

Relevant logs:
[paste logs]

Please provide:
1. Root cause analysis
2. Step-by-step debugging process
3. Multiple solution approaches
4. Prevention strategies
```

## Best Practices for AI Collaboration

### 1. Iterative Refinement
Start with basic requirements, then refine:
- "Create a backup function"
- "Add progress indication"
- "Handle permission errors"
- "Add dry-run mode"

### 2. Maintain Context
Keep conversation focused on one component at a time. Reference previous decisions and patterns.

### 3. Verify Understanding
Ask AI to explain its approach before implementing. Ensure it understands your constraints.

### 4. Document AI Contributions
```bash
# Function created with AI assistance
# Prompt: [what you asked for]
# Modifications: [what you changed]
# Date: YYYY-MM-DD
```

### 5. Learn from AI Suggestions
Even if you don't use the exact code, AI can introduce new patterns, tools, or approaches you hadn't considered.

## Example Conversation

**Human**: I need to add automatic Node.js project detection that sets up the right npm registry based on whether it's a work or personal project.

**AI**: I'll help you create an automatic Node.js project detection system. Based on your dotfiles structure and principles, here's my approach:

[Shows reasoning about checking git remotes, reading package.json, setting registry]

**Human**: Good approach, but it needs to be faster and handle offline scenarios.

**AI**: You're right. Let me optimize with caching and offline handling:

[Shows improved version with caching and offline fallback]

## Remember

- AI is a tool to augment your decisions, not replace them
- Always understand code before adding it to your dotfiles
- Test thoroughly in isolated environments
- Keep security and performance as top priorities
- Document why AI suggestions were accepted or modified
