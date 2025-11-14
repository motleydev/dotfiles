#!/usr/bin/env zsh
# Fabric AI tool configuration

# Fabric environment
export FABRIC_CONFIG_DIR="${XDG_CONFIG_HOME:-$HOME/.config}/fabric"
export FABRIC_PATTERNS_DIR="$FABRIC_CONFIG_DIR/patterns"

# Default model settings (can be overridden in .env.local)
export FABRIC_DEFAULT_VENDOR="${FABRIC_DEFAULT_VENDOR:-Anthropic}"
export FABRIC_DEFAULT_MODEL="${FABRIC_DEFAULT_MODEL:-claude-3-5-sonnet-20241022}"

# Fabric aliases
alias fb='fabric'
alias fbp='fabric --pattern'
alias fbl='fabric --list'
alias fbs='fabric --stream'
alias fbsave='fabric --save'
alias fbupdate='fabric --update'

# Quick access to common patterns
alias fbsum='fabric --pattern summarize'
alias fbwisdom='fabric --pattern extract_wisdom'
alias fbcode='fabric --pattern explain_code'
alias fbimprove='fabric --pattern improve_writing'
alias fbsec='fabric --pattern create_security_update'

# Function to quickly apply a fabric pattern
fab() {
    if [[ -z "$1" ]]; then
        echo "Usage: fab <pattern> [input]"
        echo ""
        echo "Common patterns:"
        echo "  summarize              - Summarize content"
        echo "  extract_wisdom         - Extract key insights"
        echo "  improve_writing        - Improve text quality"
        echo "  explain_code          - Explain code snippets"
        echo "  create_summary        - Create a summary"
        echo "  analyze_claims        - Analyze claims in content"
        echo ""
        echo "Use 'fabric --list' to see all $(fabric --list 2>/dev/null | wc -l | tr -d ' ') available patterns"
        return 1
    fi
    
    local pattern="$1"
    shift
    
    if [[ -p /dev/stdin ]]; then
        # Input from pipe
        fabric --pattern "$pattern" "$@"
    elif [[ -n "$*" ]]; then
        # Input from arguments
        echo "$*" | fabric --pattern "$pattern"
    else
        # Interactive mode
        echo "Enter input (Ctrl+D when done):"
        fabric --pattern "$pattern"
    fi
}

# Function to search fabric patterns
fab_search() {
    local search_term="$1"
    if [[ -z "$search_term" ]]; then
        echo "Usage: fab_search <search_term>"
        return 1
    fi
    
    echo "Patterns matching '$search_term':"
    fabric --list | grep -i "$search_term"
}

# Function to create a new fabric pattern
fab_new() {
    local pattern_name="$1"
    if [[ -z "$pattern_name" ]]; then
        echo "Usage: fab_new <pattern_name>"
        echo "Example: fab_new analyze_todo_list"
        return 1
    fi
    
    local pattern_dir="$FABRIC_PATTERNS_DIR/$pattern_name"
    
    if [[ -d "$pattern_dir" ]]; then
        echo "Error: Pattern '$pattern_name' already exists"
        return 1
    fi
    
    mkdir -p "$pattern_dir"
    
    # Create template system.md
    cat > "$pattern_dir/system.md" << 'EOF'
# IDENTITY and PURPOSE

You are an expert at [DESCRIBE EXPERTISE]. Your role is to [DESCRIBE MAIN PURPOSE].

Take a step back and think step-by-step about how to achieve the best possible results by following the steps below.

# STEPS

1. [First step description]
2. [Second step description]
3. [Third step description]
4. [Additional steps as needed]

# OUTPUT INSTRUCTIONS

- Output in [FORMAT] format
- [Additional output requirement]
- [Additional output requirement]
- Be concise and clear
- Use bullet points where appropriate

# OUTPUT FORMAT

[Describe the exact format expected]

# EXAMPLES

[Optional: Provide 1-2 examples of expected output]

# INPUT:
EOF
    
    echo "Created new pattern: $pattern_name"
    echo "Edit pattern file: $EDITOR $pattern_dir/system.md"
    
    # Optionally open in editor
    if [[ -n "$EDITOR" ]]; then
        read -q "REPLY?Open in editor now? (y/n) "
        echo
        if [[ "$REPLY" == "y" ]]; then
            $EDITOR "$pattern_dir/system.md"
        fi
    fi
}

# Function to edit an existing pattern
fab_edit() {
    local pattern_name="$1"
    if [[ -z "$pattern_name" ]]; then
        echo "Usage: fab_edit <pattern_name>"
        echo "Use 'fab_search <term>' to find patterns"
        return 1
    fi
    
    local pattern_file="$FABRIC_PATTERNS_DIR/$pattern_name/system.md"
    
    if [[ ! -f "$pattern_file" ]]; then
        echo "Error: Pattern '$pattern_name' not found"
        echo "Use 'fabric --list' to see available patterns"
        return 1
    fi
    
    ${EDITOR:-vim} "$pattern_file"
}

# Function to copy output to clipboard (macOS)
fab_copy() {
    if [[ "$OSTYPE" == "darwin"* ]]; then
        fabric "$@" | tee >(pbcopy)
        echo -e "\n✓ Copied to clipboard"
    else
        fabric "$@"
        echo -e "\nNote: Clipboard copy only supported on macOS"
    fi
}

# Function to save fabric output
fab_save() {
    local output_file="$1"
    shift
    
    if [[ -z "$output_file" ]]; then
        echo "Usage: fab_save <output_file> <fabric_args>"
        echo "Example: fab_save summary.md --pattern summarize"
        return 1
    fi
    
    fabric "$@" | tee "$output_file"
    echo "✓ Saved to: $output_file"
}

# Load custom patterns if they exist
if [[ -d "$HOME/.config/fabric/custom_patterns" ]]; then
    export FABRIC_CUSTOM_PATTERNS_DIR="$HOME/.config/fabric/custom_patterns"
fi

# Initialize fabric on first use
if ! command -v fabric &>/dev/null; then
    echo "Fabric not found. Install with: pip install fabric-ai"
fi
