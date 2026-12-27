---
name: knowledge-articles
description: Writes, reviews and retires support articles that explain how to fix an issue or do a task, for IT staff or for customers (the employees IT supports). Use when a solved ticket or problem should be written up, or an article is out of date. Not for finding the cause (use troubleshooting) or a README for one script or package (use project-docs).
---

# Knowledge Articles

Turn a solved problem or a routine task into a short article the next person can find, trust and follow. The structure follows KCS (Knowledge-Centered Success).

## Steps
1. **🔍 Search first.** Ask whether an article already exists. If one does, update it instead of writing a second.
2. **👥 Pick the reader.** **IT** is support staff. **Customer** is an employee using a company computer, phone, app or intranet site. Not clear from the request: ask. If both need it, write two articles and link the IT one to the customer one, never the reverse.
3. **📄 Pick the template.**
   - IT, something is broken: `template-fix.md`
   - IT, a normal task: `template-how-to.md`
   - Customer, either kind: `template-customer.md`
4. **✍ Write it** from the ticket, notes or `troubleshooting` report, using the rules below. No source for the steps: draft from the vendor's documentation, link it, and mark what you couldn't check `❓`. Ask for company settings such as the approved app.
5. **🏷 Fill in the metadata** per `metadata.md`.
6. **✅ Hand over** the article, then a short list of what is missing, untested or needs a screenshot.

## Rules
1. **🔎 Use the reader's words.** The title and symptom say what people see and search for, with the exact error text.
2. **1️⃣ One problem or task per article.** Same symptom, different fix: separate articles, linked to each other.
3. **👣 Steps people can follow.** Numbered, one action each, starting with a verb. Say where before what: "In **Settings**, select **Accounts**." End with what the reader should see. Commands get a `run-markers` label.
4. **🚦 Verified means someone ran it.** Set Verified only when told who followed the written steps and when. Test customer steps on a standard account, not an admin one. A step still missing: Draft. Complete but untested: Not verified.
5. **🩹 Say when it's a workaround.** No permanent fix yet: set Fix level to Workaround only and link the problem ticket.
6. **🙋 Customer articles stay simple.** No admin steps, server names, ticket numbers or links customers can't open. Explain or avoid IT terms. Say when to stop and contact the service desk.
7. **🛑 No member data, names, passwords or keys,** including in screenshots and ticket quotes (`phi-safety`).
8. **📌 One official copy.** Other places link to it. A script's own details stay in its README.
9. **🗄 Retire, don't delete.** Set Retired, say what replaces it, and leave deletion to the company's retention rules.

## Example
Ticket: "User's VPN died again after lunch, fixed it."
🛑 Title "VPN issue". Body: "Reset the adapter and it should work."
✅ Title "VPN drops after sleep: error 809". Symptom, numbered steps and the check are filled in. Status is Draft, Cause says "Not known", and the hand-over asks: "Which adapter setting did you change, and has anyone repeated it?"

## Reviewing an article
Check that it still applies, that someone can still follow every step, and that it meets the rules above. Update **Last verified** only if the steps were run again, not because the text was read.

## Guardrails
- 🛑 Never invent a step, menu name, version, cause or date to fill a gap. Write `❓` and ask.
- 🛑 Don't publish or send an article. The user does that.
- Ask before writing up a fix that turns off a security control, and never put one in a customer article.
- Page layout, publishing and converting old documents are a separate job.
