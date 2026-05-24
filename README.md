# Hospital Doctor Appointment - AI Voice Agent (n8n)

An n8n workflow that runs a voice AI receptionist for a hospital. Callers can book, reschedule, cancel appointments, and check doctor availability — all by voice.

## What's in this repo

- `hospital-appointment-voice-agent.json` — Importable n8n workflow.
- `schema.sql` — Postgres schema + sample data (doctors, patients, appointments).

## Architecture

```
  Caller dials Twilio number
        |
        v
  Twilio --(POST webhook)--> n8n Webhook
        |
        v
  Parse Caller Input  -->  First turn? --YES--> Initial greeting (TwiML)
        |                          |
        |                          NO
        v                          v
                              AI Agent (GPT-4o)
                                  |
                  +---------------+---------------+
                  |  Memory (per CallSid)         |
                  |  Tools:                       |
                  |   - lookup_patient            |
                  |   - list_doctors              |
                  |   - check_availability        |
                  |   - book_appointment (+SMS)   |
                  |   - cancel_appointment        |
                  +---------------+---------------+
                                  |
                                  v
                          Build TwiML Response
                                  |
                                  v
                          Twilio speaks reply
```

Each tool call re-enters the same workflow via the **Execute Workflow Trigger** node and routes through a Switch node into the matching Postgres query.

## Quick start

### 1. Prerequisites
- Self-hosted n8n (>= 1.50) or n8n Cloud
- A Twilio account with a phone number (Voice + SMS enabled)
- A Postgres database
- An OpenAI API key (GPT-4o)

### 2. Set up the database
```bash
psql "$DATABASE_URL" -f schema.sql
```

### 3. Import the workflow
1. In n8n: **Workflows -> Import from file -> select `hospital-appointment-voice-agent.json`**.
2. Open each node that says **"REPLACE_..._CREDENTIAL_ID"** and pick the matching credential:
   - OpenAI Chat Model -> your OpenAI credential
   - All `DB: ...` Postgres nodes -> your Postgres credential
   - SMS Confirmation -> your Twilio credential
3. In **SMS Confirmation**, replace the `from` field (`+1XXXXXXXXXX`) with your Twilio number.
4. Set the n8n environment variable `WEBHOOK_URL` to your public n8n URL (e.g. `https://n8n.example.com`).
5. **Activate** the workflow.

### 4. Wire up Twilio
1. In Twilio Console -> Phone Numbers -> your number.
2. Under **Voice Configuration**, set:
   - **A call comes in**: Webhook
   - URL: `https://YOUR-N8N-URL/webhook/voice-agent`
   - HTTP method: `POST`
3. Save.

### 5. Call the number
You should hear:
> "Hello, thank you for calling City General Hospital. I am your virtual appointment assistant..."

Try saying:
- "I want to book an appointment with a cardiologist next Tuesday."
- "Do you have anything available this Friday morning?"
- "Cancel my appointment, the ID is 42."

## How tool calling works (technical)

n8n's LangChain Agent supports `toolWorkflow` nodes — these expose the same workflow as a callable function. The agent passes structured arguments using `$fromAI(...)`, then the workflow re-enters via **Execute Workflow Trigger**, hits the **Tool Router** Switch node, runs the right Postgres query, and returns the result as a JSON string the agent reads.

This pattern keeps everything in **one workflow file** — no sub-workflows to maintain.

## Customization ideas

- **Multilingual**: change the `<Say language="...">` and Polly voice in TwiML; instruct the system prompt to detect language.
- **Better STT/TTS**: swap Twilio's built-in STT for OpenAI Whisper or ElevenLabs streaming TTS via `<Stream>` for lower latency.
- **Calendar sync**: add a Google Calendar node after `DB: Book Appointment` to mirror appointments to the doctor's calendar.
- **Email reminders**: schedule a cron node that runs daily and emails patients with appointments tomorrow.
- **Caller authentication**: use a 4-digit DOB check before booking under an existing patient ID.

## Cost estimate (per 5-min call, ballpark)
- Twilio Voice: ~$0.07
- Twilio Speech-to-Text: ~$0.10
- OpenAI GPT-4o: ~$0.05 (with memory window of 20)
- Twilio SMS confirmation: ~$0.008
- **Total: ~$0.22 per call**

## Limitations / things to harden before production
- No HIPAA controls — do not use with real PHI without proper agreements and encryption.
- The TwiML response uses Twilio's built-in `<Gather>` STT, which has 1-2 second latency. For natural conversation, switch to **Twilio Media Streams + ConversationRelay** or **Vapi/Retell** as the voice layer and keep n8n as the brain.
- Slot generation in `check_availability` assumes 30-minute slots, 9:00-17:30, no Sundays. Adjust per doctor if needed.
