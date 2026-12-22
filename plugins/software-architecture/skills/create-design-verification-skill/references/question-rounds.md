# Question rounds

How `create-design-verification-skill` and `maintain-design-verification-skill` put open items to the user.

- Ask in rounds. A round holds every question that can be asked now, without guessing at an answer the user has not given. A question that depends on another question still open in the round waits for the next one.
- Number every question across the whole run and give each a short title.
- Put your recommended answer under each question, with the one line of reasoning the user would need to disagree.
- Word each question so "yes" accepts the recommendation. The user may answer a round in one line ("yes to all but Q2: ..."), and a bare "yes" accepts every recommendation in it.
- Never ask what the code, its history, or its docs can answer. Find that out first.

```
**Q1. Restart durability.** Can the queue lose its contents when the process restarts?
Recommended: yes. The upstream retries at least once, so a WAL costs more than it saves.

**Q2. Tenant isolation.** Should one tenant's backlog be kept from delaying another's?
Recommended: yes. The API promises per-tenant latency, and a shared FIFO breaks it under one noisy tenant.
```
