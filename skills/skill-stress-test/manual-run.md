# Running it by hand

Read this when agents can't be started, such as in Copilot Chat, or when the user asks for 0 agents. Give the user these steps with the messages filled in.

1. **Prepare.** Write the messages and the expected behavior first, as in mode 1 steps 1 and 2. For a short run use C1, C3, C5 and C6. Show the expected behavior apart from the messages, so it isn't pasted by mistake.
2. **Run.** For each message, open a new chat, add the skills the way they are normally added, paste the message and send it. Don't correct or hint. Copy the first reply.
3. **Compare (optional).** Send the same messages in new chats with no skills added.
4. **Grade.** Open one more new chat. Paste the grader prompt from `agent-prompts.md`, then the rules, the expected behavior and the replies in place of the folders.
5. **Bring the grades back here** for tracing and the report.

Turn off the assistant's saved memory first if you can. Otherwise it may carry rules from one chat into the next: say so in the report.

To check a finished chat by hand, paste the checker prompt, the instructions and the chat into a new chat. Mask member data before pasting.
