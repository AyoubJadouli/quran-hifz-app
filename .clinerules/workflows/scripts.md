When automation needs to run a long command, never execute it directly in the terminal. Create a script and execute that script.
• If the script is reusable, place it in scripts/.
• Otherwise, place it in ./tmp/scripts/.

Never use set -euo pipefail in command/script that you run directly inside the VS Code terminal, because it may break the terminal environment permanently.
