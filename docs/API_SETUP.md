# Enable the live AI coach

1. Sign in or create an account at [OpenAI Platform](https://platform.openai.com/).
2. Open the API organization's [billing overview](https://platform.openai.com/settings/organization/billing/overview). API billing is separate from a ChatGPT subscription. Add a payment method and API credit if needed. Current prepaid minimum is $5; review auto-reload, which is enabled by default during setup, and turn it off if you do not want automatic purchases. Complete purchases yourself.
3. Open [API keys](https://platform.openai.com/api-keys), create a project key, and save it securely. The full secret is shown only at creation. Do not paste it into this chat or the repository.
4. In PowerShell, go to the StackBridge repository and run:

   ```powershell
   ./scripts/start.ps1 -WithAI -Port 4001
   ```

5. Paste the key into the hidden prompt and press Enter. The prompt does not echo it. The launcher passes it to the server's environment and removes it from the launcher environment on exit; it does not write it to disk. Port 4001 avoids the existing offline preview on port 4000.

   If the hidden prompt shows only one masked character after Ctrl+V, that console may have inserted a control character instead of pasting. Copy only the full secret key (including its prefix), then run the following yourself. It reads the clipboard directly into the server's environment without displaying or saving its contents:

   ```powershell
   ./scripts/start.ps1 -KeyFromClipboard -Port 4001
   ```

   Copy the key before running that command; copying the command itself would replace the key in your clipboard. After the server starts, replace the clipboard contents with ordinary text.
6. Open [the AI-enabled app](http://127.0.0.1:4001), select Live AI coach, and ask for an exercise. Wait for **Live AI response · review before applying**. An offline/error label does not prove a successful LLM call.

The configured default model is `gpt-4.1-mini`. If unavailable to your project, select a compatible Chat Completions model by setting `OPENAI_MODEL` in the same terminal before starting. Avoid showing the terminal or clipboard when recording credentials.

If the app falls back, check billing credit (which can take a few minutes to activate), project/model access, API-key permissions, and internet connectivity. It intentionally hides raw provider errors to avoid leaking sensitive details. The OpenAI dashboard shows usage and key management.

Official references: [developer quickstart](https://developers.openai.com/api/docs/quickstart), [separate API billing](https://help.openai.com/en/articles/9039756-managing-billing-for-chatgpt-and-the-api-platform), [prepaid billing](https://help.openai.com/en/articles/8264644-setting-up-and-managing-prepaid-api-billing), [API-key management](https://help.openai.com/en/articles/4936850-where-do-i-find-my-openai-api-key).

For deeper API setup support inside Codex, the optional OpenAI Developers plugin is also available.
