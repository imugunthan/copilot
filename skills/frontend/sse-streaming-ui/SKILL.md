---
name: sse-streaming-ui
description: Use for chat drawers and job progress that stream over server-sent events.
---
# Streaming UI

```ts
// src/lib/sse.ts usage
const stop = openStream(`/sessions/${sessionId}/stream`, {
  token: (d) => appendToDraft(d.text),
  options: (d) => setOptions(d.choices),
  decision: () => qc.invalidateQueries({ queryKey: qk.decisions(sessionId) }),
  done: () => { commitDraft(); setStreaming(false); },
  error: (d) => showToast({ tone: 'danger', title: d.title }),
});
```

## Rules

- `openStream` uses `EventSource` with credentials, reconnects with `Last-Event-ID`, and closes on unmount.
- The draft assistant message lives in component state; it goes to the query cache only on `done`.
- Option buttons are disabled while a turn is sending; the free-text box stays available.
- Job progress: `useJobProgress(jobId)` shows a live dot and percentage on the item, a toast with a link on `done`.
- Respect `prefers-reduced-motion` for typing animations.
- Test with MSW's SSE support: positive (tokens then done), negative (error event, dropped connection), affected (decision event refreshes the decision log).
